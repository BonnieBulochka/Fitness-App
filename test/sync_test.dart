import 'dart:async';
import 'dart:convert';

import 'package:fitness_app/backend/backend.dart';
import 'package:fitness_app/app.dart';
import 'package:fitness_app/backend/sync_controller.dart';
import 'package:fitness_app/backend/sync_engine.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/screens/onboarding/email_code_screen.dart';
import 'package:fitness_app/screens/onboarding/register_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/models/progress.dart' show Recipe;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// In-memory server that behaves like `put_documents`: an older write never
/// replaces a newer one.
class FakeBackend implements Backend {
  /// Answers of server functions, by name; records what was sent.
  final functions = <String, Map<String, dynamic> Function(Map<String, dynamic>)>{};
  final calls = <(String, Map<String, dynamic>)>[];
  @override
  Future<Map<String, dynamic>> callFunction(String name, Map<String, dynamic> body) async {
    calls.add((name, body));
    final f = functions[name];
    if (f == null) throw const BackendException('This feature is not set up on the server yet.');
    return f(body);
  }

  final shared = <String, Recipe>{};
  bool offline = false;
  final reports = <String>[];
  @override
  Future<List<Recipe>> fetchCommunityRecipes() async => shared.values.toList();
  @override
  Future<String?> publishRecipe(Recipe recipe, {List<int>? photo}) async {
    if (offline) throw const BackendException('No connection to the server.');
    final url = photo == null ? recipe.image : 'https://example.com/${recipe.id}.jpg';
    shared[recipe.id] = recipe.copyWith(image: url);
    return url;
  }

  @override
  Future<void> unpublishRecipe(String id) async => shared.remove(id);
  @override
  Future<void> reportRecipe(String id, String reason) async => reports.add(id);

  final docs = <String, RemoteDoc>{};
  final consent = <String, ConsentLogEntry>{};
  BackendUser? user = const BackendUser(id: 'u1', email: 'kate@example.com');
  final _users = StreamController<BackendUser?>.broadcast();
  bool deleted = false;

  /// Runs during an upload, to simulate the user typing while a sync is under way.
  Future<void> Function()? duringPut;

  @override
  bool get enabled => true;
  @override
  BackendUser? get currentUser => user;
  @override
  Stream<BackendUser?> get userChanges => _users.stream;
  final codesSent = <String>[];

  /// The email link was tapped on this phone.
  void tapLink(String email) => _users.add(user = BackendUser(id: 'u1', email: email));
  @override
  Future<void> sendEmailCode(String email, {String? name}) async => codesSent.add(email);
  @override
  Future<BackendUser> verifyEmailCode(String email, String code) async {
    if (code != '123456') throw const BackendException('That code is wrong or has expired.');
    return user = BackendUser(id: 'u1', email: email);
  }

  @override
  Future<void> signOut() async => user = null;
  @override
  Future<List<RemoteDoc>> fetchDocs() async => docs.values.toList();

  @override
  Future<void> putDocs(List<RemoteDoc> list) async {
    await duringPut?.call();
    for (final d in list) {
      final cur = docs[d.key];
      if (cur == null || cur.updatedMs <= d.updatedMs) docs[d.key] = d;
    }
  }

  @override
  Future<void> deleteDocs(List<String> keys) async => keys.forEach(docs.remove);
  @override
  Future<void> appendConsent(List<ConsentLogEntry> entries) async {
    for (final e in entries) {
      consent.putIfAbsent(e.id, () => e);
    }
  }

  @override
  Future<void> deleteAccount() async => deleted = true;
}

Future<LocalStore> _store([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return LocalStore(await SharedPreferences.getInstance());
}

List<String> _ids(LocalStore s, String key) => s.readList(key).map((e) => e['id'] as String).toList()..sort();

void main() {
  var clock = 1000;
  int tick() => clock += 10;

  SyncEngine engineFor(LocalStore s, Backend b) {
    final e = SyncEngine(s, b, clock: tick);
    s.onChanged = e.noteLocalWrite;
    return e;
  }

  test('first sync uploads this phone\'s data, but not device-only settings', () async {
    final s = await _store();
    final b = FakeBackend();
    final e = engineFor(s, b);
    await s.writeList('routines', [
      {'id': 'r1', 'name': 'Upper Day 1'},
    ]);
    await s.writeObject('onboarded', {'at': 'x'});
    await s.writeObject('theme_mode', {'mode': 'dark'});
    expect(await e.sync(), isEmpty);
    expect(b.docs.keys, ['routines']);
    expect(e.hasPending, isFalse);
  });

  test('a new phone gets the account\'s data', () async {
    final b = FakeBackend();
    b.docs['diary'] = RemoteDoc(
      'diary',
      jsonEncode([
        {'id': 'd1'},
      ]),
      500,
    );
    final s = await _store();
    final e = engineFor(s, b);
    expect(await e.sync(), {'diary'});
    expect(_ids(s, 'diary'), ['d1']);
  });

  test('guest data and account data are merged on first sign-in, nothing lost', () async {
    final b = FakeBackend();
    b.docs['diary'] = RemoteDoc(
      'diary',
      jsonEncode([
        {'id': 'cloud', 'g': 100},
        {'id': 'both', 'g': 1},
      ]),
      500,
    );
    final s = await _store();
    final e = engineFor(s, b);
    await s.writeList('diary', [
      {'id': 'phone', 'g': 50},
      {'id': 'both', 'g': 2},
    ]);
    expect(await e.sync(), {'diary'});
    expect(_ids(s, 'diary'), ['both', 'cloud', 'phone']);
    // The phone's entry was written later, so its version of "both" wins.
    expect(s.readList('diary').firstWhere((x) => x['id'] == 'both')['g'], 2);
    final server = (jsonDecode(b.docs['diary']!.json) as List).map((x) => x['id']).toSet();
    expect(server, {'both', 'cloud', 'phone'});
  });

  test('later edits on one phone reach the other; the newest change wins', () async {
    final b = FakeBackend();
    final a = await _store();
    final ea = engineFor(a, b);
    await a.writeObject('profile', {'name': 'A1'});
    await ea.sync();

    // Second phone signs in and gets it.
    SharedPreferences.setMockInitialValues({});
    final p2 = LocalStore(await SharedPreferences.getInstance());
    final e2 = engineFor(p2, b);
    await e2.sync();
    expect(p2.readObject('profile'), {'name': 'A1'});

    // Phone 2 edits, syncs; phone 1 then pulls it.
    await p2.writeObject('profile', {'name': 'B2'});
    await e2.sync();
    expect(await ea.sync(), {'profile'});
    expect(a.readObject('profile'), {'name': 'B2'});
  });

  test('a stale offline edit does not overwrite a newer one from another phone', () async {
    final b = FakeBackend();
    final s = await _store();
    final e = engineFor(s, b);
    await s.writeObject('goals', {'kcal': 1800});
    await e.sync();
    await s.writeObject('goals', {'kcal': 1700}); // offline edit, pending
    b.docs['goals'] = RemoteDoc('goals', jsonEncode({'kcal': 1600}), clock + 1000); // newer elsewhere
    expect(await e.sync(), {'goals'});
    expect(s.readObject('goals'), {'kcal': 1600});
    expect(jsonDecode(b.docs['goals']!.json), {'kcal': 1600});
  });

  test('a key removed on another phone is removed here', () async {
    final b = FakeBackend();
    final s = await _store();
    final e = engineFor(s, b);
    await s.writeObject('profile', {'n': 1});
    await e.sync();
    b.docs.remove('profile');
    expect(await e.sync(), {'profile'});
    expect(s.has('profile'), isFalse);
  });

  test('a change made while syncing stays pending and goes next time', () async {
    final b = FakeBackend();
    final s = await _store();
    final e = engineFor(s, b);
    await s.writeList('routines', [
      {'id': 'r1'},
    ]);
    b.duringPut = () => s.writeList('routines', [
      {'id': 'r1'},
      {'id': 'r2'},
    ]);
    await e.sync();
    expect(e.hasPending, isTrue);
    b.duringPut = null;
    await e.sync();
    expect((jsonDecode(b.docs['routines']!.json) as List).length, 2);
    expect(e.hasPending, isFalse);
  });

  test('a change to another key during sync is not forgotten', () async {
    final b = FakeBackend();
    final s = await _store();
    final e = engineFor(s, b);
    await s.writeList('routines', [
      {'id': 'r1'},
    ]);
    b.duringPut = () => s.writeObject('profile', {'n': 1});
    await e.sync();
    b.duringPut = null;
    expect(e.hasPending, isTrue);
    await e.sync();
    expect(b.docs.keys, containsAll(['routines', 'profile']));
  });

  test('consent log lines are sent to the server once', () async {
    final b = FakeBackend();
    final s = await _store();
    final e = engineFor(s, b);
    final line = ConsentLogEntry(
      id: 'c1',
      at: DateTime.utc(2026, 12, 3),
      purpose: ConsentPurpose.healthData,
      granted: true,
      version: termsVersion,
      source: 'registration',
      subject: 'kate@example.com',
    );
    await s.writeList('consent_log', [line.toJson()]);
    await e.sync();
    await e.sync();
    expect(b.consent.keys, ['c1']);
  });

  test('sign out without the subscription: back to a guest, data kept on this phone', () async {
    final store = await _store();
    final b = FakeBackend();
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(b)],
    );
    addTearDown(c.dispose);
    final consent = ConsentRecord(
      termsVersion: termsVersion,
      privacyVersion: privacyVersion,
      acceptedAt: DateTime.utc(2026, 12, 1),
      healthData: true,
      photos: true,
    );
    c.read(accountProvider.notifier).register(email: 'kate@example.com', name: 'Kate', consent: consent);
    store.writeObject('goals', {'kcal': 1800});
    // Settings watches the sync status while the user signs out.
    c.listen(syncProvider, (_, _) {});

    expect(await c.read(syncProvider.notifier).signOut(), isFalse);
    expect(b.user, isNull);
    final a = c.read(accountProvider);
    expect(a.isRegistered, isFalse);
    expect(a.displayName, isNull);
    expect(a.hasMandatoryConsents, isTrue);
    expect(store.readObject('goals'), {'kcal': 1800});
  });

  test('the subscription turning on brings the cloud data to this phone at once', () async {
    final store = await _store();
    final b = FakeBackend();
    b.docs['routines'] = RemoteDoc(
      'routines',
      jsonEncode([
        {'id': 'split_leg_1', 'name': 'Leg Day 1', 'exercises': <Object>[]},
      ]),
      500,
    );
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(b)],
    );
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    // Signed in, but not subscribed: the cloud copy stays in the cloud.
    await pumpEventQueue();
    expect(store.has('routines'), isFalse);

    // The server confirms the subscription (bought on another phone).
    c.read(accountProvider.notifier).setPremium(true);
    await pumpEventQueue();
    expect(_ids(store, 'routines'), ['split_leg_1']);
  });

  test('a leftover cloud session is ended before emailing a new account its link', () async {
    // An older sign-out left the cloud session behind; the phone shows a guest.
    final b = FakeBackend();
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(await _store()), backendProvider.overrideWithValue(b)],
    );
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(syncProvider).signedIn, isTrue);
    expect(c.read(accountProvider).isRegistered, isFalse);

    await c.read(syncProvider.notifier).sendCode('new@example.com', name: 'New');
    expect(b.codesSent, ['new@example.com']);
    expect(b.user, isNull);
    expect(c.read(syncProvider).signedIn, isFalse);
    // Coming back from the Mail app syncs nothing and signs in no one.
    await c.read(syncProvider.notifier).syncNow();
    expect(c.read(syncProvider).signedIn, isFalse);
  });

  test('sign out with an account but no cloud session: back to a guest, data kept', () async {
    final store = await _store();
    final b = FakeBackend()..user = null;
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(b)],
    );
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    final consent = ConsentRecord(
      termsVersion: termsVersion,
      privacyVersion: privacyVersion,
      acceptedAt: DateTime.utc(2026, 12, 1),
      healthData: true,
      photos: true,
    );
    c.read(accountProvider.notifier).register(email: 'kate@example.com', name: 'Kate', consent: consent);
    c.read(accountProvider.notifier).setPremium(true);
    store.writeObject('goals', {'kcal': 1800});

    expect(await c.read(syncProvider.notifier).signOut(), isFalse);
    expect(c.read(accountProvider).isRegistered, isFalse);
    expect(store.readObject('goals'), {'kcal': 1800});
  });

  test('signed out: nothing is sent', () async {
    final b = FakeBackend()..user = null;
    final s = await _store();
    final e = engineFor(s, b);
    await s.writeObject('profile', {'n': 1});
    expect(await e.sync(), isEmpty);
    expect(b.docs, isEmpty);
  });

  test('merge joins lists by id and objects by field', () {
    expect(
      jsonDecode(SyncEngine.mergeJson('[{"k":"a"}]', '[{"k":"b"}]', localIsNewer: true)),
      unorderedEquals([
        {'k': 'a'},
        {'k': 'b'},
      ]),
    );
    expect(jsonDecode(SyncEngine.mergeJson('{"a":1,"b":1}', '{"b":2,"c":3}', localIsNewer: false)), {
      'a': 1,
      'b': 2,
      'c': 3,
    });
  });

  testWidgets('link wait closes when the phone already had this cloud session', (tester) async {
    // The phone still had the cloud session (shown as a guest), so tapping
    // the link signs in the same user again: nothing new for the sync.
    final b = FakeBackend();
    final store = await _store();
    bool? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(b)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => EmailCodeScreen(
                    email: 'kate@example.com',
                    codes: false,
                    verify: (_) async {},
                    resend: () async {},
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    // The app started earlier and synced with the session it had.
    final c = ProviderScope.containerOf(tester.element(find.text('open')));
    c.listen(syncProvider, (_, _) {});
    await tester.pumpAndSettle();
    expect(c.read(syncProvider).lastSynced, isNotNull);
    await tester.tap(find.text('open'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(EmailCodeScreen), findsOneWidget);

    b.tapLink('kate@example.com');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(EmailCodeScreen), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('register form: the name and email boxes have room for their labels', (tester) async {
    final store = await _store();
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(FakeBackend())],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: RegisterScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final name = tester.getRect(find.byKey(const Key('registerName')));
    final email = tester.getRect(find.byKey(const Key('registerEmail')));
    final divider = tester.getRect(find.text('or with email'));
    // A focused field's label sits on its top border: it needs space above.
    expect(email.top - name.bottom, greaterThanOrEqualTo(12));
    expect(name.top - divider.bottom, greaterThanOrEqualTo(12));
  });

  testWidgets('sign in on a new phone, see the data, sign out again', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final b = FakeBackend()..user = null;
    b.docs['account'] = RemoteDoc(
      'account',
      jsonEncode(
        Account(
          email: 'kate@example.com',
          displayName: 'Kate',
          consent: ConsentRecord(
            termsVersion: termsVersion,
            privacyVersion: privacyVersion,
            acceptedAt: DateTime.utc(2026, 12, 1),
            healthData: true,
            photos: true,
          ),
          // A subscriber: the cloud backup comes with the AI coach.
          premium: true,
        ).toJson(),
      ),
      500,
    );
    b.docs['routines'] = RemoteDoc(
      'routines',
      jsonEncode([
        {'id': 'split_leg_1', 'name': 'Leg Day 1', 'exercises': <Object>[]},
      ]),
      500,
    );
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(b)],
        child: const FitnessApp(),
      ),
    );
    await passTermsGate(tester);

    await tester.tap(find.byKey(const Key('haveAccount')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('signInEmail')), 'Kate@Example.com');
    await tester.tap(find.byKey(const Key('signInButton')));
    // The waiting screen shows a spinner, so pump instead of settling.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(b.codesSent, ['kate@example.com']);
    expect(find.byKey(const Key('linkSent')), findsOneWidget);
    expect(find.text('Email me a sign-in link'), findsNothing);

    // The user taps "Sign in" in the email: the app opens from the link and
    // Supabase reports the new session.
    b.tapLink('kate@example.com');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('linkSent')), findsNothing);

    final c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    expect(c.read(accountProvider).displayName, 'Kate');
    expect(c.read(accountProvider).canTrack, isTrue);
    expect(c.read(routinesProvider).map((r) => r.name), contains('Leg Day 1'));
    expect(c.read(onboardedProvider), isTrue);

    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('/settings');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cloudStatus')), findsOneWidget);
    await tester.tap(find.byKey(const Key('signOut')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(b.user, isNull);
    expect(store.has('routines'), isFalse);
    expect(c.read(accountProvider).isRegistered, isFalse);
    // The phone is back to a first launch.
    expect(find.byKey(const Key('acceptTermsGate')), findsOneWidget);
    // The cloud still has everything.
    expect(b.docs.keys, containsAll(['account', 'routines']));
  });

  testWidgets('code screen (for when the email shows a code): wrong code refused, right one signs in', (tester) async {
    var tried = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(await _store())],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => EmailCodeScreen(
                    email: 'kate@example.com',
                    codes: true,
                    resend: () async {},
                    verify: (code) async {
                      tried.add(code);
                      if (code != '123456') throw const BackendException('That code is wrong or has expired.');
                    },
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otpCode')), '111111');
    await tester.tap(find.byKey(const Key('verifyCode')));
    await tester.pumpAndSettle();
    expect(find.text('That code is wrong or has expired.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('otpCode')), '123456');
    await tester.tap(find.byKey(const Key('verifyCode')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('otpCode')), findsNothing);
    expect(tried, ['111111', '123456']);
    await tester.pump(const Duration(seconds: 61));
  });
}
