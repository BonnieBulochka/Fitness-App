import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/profile.dart';
import 'package:fitness_app/screens/onboarding/questionnaire_screen.dart';
import 'package:fitness_app/widgets/technique/dummy.dart';
import 'package:fitness_app/widgets/technique/moves.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Future<LocalStore> _store({UserProfile? profile}) async {
  SharedPreferences.setMockInitialValues({});
  final s = LocalStore(await SharedPreferences.getInstance());
  if (profile != null) await s.writeObject('profile', profile.toJson());
  return s;
}

Future<void> _pump(WidgetTester tester, LocalStore store, Widget home) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [localStoreProvider.overrideWithValue(store)],
      child: MaterialApp(home: home),
    ),
  );
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('questionnaireNext')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('registration asks only the basics and ends with targets, no coach questions', (tester) async {
    await _pump(tester, await _store(), const QuestionnaireScreen());
    await tester.tap(find.text('Lose fat'));
    await _next(tester);
    await tester.tap(find.text('Other'));
    await tester.pump();
    expect(find.byKey(const Key('sexOther')), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Age'), '30');
    await tester.enterText(find.widgetWithText(TextField, 'Height'), '165');
    await tester.enterText(find.widgetWithText(TextField, 'Current weight'), '70');
    await _next(tester); // measurements
    await _next(tester); // activity
    await _next(tester); // safety screening
    await answerSafetyScreening(tester);
    await _next(tester); // safety → targets
    expect(find.text('Your daily targets'), findsOneWidget);
    expect(find.text('Your focus areas'), findsNothing);
  });

  testWidgets('coach questionnaire analyses and then shows the plan (no longer stuck)', (tester) async {
    const basics = UserProfile(goal: FitnessGoal.loseFat, sex: Sex.female, age: 30, heightCm: 165, weightKg: 70);
    final store = await _store(profile: basics);
    await _pump(tester, store, const QuestionnaireScreen(coach: true));
    expect(find.text('Your focus areas'), findsOneWidget);
    await tester.tap(find.text('Other'));
    await tester.pump();
    await tester.drag(find.text('Your focus areas'), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('targetOther')), 'stronger grip');
    await _next(tester); // recovery
    await _next(tester); // training
    await _next(tester); // nutrition
    await _next(tester); // safety screening
    await answerSafetyScreening(tester);
    await tester.tap(find.byKey(const Key('questionnaireNext')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your coach is building your plan'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Your coach is building your plan'), findsNothing);
    expect(find.text('Your starting plan'), findsOneWidget);
    await tester.tap(find.byKey(const Key('questionnaireNext')));
    await tester.pumpAndSettle();
    final saved = UserProfile.fromJson(store.readObject('profile')!);
    expect(saved.coachIntakeDone, isTrue);
    expect(saved.targetAreas, contains('Other: stronger grip'));
  });

  test('demonstrator works from every camera angle', () {
    for (final id in ['ex_squat', 'ex_lateral_raise', 'ex_cat_cow', 'ex_jump_rope']) {
      final m = moveFor(id)!;
      final b = DummyPainter.boundsOf(m);
      expect(b.width, lessThan(4.5), reason: id);
      for (final yaw in [0.0, 35.0, 90.0, 270.0]) {
        final s = Skeleton3.solve(m.poseAt(0.3), m.view, m.anchor, m.anchorAt);
        final (_, y, _) = Camera(yaw).project(s[Joint.head]);
        expect(y, greaterThan(0), reason: '$id head above the floor at $yaw°');
      }
    }
  });
}
