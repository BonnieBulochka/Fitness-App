import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/food.dart';
import 'package:fitness_app/models/profile.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/services/coach_service.dart';
import 'package:fitness_app/services/records.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final p = await SharedPreferences.getInstance();
  return ProviderContainer(overrides: [localStoreProvider.overrideWithValue(LocalStore(p))]);
}

void main() {
  group('macros from questionnaire', () {
    const base = UserProfile(
      goal: FitnessGoal.loseFat,
      sex: Sex.female,
      age: 30,
      heightCm: 165,
      weightKg: 70,
      activity: ActivityLevel.moderate,
    );

    test('fat loss: deficit, high protein, macros add up', () {
      // BMR = 700 + 1031.25 - 150 - 161 = 1420.25; TDEE × 1.55 = 2201.4
      expect(base.tdee, closeTo(2201.4, 0.1));
      final g = base.recommendedGoals();
      expect(g.kcal, 1760);
      expect(g.protein, 154);
      expect(g.protein * 4 + g.carbs * 4 + g.fat * 9, closeTo(g.kcal, 10));
    });

    test('lean gain eats more than fat loss', () {
      final gain = UserProfile.fromJson({...base.toJson(), 'goal': 'leanGain'}).recommendedGoals();
      expect(gain.kcal, greaterThan(base.tdee));
      expect(gain.kcal, greaterThan(base.recommendedGoals().kcal));
    });
  });

  group('personal records', () {
    const history = [
      SetLog(exerciseId: 'ex_squat', reps: 8, weightKg: 60),
      SetLog(exerciseId: 'ex_squat', reps: 6, weightKg: 65),
    ];

    test('heavier weight is a record', () {
      final r = checkRecord(const SetLog(exerciseId: 'ex_squat', reps: 3, weightKg: 70), history);
      expect(r?.message, contains('Heaviest ever: 70 kg'));
    });

    test('more reps at the same weight is a record', () {
      final r = checkRecord(const SetLog(exerciseId: 'ex_squat', reps: 9, weightKg: 60), history);
      expect(r?.message, contains('Rep record: 9 reps at 60 kg'));
    });

    test('a normal set and the first ever set are not records', () {
      expect(checkRecord(const SetLog(exerciseId: 'ex_squat', reps: 8, weightKg: 60), history), isNull);
      expect(checkRecord(const SetLog(exerciseId: 'ex_rdl', reps: 8, weightKg: 60), history), isNull);
    });

    test('series marks record workouts', () {
      final logs = [
        for (final (i, kg) in [(1, 50.0), (2, 55.0), (3, 52.5), (4, 60.0)])
          WorkoutLog(
            id: '$i',
            routineId: 'r',
            routineName: 'R',
            date: DateTime(2026, 11, i),
            sets: [SetLog(exerciseId: 'ex_squat', reps: 8, weightKg: kg)],
          ),
      ];
      final s = strengthSeries('ex_squat', logs, StrengthMetric.topWeight);
      expect(s.map((p) => p.record), [false, true, false, true]);
    });
  });

  group('food diary', () {
    test('meals can be marked done per day', () async {
      final c = await _container();
      final day = DateTime(2026, 12, 1);
      c.read(completedMealsProvider.notifier).toggle(day, 'breakfast');
      expect(c.read(completedMealsProvider.notifier).isDone(day, 'breakfast'), isTrue);
      expect(c.read(completedMealsProvider.notifier).isDone(DateTime(2026, 12, 2), 'breakfast'), isFalse);
      c.read(completedMealsProvider.notifier).toggle(day, 'breakfast');
      expect(c.read(completedMealsProvider.notifier).isDone(day, 'breakfast'), isFalse);
    });

    test('default meals can be renamed and removed for good', () async {
      final c = await _container();
      final n = c.read(mealSlotsProvider.notifier);
      n.upsert(MealSlot.defaults.first.rename('Brunch'));
      for (final m in MealSlot.defaults.skip(1)) {
        n.remove(m.id);
      }
      n.remove('breakfast');
      expect(c.read(mealSlotsProvider), isEmpty);
      c.invalidate(mealSlotsProvider);
      expect(c.read(mealSlotsProvider), isEmpty, reason: 'defaults must not come back after removal');
    });
  });

  test('old check-ins with unlabelled photos load as front/side/back', () {
    final c = CheckIn.fromJson({
      'id': '1',
      'date': '2026-11-01T00:00:00.000',
      'photoPaths': ['a.jpg', 'b.jpg'],
    });
    expect(c.photos, {PhotoPose.front: 'a.jpg', PhotoPose.side: 'b.jpg'});
    expect(CheckIn.fromJson(c.toJson()).photos, c.photos);
  });

  test('cardio kcal estimate grows with incline', () {
    final flat = CardioSession.estimateKcal(CardioType.treadmillWalk, 30, 70);
    final hill = CardioSession.estimateKcal(CardioType.treadmillWalk, 30, 70, incline: 10);
    expect(flat, closeTo(157.5, 0.1));
    expect(hill, greaterThan(flat));
  });

  test('weekly review covers every area and proposes a cut when loss stalls', () async {
    final today = DateTime(2026, 12, 1);
    final review = await MockCoachService().weeklyReview(
      CoachContext(
        name: 'Alex',
        profile: const UserProfile(goal: FitnessGoal.loseFat, sex: Sex.female, age: 30, heightCm: 165, weightKg: 70),
        goals: const MacroGoals(kcal: 1800, protein: 140, fat: 60, carbs: 180),
        checkIns: [
          CheckIn(id: 'a', date: today.subtract(const Duration(days: 7)), weightKg: 70, waistCm: 80),
          CheckIn(
            id: 'b',
            date: today,
            weightKg: 70,
            waistCm: 80,
            notes: 'Busy week at work',
            photos: const {PhotoPose.front: 'f', PhotoPose.side: 's', PhotoPose.back: 'b'},
          ),
        ],
        diary: [
          for (var d = 0; d < 7; d++)
            DiaryEntry(
              id: '$d',
              date: today.subtract(Duration(days: d)),
              mealId: 'lunch',
              foodId: 'x',
              foodName: 'x',
              grams: 100,
              macros: const Macros(kcal: 1800, protein: 140, fat: 60, carbs: 180),
            ),
        ],
        mealsCompleted: 18,
        workouts: const [],
        cardio: const [],
        now: today,
      ),
    );
    for (final h in [
      '## Results',
      '## Nutrition',
      '## Training',
      '## Cardio & activity',
      '## Photos',
      '## Your notes',
      '## Plan for next week',
    ]) {
      expect(review.text, contains(h));
    }
    expect(review.text, contains('Busy weeks happen'));
    expect(review.proposedGoals?.kcal, 1650);
  });
}
