import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/screens/workouts/workout_session_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  CardioSession watch({double kcal = 0, int minutes = 30, String notes = 'Imported from Pixel Watch'}) => CardioSession(
    id: 'watch_1',
    date: DateTime(2026, 12, 6),
    type: CardioType.running,
    minutes: minutes,
    kcal: kcal,
    distanceKm: 5,
    notes: notes,
  );

  test('a watch workout without calories gets an estimate, and says so', () {
    final c = watch().withKcalEstimate(60);
    // running MET 9.8 × 60 kg × 0.5 h
    expect(c.kcal, 294);
    expect(c.distanceKm, 5);
    expect(c.notes, 'Imported from Pixel Watch · calories estimated');
  });

  test('calories from the watch are kept as they are', () {
    final c = watch(kcal: 312).withKcalEstimate(60);
    expect(c.kcal, 312);
    expect(c.notes, 'Imported from Pixel Watch');
  });

  test('a workout with no duration is not estimated', () {
    expect(watch(minutes: 0).withKcalEstimate(60).kcal, 0);
  });

  test('body weight: latest check-in, else questionnaire, else 70 kg', () async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    final c = ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]);
    addTearDown(c.dispose);
    expect(c.read(bodyWeightProvider), 70);
    c.read(checkInsProvider.notifier).upsert(CheckIn(id: 'a', date: DateTime(2026, 11, 1), weightKg: 64));
    c.read(checkInsProvider.notifier).upsert(CheckIn(id: 'b', date: DateTime(2026, 12, 1), weightKg: 62.5));
    expect(c.read(bodyWeightProvider), 62.5);
  });

  group('live workout', () {
    // Squat (barbell, needs a weight) and cable crunch (core, weight optional).
    const routine = WorkoutRoutine(
      id: 'r',
      name: 'Legs & abs',
      exercises: [
        RoutineExercise(exerciseId: 'ex_squat', sets: 1, reps: 8, restSeconds: 0),
        RoutineExercise(exerciseId: 'ex_cable_crunch', sets: 1, reps: 15, restSeconds: 0),
      ],
    );

    Future<ProviderContainer> start(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      final c = ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]);
      addTearDown(c.dispose);
      c.read(routinesProvider.notifier).upsert(routine);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(home: WorkoutSessionScreen(routine: routine)),
        ),
      );
      return c;
    }

    testWidgets('a core set can be completed without a weight; others still need one', (tester) async {
      await start(tester);
      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pump();
      expect(find.text('Enter your working weight (kg) first'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);

      await tester.tap(find.byKey(const Key('done_1_0')));
      await tester.pump();
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an exercise can be removed mid-workout; the routine keeps it', (tester) async {
      final c = await start(tester);
      await tester.enterText(find.byKey(const Key('kg_0_0')), '60');
      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pump();

      // A completed set asks first.
      await tester.tap(find.byKey(const Key('removeExercise_0')));
      await tester.pumpAndSettle();
      expect(find.text('Remove Barbell back squat?'), findsOneWidget);
      expect(find.text('Only today'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirmRemoveExercise')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('done_0_0')), findsNothing);
      expect(find.text('Barbell back squat'), findsNothing);

      await tester.tap(find.byKey(const Key('done_1_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('finishWorkout')));
      await tester.pumpAndSettle();
      final log = c.read(workoutLogsProvider).single;
      expect(log.sets.map((s) => s.exerciseId), ['ex_cable_crunch']);
      expect(log.sets.single.weightKg, isNull);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      final saved = c.read(routinesProvider).single;
      expect(saved.exercises.map((e) => e.exerciseId), ['ex_squat', 'ex_cable_crunch']);
      expect(saved.exercises.first.weightKg, isNull); // squat left as it was
    });
  });
}
