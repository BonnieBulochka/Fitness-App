import 'dart:convert';
import 'dart:math';

import '../data/local_store.dart';
import '../models/account.dart';
import 'backend.dart';

/// Two-way sync of the local store with the server, one document per
/// storage key.
///
/// Rules:
/// * A key that changed only on one side takes that side's copy.
/// * A key that changed on both sides keeps the newest write.
/// * The first time a device syncs a key that already exists on the server
///   (e.g. a guest who then signs in), lists are merged item by item, so
///   nothing entered on either side is lost.
/// * The consent log is also appended to the server's consent table.
///
/// Bookkeeping lives under [metaKey] in the same store:
/// `{key: {"l": last local write ms, "s": last synced ms, "d": pending}}`.
class SyncEngine {
  SyncEngine(this.store, this.backend, {int Function()? clock})
    : _now = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final LocalStore store;
  final Backend backend;
  final int Function() _now;

  static const metaKey = '_sync_meta';
  static const _sentConsentKey = '_sync_consent_sent';

  /// Stays on this phone: notification times, theme, onboarding flag, the
  /// Health link, the profile photo file (phase 2) and the marketplace (it
  /// gets its own tables in phase 3).
  static const deviceOnly = {
    'onboarded',
    'theme_mode',
    'checkin_reminder',
    'trainers',
    'coaching_requests',
    'health_link',
    'current_gym',
    'profile_photo',
    'signup_nudge',
    'signup_reminder',
    'pending_shares',
  };
  static final _keyPattern = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  static bool syncable(String key) => _keyPattern.hasMatch(key) && !deviceOnly.contains(key);

  Map<String, Map<String, dynamic>> get _meta {
    final raw = store.readRaw(metaKey);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map).map((k, v) => MapEntry(k as String, Map<String, dynamic>.from(v as Map)));
  }

  Future<void> _saveMeta(Map<String, Map<String, dynamic>> m) => store.writeRaw(metaKey, jsonEncode(m));

  /// Called after every local write.
  Future<void> noteLocalWrite(String key) async {
    if (!syncable(key)) return;
    final m = _meta;
    m[key] = {...?m[key], 'l': _now(), 'd': true};
    await _saveMeta(m);
  }

  bool get hasPending => _meta.values.any((v) => v['d'] == true);

  /// Runs one sync round. Returns the keys whose local copy changed, so the
  /// app can reload them.
  ///
  /// Without [backup] (no AI coach subscription on this phone) the data
  /// stays on the phone: only the consent log is sent, and the cloud copy
  /// of the account is checked in case the subscription was bought on
  /// another phone, in which case the full sync runs.
  Future<Set<String>> sync({bool backup = true}) async {
    if (backend.currentUser == null) return {};
    final remote = await backend.fetchDocs();
    if (!backup && !_cloudHasBackup(remote)) {
      await pushConsent();
      return {};
    }
    final meta = _meta;
    final changed = <String>{};
    final put = <RemoteDoc>[];
    final delete = <String>[];
    final now = _now();

    final remoteKeys = <String>{};
    for (final r in remote) {
      if (!syncable(r.key)) continue;
      remoteKeys.add(r.key);
      final m = meta[r.key];
      final local = store.readRaw(r.key);
      final pending = m?['d'] == true;
      final localMs = (m?['l'] as int?) ?? 0;
      final neverSynced = m?['s'] == null;

      if (!pending && !(neverSynced && local != null)) {
        // Nothing new here: take the server copy.
        if (local != r.json) {
          await store.writeRaw(r.key, r.json);
          changed.add(r.key);
        }
        meta[r.key] = {'l': r.updatedMs, 's': r.updatedMs};
      } else if (neverSynced && local != null) {
        // Both sides have data and this device never synced it: merge.
        // The account (name, email, consents) is the cloud account's; this
        // phone only fills in what the cloud doesn't have.
        final merged = mergeJson(local, r.json, localIsNewer: r.key != 'account' && localMs >= r.updatedMs);
        final ms = max(now, r.updatedMs + 1);
        if (merged != local) {
          await store.writeRaw(r.key, merged);
          changed.add(r.key);
        }
        if (merged != r.json) put.add(RemoteDoc(r.key, merged, ms));
        meta[r.key] = {'l': ms, 's': merged == r.json ? r.updatedMs : null, 'd': merged != r.json};
      } else if (r.updatedMs > localMs) {
        // Changed on both sides, the server's copy is newer.
        if (local != r.json) {
          await store.writeRaw(r.key, r.json);
          changed.add(r.key);
        }
        meta[r.key] = {'l': r.updatedMs, 's': r.updatedMs};
      } else if (local == null) {
        delete.add(r.key);
      } else {
        put.add(RemoteDoc(r.key, local, localMs));
      }
    }

    // Keys the server doesn't have.
    for (final key in store.keys.where(syncable)) {
      if (remoteKeys.contains(key)) continue;
      final m = meta[key];
      final local = store.readRaw(key);
      if (local == null) continue;
      if (m != null && m['s'] != null && m['d'] != true) {
        // Synced before and removed elsewhere since.
        await store.writeRaw(key, null);
        meta.remove(key);
        changed.add(key);
      } else {
        put.add(RemoteDoc(key, local, (m?['l'] as int?) ?? now));
      }
    }

    await backend.putDocs(put);
    await backend.deleteDocs(delete);

    // Writes that happened while we were talking to the server stay pending.
    final latest = _meta;
    for (final e in latest.entries) {
      final m = meta[e.key];
      if (e.value['d'] == true && (m == null || (e.value['l'] as int? ?? 0) > (m['l'] as int? ?? 0))) {
        meta[e.key] = e.value;
      }
    }
    for (final d in put) {
      final cur = latest[d.key];
      final stillSame = cur == null || (cur['l'] as int? ?? 0) <= d.updatedMs;
      meta[d.key] = stillSame ? {'l': d.updatedMs, 's': d.updatedMs} : {...cur, 'd': true};
    }
    for (final k in delete) {
      meta.remove(k);
    }
    await _saveMeta(meta);

    await pushConsent();
    return changed;
  }

  /// The cloud copy of the account has the AI coach subscription.
  static bool _cloudHasBackup(List<RemoteDoc> remote) {
    for (final r in remote) {
      if (r.key != 'account') continue;
      try {
        return (jsonDecode(r.json) as Map)['premium'] == true;
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  /// Sends consent log lines the server doesn't have yet.
  Future<void> pushConsent() async {
    final sent = {...(jsonDecode(store.readRaw(_sentConsentKey) ?? '[]') as List).cast<String>()};
    final log = store.readList('consent_log').map(ConsentLogEntry.fromJson).where((e) => !sent.contains(e.id));
    var batch = log.toList();
    if (batch.isEmpty) return;
    try {
      await backend.appendConsent(batch);
    } catch (_) {
      // A server not yet migrated for a newer purpose refuses the batch:
      // send the rest now, the newer lines on a later sync.
      final older = batch.where((e) => e.purpose != ConsentPurpose.healthConnection).toList();
      if (older.length == batch.length) rethrow;
      if (older.isNotEmpty) await backend.appendConsent(older);
      batch = older;
    }
    sent.addAll(batch.map((e) => e.id));
    await store.writeRaw(_sentConsentKey, jsonEncode(sent.toList()));
  }

  /// Forgets what was synced (after signing out).
  Future<void> reset() async {
    await store.writeRaw(metaKey, null);
    await store.writeRaw(_sentConsentKey, null);
  }

  /// Combines two JSON values. Lists of records are joined by their `id`
  /// (or `k`); objects are joined key by key (nulls don't overwrite);
  /// anything else takes the newer.
  static String mergeJson(String local, String remote, {required bool localIsNewer}) {
    final a = jsonDecode(local), b = jsonDecode(remote);
    final newer = localIsNewer ? a : b, older = localIsNewer ? b : a;
    Object? merged;
    if (a is List && b is List) {
      String idOf(Object? e) => e is Map && (e['id'] ?? e['k']) != null ? '${e['id'] ?? e['k']}' : jsonEncode(e);
      final out = <String, Object?>{};
      for (final e in older as List) {
        out[idOf(e)] = e;
      }
      for (final e in newer as List) {
        out[idOf(e)] = e;
      }
      merged = out.values.toList();
    } else if (a is Map && b is Map) {
      // An empty value never replaces a filled one.
      merged = {
        ...older as Map,
        for (final e in (newer as Map).entries)
          if (e.value != null) e.key: e.value,
      };
    } else {
      merged = newer;
    }
    return jsonEncode(merged);
  }
}
