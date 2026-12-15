import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import 'backend.dart';
import 'sync_engine.dart';

/// The server in use. Overridden in `main` when Supabase is configured.
final backendProvider = Provider<Backend>((ref) => const OfflineBackend());

class SyncStatus {
  final bool enabled;
  final BackendUser? user;
  final bool busy;
  final DateTime? lastSynced;
  final String? error;
  const SyncStatus({required this.enabled, this.user, this.busy = false, this.lastSynced, this.error});

  bool get signedIn => user != null;

  SyncStatus copyWith({BackendUser? user, bool clearUser = false, bool? busy, DateTime? lastSynced, String? error}) =>
      SyncStatus(
        enabled: enabled,
        user: clearUser ? null : (user ?? this.user),
        busy: busy ?? this.busy,
        lastSynced: lastSynced ?? this.lastSynced,
        error: error,
      );
}

/// Keeps the phone and the cloud in step: syncs a few seconds after each
/// change, when the app comes back to the foreground, and on demand.
class SyncController extends Notifier<SyncStatus> {
  late SyncEngine _engine;
  Timer? _debounce;

  static const debounce = Duration(seconds: 3);

  Backend get _backend => ref.read(backendProvider);

  /// Cloud backup comes with the AI coach subscription. Without it,
  /// everything stays on this phone (guests, and registered users who
  /// don't subscribe).
  bool get backup => ref.read(accountProvider).premium;

  @override
  SyncStatus build() {
    final store = ref.read(localStoreProvider);
    _engine = SyncEngine(store, _backend);
    store.onChanged = (key) async {
      if (!SyncEngine.syncable(key)) return;
      await _engine.noteLocalWrite(key);
      if (!ref.mounted) return;
      // Without the subscription only the consent log goes to the server.
      if (backup || key == 'consent_log' || key == 'account') _schedule();
    };
    final sub = _backend.userChanges.listen((u) {
      if (u != null && u.id == state.user?.id) {
        // Signed in again (the email link) to the session the phone
        // already had, or the link opened the app from closed: bring the
        // latest data (which also tells the waiting screen it is done)
        // and, on a guest phone, this account becomes the phone's.
        syncNow().then((_) {
          if (ref.mounted && state.error == null && !ref.read(accountProvider).isRegistered) {
            ref.read(accountProvider.notifier).adoptSignedIn(email: u.email ?? '', name: u.displayName);
          }
        });
        return;
      }
      if (u == null && state.user == null) return;
      if (u == null) {
        state = state.copyWith(clearUser: true);
      } else {
        // Signed in some other way than typing the code (the email link).
        _afterSignIn(u);
      }
    });
    // The subscription turned on (bought here or elsewhere, or confirmed by
    // the server after signing in): bring the cloud copy in now.
    ref.listen(accountProvider.select((a) => a.premium), (was, now) {
      if (now && was != true) syncNow();
    });
    final life = AppLifecycleListener(onResume: syncNow);
    ref.onDispose(() {
      _debounce?.cancel();
      sub.cancel();
      life.dispose();
      if (store.onChanged != null) store.onChanged = null;
    });
    final user = _backend.currentUser;
    if (user != null) Future.microtask(syncNow);
    return SyncStatus(enabled: _backend.enabled, user: user);
  }

  void _schedule() {
    if (!state.signedIn) return;
    _debounce?.cancel();
    _debounce = Timer(debounce, syncNow);
  }

  /// Asked to sync while a sync was running: run once more after it.
  bool _again = false;

  Future<void> syncNow() async {
    if (!state.signedIn) return;
    if (state.busy) {
      _again = true;
      return;
    }
    _again = false;
    state = state.copyWith(busy: true);
    try {
      final changed = await _engine.sync(backup: backup);
      if (changed.isNotEmpty) ref.read(accountProvider.notifier).reloadAll();
      _followCloudEmail();
      state = state.copyWith(busy: false, lastSynced: DateTime.now());
      // Something was written while we synced: go again shortly.
      if (_engine.hasPending || _again) _schedule();
    } on BackendException catch (e) {
      state = state.copyWith(busy: false, error: e.message);
    } catch (_) {
      state = state.copyWith(busy: false, error: 'Sync failed. It will try again later.');
    }
  }

  /// The AI features are allowed only once the server has the consent given
  /// on this phone: send it now rather than with the next sync.
  Future<void> sendConsent() async {
    if (!state.signedIn) return;
    await _engine.pushConsent().catchError((_) {});
  }

  /// "Me" always shows the email the cloud account signs in with. Only for
  /// an account already on this phone: a guest becomes registered only by
  /// signing in, never by a session left over from an older sign-out.
  void _followCloudEmail() {
    final email = state.user?.email;
    if (email == null || email.isEmpty) return;
    final account = ref.read(accountProvider);
    if (!account.isRegistered) return;
    final cloudName = state.user?.displayName;
    if (account.email != email || (account.displayName == null && cloudName != null)) {
      ref.read(accountProvider.notifier).adoptSignedIn(email: email, name: cloudName);
    }
  }

  /// Emails a sign-in code (creating the cloud account if needed). A cloud
  /// session this phone still holds without an account on it (left over
  /// from an older sign-out) is ended first, so only the new email's link
  /// signs in.
  Future<void> sendCode(String email, {String? name}) async {
    if (state.signedIn && !ref.read(accountProvider).isRegistered) {
      _debounce?.cancel();
      await _backend.signOut().catchError((_) {});
      await _engine.reset();
      state = SyncStatus(enabled: state.enabled);
    }
    await _backend.sendEmailCode(email, name: name);
  }

  /// Checks the code, signs in and brings the account's data to this phone,
  /// merged with anything entered here before.
  Future<BackendUser> verifyCode(String email, String code) async {
    final user = await _backend.verifyEmailCode(email, code);
    await _afterSignIn(user);
    if (state.error != null) throw BackendException(state.error!);
    return user;
  }

  Future<void>? _signingIn;

  /// First sync after signing in. Typing the code and the auth event that
  /// follows both lead here; they share one run.
  Future<void> _afterSignIn(BackendUser user) => _signingIn ??= _firstSync(user).whenComplete(() => _signingIn = null);

  Future<void> _firstSync(BackendUser user) async {
    if (state.user?.id == user.id && state.lastSynced != null) return;
    state = state.copyWith(user: user);
    await syncNow();
    if (state.error == null && ref.read(accountProvider).email == null) {
      // A cloud account with nothing synced yet: this phone's account
      // becomes it.
      ref.read(accountProvider.notifier).adoptSignedIn(email: user.email ?? '', name: user.displayName);
    }
  }

  /// Sends what's pending, then signs out and removes this account's data
  /// from the phone (it stays in the cloud). Without the subscription the
  /// data exists only here, so it is kept, as a guest's: returns false then.
  Future<bool> signOut() async {
    _debounce?.cancel();
    // Without the subscription the data lives only here; without a cloud
    // session nothing can be sent: either way it stays, as a guest's.
    if (!backup || !state.signedIn) {
      if (state.signedIn) await _engine.pushConsent().catchError((_) {});
      await _backend.signOut().catchError((_) {});
      await _engine.reset();
      ref.read(accountProvider.notifier).signedOutKeepingData();
      state = SyncStatus(enabled: state.enabled);
      return false;
    }
    await syncNow();
    if (state.error != null || _engine.hasPending) {
      throw const BackendException('Some changes have not reached the cloud yet. Connect to the internet first.');
    }
    await _backend.signOut();
    await ref.read(localStoreProvider).clearAll();
    ref.read(accountProvider.notifier).reloadAll();
    state = SyncStatus(enabled: state.enabled);
    return true;
  }

  /// Deletes the account everywhere: the withdrawal of every consent is
  /// logged on the server, then the server account and data are removed,
  /// then this phone is cleared.
  Future<void> deleteAccount() async {
    _debounce?.cancel();
    await ref
        .read(accountProvider.notifier)
        .deleteAccountAndData(
          beforeWipe: state.signedIn
              ? () async {
                  await _engine.pushConsent();
                  await _backend.deleteAccount();
                }
              : null,
        );
    await _engine.reset();
    state = SyncStatus(enabled: state.enabled);
  }
}

final syncProvider = NotifierProvider<SyncController, SyncStatus>(SyncController.new);
