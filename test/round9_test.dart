import 'package:fitness_app/backend/sync_controller.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/models/coach.dart';
import 'package:fitness_app/models/food.dart';
import 'package:fitness_app/models/profile.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/screens/coach/ai_consent.dart';
import 'package:fitness_app/screens/onboarding/consent.dart';
import 'package:fitness_app/screens/onboarding/legal_texts.dart';
import 'package:fitness_app/services/coach_controller.dart';
import 'package:fitness_app/services/coach_service.dart';
import 'package:fitness_app/services/remote_coach_service.dart';
import 'package:fitness_app/services/report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show FakeBackend;

DiaryEntry _food(String name, DateTime day) => DiaryEntry(
  id: name,
  date: day,
  mealId: 'dinner',
  foodId: name,
  foodName: name,
  grams: 100,
  macros: const Macros(kcal: 200, protein: 10, fat: 5, carbs: 25),
);

CoachContext _context({List<CheckIn> checkIns = const [], List<DiaryEntry> food = const []}) => CoachContext(
  name: 'Kate',
  profile: const UserProfile(
    goal: FitnessGoal.loseFat,
    sex: Sex.female,
    age: 31,
    heightCm: 168,
    weightKg: 63,
    screened: true,
    conditions: [Condition.gi],
  ),
  goals: const MacroGoals(kcal: 1700, protein: 130, fat: 55, carbs: 170),
  checkIns: checkIns,
  diary: food,
  foodHistory: food,
  mealsCompleted: 0,
  workouts: const [],
  cardio: const [],
  now: DateTime(2026, 12, 5),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final day = DateTime(2026, 12, 3);
  final checkIns = [
    CheckIn(id: 'a', date: DateTime(2026, 11, 28), weightKg: 63),
    CheckIn(
      id: 'b',
      date: DateTime(2026, 12, 5),
      weightKg: 64.1,
      cyclePhase: 'Not tracking',
      notes: 'I have problems with my gut, after garlic I get bloating',
    ),
  ];

  group('AI coach', () {
    test('the real coach gets all of this user\'s data and answers the chat', () async {
      final b = FakeBackend()..functions['coach'] = (body) => {'text': 'Hi Kate – garlic shows up 2× in your log.'};
      final coach = RemoteCoachService(b);
      final reply = await coach.chat(
        _context(checkIns: checkIns, food: [_food('Garlic bread', day), _food('Pasta with garlic', day)]),
        const [],
        'Why am I bloated?',
      );
      expect(reply, contains('garlic'));
      final (name, body) = b.calls.single;
      expect(name, 'coach');
      expect(body['mode'], 'chat');
      final data = body['data'] as Map<String, dynamic>;
      expect(data['menstrualCycleTracked'], isFalse);
      expect((data['foodLog14Days'] as List).map((e) => e['food']), contains('Garlic bread'));
      expect((data['checkIns'] as List).last['notes'], contains('garlic'));
      expect((data['profile'] as Map)['conditions'], contains('gi'));
    });

    test('a weekly assessment comes back with any proposed targets', () async {
      final b = FakeBackend()
        ..functions['coach'] = (body) => {
          'text': '## What changed\n• +1.1 kg, most likely water',
          'proposedGoals': {'kcal': 1650, 'protein': 130, 'carbs': 160, 'fat': 55},
        };
      final r = await RemoteCoachService(b).weeklyReview(_context(checkIns: checkIns));
      expect(r.text, contains('water'));
      expect(r.proposedGoals!.kcal, 1650);
      expect(b.calls.single.$2['mode'], 'review');
    });

    test('a server that is not set up gives an honest error, not a canned answer', () async {
      expect(() => RemoteCoachService(FakeBackend()).chat(_context(), const [], 'Hello'), throwsA(isA<Exception>()));
    });

    test('no period guess when the user does not track the cycle; gut notes point to the logged foods', () async {
      final r = await MockCoachService().weeklyReview(
        _context(checkIns: checkIns, food: [_food('Garlic bread', day), _food('Garlic soup', day)]),
      );
      expect(r.text.toLowerCase(), isNot(contains('cycle')));
      expect(r.text.toLowerCase(), isNot(contains('period')));
      expect(r.text, contains('garlic 2×'));
      expect(r.text, isNot(contains('Demo')));
    });

    test('with a server the app uses the real coach', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      final c = ProviderContainer(
        overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(FakeBackend())],
      );
      addTearDown(c.dispose);
      expect(c.read(coachServiceProvider), isA<RemoteCoachService>());
    });
  });

  group('report', () {
    test('the report holds only the recorded data; the AI assessment is separate', () {
      final r = ProgressReport(
        'Week',
        DateTime(2026, 11, 29),
        DateTime(2026, 12, 5),
        ReportInput(
          name: 'Kate',
          profile: null,
          goals: const MacroGoals(kcal: 1700, protein: 130, fat: 55, carbs: 170),
          activityGoals: const ActivityGoals(),
          checkIns: checkIns,
          diary: const [],
          completedMeals: const {},
          workouts: const [],
          cardio: const [],
          steps: const {},
          water: const {},
          coach: [
            CoachMessage(
              id: 'r',
              at: DateTime(2026, 12, 5, 9),
              fromUser: false,
              text: '## What changed',
              kind: CoachMessageKind.weeklyReview,
            ),
          ],
        ),
      );
      expect(r.after!.weightKg! - r.before!.weightKg!, closeTo(1.1, 0.001));
      expect(r.coachAssessments.single.text, '## What changed');
    });
  });

  group('screens', () {
    testWidgets('the terms scroll to the end with one tap', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LegalDocumentScreen(title: 'Terms', text: termsText),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('scrollDocument')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('acceptDocument')), findsOneWidget);
    });

    testWidgets('subscribing first explains the AI coach and asks the AI consent, which is logged', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      final c = ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]);
      addTearDown(c.dispose);
      c.read(accountProvider.notifier).acceptTerms();
      var result = false;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () async => result = await askAiConsent(context, ref, source: 'AI coach subscription'),
                child: const Text('Subscribe'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Subscribe'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiCoachIntro')), findsOneWidget);
      expect(find.textContaining('compares your new front, side and back photos'), findsOneWidget);
      expect(find.textContaining('OpenAI'), findsOneWidget);
      FilledButton ok() => tester.widget<FilledButton>(find.byKey(const Key('aiCoachIntroOk')));
      expect(ok().onPressed, isNull, reason: 'the consent must be ticked');
      await tester.ensureVisible(find.byKey(const Key('acceptAiProcessing')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('acceptAiProcessing')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('aiCoachIntroOk')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(c.read(accountProvider).consent!.aiProcessing, isTrue);
      final last = c.read(consentLogProvider).last;
      expect((last.purpose, last.granted, last.source), (ConsentPurpose.aiProcessing, true, 'AI coach subscription'));

      // Already given: not asked again.
      await tester.tap(find.text('Subscribe'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiCoachIntro')), findsNothing);
    });
  });

  test('accounts still default to no subscription', () {
    expect(const Account().premium, isFalse);
  });
}
