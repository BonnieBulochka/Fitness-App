import 'package:fitness_app/app.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/models/food.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/screens/workouts/workout_session_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Future<ProviderContainer> _container([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  return ProviderContainer(overrides: [localStoreProvider.overrideWithValue(LocalStore(p))]);
}

ConsentRecord _consent() => ConsentRecord(
  termsVersion: termsVersion,
  privacyVersion: privacyVersion,
  acceptedAt: DateTime.utc(2026, 11, 1),
  healthData: true,
  photos: true,
);

void main() {
  group('data layer', () {
    test('default meals are breakfast, lunch, dinner; custom meals persist', () async {
      final c = await _container();
      expect(c.read(mealSlotsProvider).map((m) => m.name), ['Breakfast', 'Lunch', 'Dinner']);
      c.read(mealSlotsProvider.notifier).upsert(const MealSlot(id: 'snack', name: 'Snack'));
      expect(c.read(mealSlotsProvider).length, 4);
    });

    test('logging food scales macros by grams', () async {
      final c = await _container();
      final oats = c.read(foodLibraryProvider.notifier).byId('std_oats')!;
      c.read(diaryProvider.notifier).log(day: DateTime(2026, 11, 29, 8), mealId: 'breakfast', food: oats, grams: 50);
      final e = c.read(diaryProvider).single;
      expect(e.date, DateTime(2026, 11, 29));
      expect(e.macros.kcal, closeTo(189.5, 0.01));
      expect(e.macros.protein, closeTo(6.6, 0.01));
    });

    test('user products are saved, standard foods are not duplicated', () async {
      final c = await _container();
      final before = c.read(foodLibraryProvider).length;
      c
          .read(foodLibraryProvider.notifier)
          .upsert(
            const FoodItem(
              id: 'mine',
              name: 'Protein bar',
              brand: 'X',
              barcode: '123',
              per100g: Macros(kcal: 380, protein: 30, fat: 12, carbs: 35),
            ),
          );
      expect(c.read(foodLibraryProvider).length, before + 1);
      expect(c.read(foodLibraryProvider.notifier).byBarcode('123')?.name, 'Protein bar');
      final stored = c.read(localStoreProvider).readList('foods_user');
      expect(stored.length, 1);
    });

    test('tracking requires registration with current consent', () async {
      final c = await _container();
      expect(c.read(accountProvider).canTrack, isFalse);
      c.read(accountProvider.notifier).register(email: 'a@b.co', name: 'A', consent: _consent());
      expect(c.read(accountProvider).canTrack, isTrue);
    });

    test('check-ins are kept in date order', () async {
      final c = await _container();
      final n = c.read(checkInsProvider.notifier);
      n.upsert(CheckIn(id: '2', date: DateTime(2026, 11, 20), weightKg: 70));
      n.upsert(CheckIn(id: '1', date: DateTime(2026, 11, 13), weightKg: 71));
      expect(c.read(checkInsProvider).map((e) => e.id), ['1', '2']);
    });

    test('delete account wipes all data', () async {
      final c = await _container();
      c.read(accountProvider.notifier).register(email: 'a@b.co', name: 'A', consent: _consent());
      c.read(checkInsProvider.notifier).upsert(CheckIn(id: '1', date: DateTime(2026, 11, 13)));
      await c.read(accountProvider.notifier).deleteAccountAndData();
      expect(c.read(accountProvider).isRegistered, isFalse);
      expect(c.read(checkInsProvider), isEmpty);
    });
  });

  group('UI', () {
    testWidgets('first launch asks for the terms and the data consent; a guest can then log food straight away', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(overrides: [localStoreProvider.overrideWithValue(LocalStore(p))], child: const FitnessApp()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Continue as guest'), findsNothing, reason: 'terms come first');
      final accept = find.byKey(const Key('acceptTermsGate'));
      expect(tester.widget<FilledButton>(accept).onPressed, isNull);
      await passTermsGate(tester);
      var log = LocalStore(p).readList('consent_log');
      expect(
        {for (final e in log) e['purpose']: e['granted']},
        {'terms': true, 'privacy': true, 'healthData': true, 'photos': true},
      );
      expect(log.every((e) => e['source'] == 'first launch' && e['subject'] == null), isTrue);

      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();
      // What an account adds, then on to the app.
      expect(find.byKey(const Key('signUpPrompt')), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      // No second consent prompt: the diary is ready.
      expect(find.text('Breakfast'), findsOneWidget);
      log = LocalStore(p).readList('consent_log');
      expect(log.where((e) => e['purpose'] == 'healthData'), hasLength(1));
    });

    testWidgets('register asks only name, email and optional marketing; first-launch consents are kept', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(overrides: [localStoreProvider.overrideWithValue(LocalStore(p))], child: const FitnessApp()),
      );
      await passTermsGate(tester);
      final before = LocalStore(p).readList('consent_log').length;
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      // The documents and data consents are not asked again.
      for (final k in ['termsDoc', 'privacyDoc', 'acceptHealth', 'acceptPhotos', 'acceptDataProcessing']) {
        expect(find.byKey(Key(k)), findsNothing);
      }

      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Alex');
      await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'alex@example.com');
      await tester.scrollUntilVisible(
        find.byKey(const Key('acceptMarketing')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('acceptMarketing')));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.byKey(const Key('registerButton')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();
      expect(find.text('What\'s your goal?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('skipQuestionnaire')));
      await tester.pumpAndSettle();
      expect(find.text('Food diary'), findsOneWidget);

      final log = LocalStore(p).readList('consent_log');
      final added = log.skip(before).toList();
      expect(added.map((e) => (e['purpose'], e['granted'], e['source'], e['subject'])), [
        ('marketing', true, 'registration', 'alex@example.com'),
      ]);
    });

    testWidgets('completing a set starts the rest countdown, a heavier set is a record', (tester) async {
      const routine = WorkoutRoutine(
        id: 'r',
        name: 'Legs',
        exercises: [RoutineExercise(exerciseId: 'ex_squat', sets: 2, reps: 8, weightKg: 60)],
      );
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      final store = LocalStore(p);
      await store.writeList('workout_logs', [
        WorkoutLog(
          id: 'old',
          routineId: 'r',
          routineName: 'Legs',
          date: DateTime(2026, 11, 1),
          sets: const [SetLog(exerciseId: 'ex_squat', reps: 8, weightKg: 60)],
        ).toJson(),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [localStoreProvider.overrideWithValue(store)],
          child: const MaterialApp(home: WorkoutSessionScreen(routine: routine)),
        ),
      );
      // All sets are listed up front, last time's numbers as suggestions:
      // the field itself is empty, so typing doesn't need deleting first.
      expect(find.byKey(const Key('done_0_0')), findsOneWidget);
      expect(find.byKey(const Key('done_0_1')), findsOneWidget);
      final kg = tester.widget<TextField>(find.byKey(const Key('kg_0_0')));
      expect(kg.controller!.text, '');
      expect(kg.decoration!.hintText, '60');
      expect(find.byKey(const Key('workoutClock')), findsOneWidget);

      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pump();
      // Ticking accepts the suggestion.
      expect(tester.widget<TextField>(find.byKey(const Key('kg_0_0'))).controller!.text, '60');
      expect(find.byKey(const Key('restCountdown')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('restCountdown'))).data, anyOf('2:00', '1:59'));

      // Heavier than ever before -> personal record.
      await tester.enterText(find.byKey(const Key('kg_0_1')), '65');
      await tester.tap(find.byKey(const Key('done_0_1')));
      await tester.pumpAndSettle();
      expect(find.text('New personal record! 🎉'), findsOneWidget);
      await tester.tap(find.text('Keep going 💪'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('finishWorkout')));
      await tester.pumpAndSettle();
      expect(find.text('Workout complete!'), findsOneWidget);
      expect(find.textContaining('Heaviest ever: 65 kg'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
