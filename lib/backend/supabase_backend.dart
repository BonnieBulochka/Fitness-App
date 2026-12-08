import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/account.dart';
import '../models/progress.dart' show Recipe, RecipeVisibility;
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
  Stream<BackendUser?> get userChanges => _client.auth.onAuthStateChange
      .where((s) => s.event != AuthChangeEvent.initialSession && s.event != AuthChangeEvent.tokenRefreshed)
      .map((s) => _map(s.session?.user));

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on AuthException catch (e) {
      throw BackendException(_authMessage(e));
    } on PostgrestException catch (e) {
      throw BackendException('The server refused the change (${e.code ?? e.message}).');
    } on FunctionException catch (e) {
      throw BackendException('The server could not finish (${e.status}).');
    } on StorageException catch (e) {
      throw BackendException('The server refused the photo (${e.statusCode ?? e.message}).');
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
    // The project's email allowance for the hour is used up.
    if (e.code == 'over_email_send_rate_limit' || m.contains('email rate limit')) {
      return 'We can\'t send more sign-in emails right now. Please try again in an hour.';
    }
    // The same address asked again within a minute.
    if (e.statusCode == '429' || m.contains('rate limit') || m.contains('security purposes')) {
      return 'A sign-in email was sent a moment ago. Wait a minute before asking for a new one.';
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

  @override
  Future<List<Recipe>> fetchCommunityRecipes() => _guard(() async {
    final me = _client.auth.currentUser?.id;
    final rows = await _client
        .from('community_recipes')
        .select('id, user_id, author, recipe, photo_url')
        .eq('hidden', false)
        .order('created_at', ascending: false)
        .limit(300);
    return [
      for (final r in rows)
        Recipe.fromJson({
          ...(r['recipe'] as Map).cast<String, dynamic>(),
          'id': r['id'],
          'author': r['author'],
          'authorId': r['user_id'],
          'image': r['photo_url'],
          'visibility': RecipeVisibility.community.name,
          'official': false,
          'mine': r['user_id'] == me,
        }),
    ];
  });

  @override
  Future<String?> publishRecipe(Recipe recipe, {List<int>? photo}) => _guard(() async {
    final uid = _uid;
    String? url = recipe.image != null && recipe.image!.startsWith('http') ? recipe.image : null;
    if (photo != null) {
      // A new file name each time: uploading a new file needs only the
      // "upload own" storage policy (replacing one would need read access too).
      final path = '$uid/${recipe.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _client.storage
          .from('recipe-photos')
          .uploadBinary(path, Uint8List.fromList(photo), fileOptions: const FileOptions(contentType: 'image/jpeg'));
      url = _client.storage.from('recipe-photos').getPublicUrl(path);
    }
    final body = recipe.toJson()
      ..remove('image')
      ..remove('mine')
      ..remove('official')
      ..remove('author')
      ..remove('authorId');
    final row = {
      'author': recipe.author,
      'recipe': body,
      'photo_url': url,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    // Update if already shared, else insert. Not an upsert: that would also
    // set id and user_id, which authors may not change.
    final updated = await _client.from('community_recipes').update(row).eq('id', recipe.id).select('id');
    if (updated.isEmpty) {
      await _client.from('community_recipes').insert({...row, 'id': recipe.id, 'user_id': uid}..remove('updated_at'));
    }
    return url;
  });

  @override
  Future<void> unpublishRecipe(String id) => _guard(() async {
    _uid;
    await _client.from('community_recipes').delete().eq('id', id);
  });

  @override
  Future<void> reportRecipe(String id, String reason) => _guard(() async {
    _uid;
    await _client
        .from('recipe_reports')
        .upsert({'recipe_id': id, 'reason': reason}, onConflict: 'recipe_id,reporter', ignoreDuplicates: true);
  });

  @override
  Future<Map<String, dynamic>> callFunction(String name, Map<String, dynamic> body) async {
    _uid;
    try {
      final r = await _client.functions.invoke(name, body: body, method: HttpMethod.post);
      final data = r.data;
      return data is Map ? data.cast<String, dynamic>() : jsonDecode(data as String) as Map<String, dynamic>;
    } on FunctionException catch (e) {
      final details = e.details;
      final msg = details is Map ? details['error'] as String? : null;
      throw BackendException(
        msg ??
            switch (e.status) {
              404 => 'This feature is not set up on the server yet.',
              401 => 'Please sign in again.',
              _ => 'The server could not finish (${e.status}).',
            },
      );
    } on BackendException {
      rethrow;
    } catch (_) {
      throw const BackendException('No connection to the server. Check the internet and try again.');
    }
  }
}
