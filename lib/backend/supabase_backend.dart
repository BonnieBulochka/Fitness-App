import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/account.dart';
import 'backend.dart';

/// [Backend] on Supabase: Auth for accounts, `user_documents` for synced
/// data, `consent_events` for the consent log, and the `delete-account`
/// Edge Function for erasure. See `supabase/` for the server side.
class SupabaseBackend implements Backend {
  SupabaseBackend(this._client);

  final SupabaseClient _client;

  static Future<SupabaseBackend> initialize() async {
    await Supabase.initialize(url: BackendConfig.url, publishableKey: BackendConfig.key);
    return SupabaseBackend(Supabase.instance.client);
  }

  @override
  bool get enabled => true;

  BackendUser? _map(User? u) =>
      u == null ? null : BackendUser(id: u.id, email: u.email, displayName: u.userMetadata?['display_name'] as String?);

  @override
  BackendUser? get currentUser => _map(_client.auth.currentUser);

  @override
  Stream<BackendUser?> get userChanges => _client.auth.onAuthStateChange.map((s) => _map(s.session?.user));

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on AuthException catch (e) {
      throw BackendException(_authMessage(e));
    } on PostgrestException catch (e) {
      throw BackendException('The server refused the change (${e.code ?? e.message}).');
    } on FunctionException catch (e) {
      throw BackendException('The server could not finish (${e.status}).');
    } on BackendException {
      rethrow;
    } catch (_) {
      throw const BackendException('No connection to the server. Check the internet and try again.');
    }
  }

  static String _authMessage(AuthException e) {
    final m = e.message.toLowerCase();
    if (m.contains('expired') || (m.contains('invalid') && m.contains('token'))) {
      return 'That code is wrong or has expired. Check the email or send a new code.';
    }
    if (e.statusCode == '429' || m.contains('rate limit') || m.contains('security purposes')) {
      return 'Too many codes asked for. Wait a minute and try again.';
    }
    return e.message;
  }

  @override
  Future<void> sendEmailCode(String email, {String? name}) => _guard(
    () => _client.auth.signInWithOtp(
      email: email,
      shouldCreateUser: true,
      // The email shows a code; if it also carries a link, tapping it on
      // this phone opens the app and signs in the same way.
      emailRedirectTo: BackendConfig.redirect,
      data: name == null || name.isEmpty ? null : {'display_name': name},
    ),
  );

  @override
  Future<BackendUser> verifyEmailCode(String email, String code) => _guard(() async {
    final r = await _client.auth.verifyOTP(email: email, token: code, type: OtpType.email);
    final u = _map(r.user);
    if (u == null) throw const BackendException('That code is wrong or has expired. Send a new code.');
    return u;
  });

  @override
  Future<void> signOut() => _guard(() => _client.auth.signOut());

  String get _uid => _client.auth.currentUser?.id ?? (throw const BackendException('Sign in first.'));

  @override
  Future<List<RemoteDoc>> fetchDocs() => _guard(() async {
    final rows = await _client.from('user_documents').select('key, value, updated_ms').eq('user_id', _uid);
    return [
      for (final r in rows) RemoteDoc(r['key'] as String, jsonEncode(r['value']), (r['updated_ms'] as num).toInt()),
    ];
  });

  @override
  Future<void> putDocs(List<RemoteDoc> docs) => _guard(() async {
    if (docs.isEmpty) return;
    _uid;
    await _client.rpc(
      'put_documents',
      params: {
        'docs': [
          for (final d in docs) {'key': d.key, 'value': jsonDecode(d.json), 'updated_ms': d.updatedMs},
        ],
      },
    );
  });

  @override
  Future<void> deleteDocs(List<String> keys) => _guard(() async {
    if (keys.isEmpty) return;
    await _client.from('user_documents').delete().eq('user_id', _uid).inFilter('key', keys);
  });

  @override
  Future<void> appendConsent(List<ConsentLogEntry> entries) => _guard(() async {
    if (entries.isEmpty) return;
    final uid = _uid;
    await _client
        .from('consent_events')
        .upsert(
          [
            for (final e in entries)
              {
                'id': e.id,
                'user_id': uid,
                'at': e.at.toUtc().toIso8601String(),
                'purpose': e.purpose.name,
                'granted': e.granted,
                'version': e.version,
                'source': e.source,
                'subject': e.subject,
              },
          ],
          onConflict: 'id',
          ignoreDuplicates: true,
        );
  });

  @override
  Future<void> deleteAccount() => _guard(() async {
    _uid;
    await _client.functions.invoke('delete-account', method: HttpMethod.post);
    await _client.auth.signOut();
  });
}
