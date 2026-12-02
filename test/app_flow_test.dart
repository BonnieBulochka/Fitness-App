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
    testWidgets('guest sees registration gate on the food diary', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(overrides: [localStoreProvider.overrideWithValue(LocalStore(p))], child: const FitnessApp()),
      );
      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Create a free account to use the food diary'), findsOneWidget);
    });

    testWidgets('register button stays disabled until documents are scrolled and consents given', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(overrides: [localStoreProvider.overrideWithValue(LocalStore(p))], child: const FitnessApp()),
      );
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Alex');
      await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'alex@example.com');
      await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'secret123');

      final outer = find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first;
      // Scroll the page itself (a drag could land on the inner Terms box).
      Future<void> reveal(String key) async {
        final st = tester.state<ScrollableState>(outer);
        if (find.byKey(Key(key)).evaluate().isEmpty) {
          st.position.jumpTo(0);
          await tester.pump();
        }
        for (var i = 0; i < 40 && find.byKey(Key(key)).evaluate().isEmpty; i++) {
          st.position.jumpTo(st.position.pixels + 300);
          await tester.pump();
        }
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.pumpAndSettle();
      }

      FilledButton button() => tester.widget<FilledButton>(find.byKey(const Key('registerButton')));
      CheckboxListTile terms() => tester.widget<CheckboxListTile>(find.byKey(const Key('acceptTerms')));

      expect(terms().onChanged, isNull, reason: 'terms cannot be accepted before reading');
      await reveal('registerButton');
      expect(button().onPressed, isNull);

      for (final box in ['termsBox', 'privacyBox']) {
        await reveal(box);
        final inner = find.descendant(of: find.byKey(Key(box)), matching: find.byType(Scrollable));
        final pos = tester.state<ScrollableState>(inner).position;
        pos.jumpTo(pos.maxScrollExtent);
        await tester.pumpAndSettle();
      }
      await reveal('acceptTerms');
      expect(terms().onChanged, isNotNull);

      await reveal('acceptTerms');
      await tester.tap(find.byKey(const Key('acceptTerms')));
      await tester.pump();
      expect(button().onPressed, isNull, reason: 'health data consent still missing');

      await reveal('acceptHealth');
      await tester.tap(find.byKey(const Key('acceptHealth')));
      await tester.pump();
      expect(button().onPressed, isNotNull);

      await reveal('registerButton');
      await tester.tap(find.byKey(const Key('registerButton')));
      await tester.pumpAndSettle();
      // Registration continues into the questionnaire, which can be skipped.
      expect(find.text('What\'s your goal?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('skipQuestionnaire')));
      await tester.pumpAndSettle();
      expect(find.text('Food diary'), findsOneWidget);
      expect(find.text('Breakfast'), findsOneWidget);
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
      // All sets are listed up front, prefilled from last time.
      expect(find.byKey(const Key('done_0_0')), findsOneWidget);
      expect(find.byKey(const Key('done_0_1')), findsOneWidget);
      expect(tester.widget<TextField>(find.byKey(const Key('kg_0_0'))).controller!.text, '60');

      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pump();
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
