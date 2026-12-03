import 'package:fitness_app/data/exercise_catalog.dart';
import 'package:fitness_app/data/seed_data.dart';
import 'package:fitness_app/data/strength_split.dart';
import 'package:fitness_app/widgets/technique/moves.dart';
import 'package:fitness_app/widgets/technique/muscles.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/screens/coach/find_coach.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every library exercise lights up its working muscles', () {
    final missing = [
      for (final e in exerciseLibrary)
        if (musclesFor(e.id, e.demoId)?.primary.isEmpty ?? true) e.id,
    ];
    expect(missing, isEmpty);
  });

  test('every library exercise has its own or a matching demonstration', () {
    for (final e in exerciseLibrary) {
      expect(moveFor(e.demoId), isNotNull, reason: '${e.id} → ${e.demoId}');
    }
    expect(exerciseLibrary.map((e) => e.id).toSet().length, exerciseLibrary.length, reason: 'duplicate ids');
  });

  test('the 4-day split only uses library exercises', () {
    final ids = exerciseLibrary.map((e) => e.id).toSet();
    expect(strengthSplit.map((r) => r.name), ['Upper Day 1', 'Leg Day 1', 'Upper Day 2', 'Leg Day 2']);
    for (final r in strengthSplit) {
      for (final x in r.exercises) {
        expect(ids, contains(x.exerciseId), reason: '${r.name}: ${x.exerciseId}');
      }
    }
    expect(extraExercises.any((e) => e.id == 'ex_copenhagen' && e.timed), isTrue);
  });

  testWidgets('clients filter coaches and request coaching; a trainer publishes a page and posts', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    final c = ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]);
    addTearDown(c.dispose);
    c
        .read(accountProvider.notifier)
        .register(
          email: 'coach@test.co',
          name: 'Kate',
          consent: ConsentRecord(
            termsVersion: termsVersion,
            privacyVersion: privacyVersion,
            acceptedAt: DateTime.utc(2026, 12, 1),
            healthData: true,
            photos: true,
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: Scaffold(body: FindCoachView())),
      ),
    );
    expect(find.byKey(const Key('trainer_tr_giulia')), findsOneWidget);
    // Postnatal coach is on a waiting list, hidden while "accepting clients" is on.
    expect(find.byKey(const Key('trainer_tr_sofia')), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'Strength'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('trainer_tr_giulia')), findsNothing);
    expect(find.byKey(const Key('trainer_tr_marco')), findsOneWidget);

    await tester.tap(find.byKey(const Key('trainer_tr_marco')));
    await tester.pumpAndSettle();
    expect(find.text('Certifications'), findsOneWidget);
    await tester.tap(find.byKey(const Key('requestCoaching')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('requestMessage')), 'Deadlift 80 kg, want 100.');
    await tester.tap(find.byKey(const Key('sendRequest')));
    await tester.pumpAndSettle();
    expect(c.read(coachingRequestsProvider).single.trainerId, 'tr_marco');
    expect(find.text('Request sent'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Become a coach.
    await tester.tap(find.byKey(const Key('becomeCoach')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('coachHeadline')), 'Glute coach');
    await tester.enterText(find.byKey(const Key('coachBio')), 'Online coaching for women.');
    await tester.enterText(find.byKey(const Key('coachYears')), '5');
    await tester.enterText(find.byKey(const Key('coachPrice')), '90');
    await tester.scrollUntilVisible(find.widgetWithText(FilterChip, 'Glutes & legs'), 200, scrollable: _list(tester));
    await tester.tap(find.widgetWithText(FilterChip, 'Glutes & legs'));
    await tester.scrollUntilVisible(find.widgetWithText(FilterChip, 'English'), 200, scrollable: _list(tester));
    await tester.tap(find.widgetWithText(FilterChip, 'English'));
    await tester.scrollUntilVisible(find.byKey(const Key('addCert')), 200, scrollable: _list(tester));
    await tester.tap(find.byKey(const Key('addCert')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('certName')), 'Personal Trainer L3');
    await tester.enterText(find.byKey(const Key('certIssuer')), 'ISSA');
    await tester.tap(find.byKey(const Key('saveCert')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('publishCoachPage')), 200, scrollable: _list(tester));
    await tester.tap(find.byKey(const Key('coachDeclaration')));
    await tester.tap(find.byKey(const Key('publishCoachPage')));
    await tester.pumpAndSettle();
    final mine = c.read(trainersProvider).singleWhere((t) => t.mine);
    expect(mine.name, 'Kate');
    expect(mine.verified, isFalse, reason: 'self-added certificates wait for verification');
    expect(find.textContaining('verification pending'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('newCoachPost')), 200, scrollable: _list(tester));
    await tester.tap(find.byKey(const Key('newCoachPost')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('coachPostText')), '3 spots open for January');
    await tester.tap(find.byKey(const Key('publishCoachPost')));
    await tester.pumpAndSettle();
    expect(c.read(trainersProvider).singleWhere((t) => t.mine).posts.single.text, '3 spots open for January');
    expect(find.text('3 spots open for January'), findsOneWidget);
  });
}

Finder _list(WidgetTester tester) {
  final page = find.byType(TrainerEditorScreen).evaluate().isNotEmpty
      ? find.byType(TrainerEditorScreen)
      : find.byType(TrainerPageScreen);
  return find.descendant(of: page, matching: find.byType(Scrollable)).first;
}
