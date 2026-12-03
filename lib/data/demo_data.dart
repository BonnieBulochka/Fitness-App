import 'strength_split.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../models/account.dart';
import '../models/food.dart';
import '../models/profile.dart';
import '../models/progress.dart';
import '../models/workout.dart';
import 'providers.dart';

/// Signs in a fake, fully consented premium user and fills the app with
/// sample data, so every screen can be tried without a backend.
///
/// Debug builds only (the buttons calling this are hidden behind kDebugMode).
/// Remove together with those buttons once Supabase Auth is in place.
/// Fixed ids make it safe to run more than once.
void loadDemoAccount(WidgetRef ref) {
  final now = DateTime.now();
  final today = dateOnly(now);

  // ---- account: registered, all consents, AI coach subscription active
  final account = ref.read(accountProvider.notifier);
  account.register(
    email: 'demo@example.com',
    name: 'Demo User',
    consent: ConsentRecord(
      termsVersion: termsVersion,
      privacyVersion: privacyVersion,
      acceptedAt: now.subtract(const Duration(days: 56)),
      healthData: true,
      photos: true,
      aiProcessing: true,
    ),
  );
  account.setPremium(true);

  // ---- questionnaire answers and goals
  ref
      .read(profileProvider.notifier)
      .set(
        const UserProfile(
          goal: FitnessGoal.loseFat,
          sex: Sex.female,
          age: 31,
          heightCm: 168,
          weightKg: 74,
          targetWeightKg: 66,
          activity: ActivityLevel.light,
          experience: Experience.intermediate,
          trainingDaysPerWeek: 4,
          sleepHours: 7,
          mealsPerDay: 4,
          targetAreas: ['Rounder, bigger glutes', 'Tiny waist', 'Defined back / V-taper'],
          coachIntakeDone: true,
          notes: 'Would love to do a bikini competition next year.',
        ),
      );
  ref.read(goalsProvider.notifier).set(const MacroGoals(kcal: 1900, protein: 140, fat: 60, carbs: 195));
  ref.read(mealSlotsProvider.notifier).upsert(const MealSlot(id: 'demo_snacks', name: 'Snacks'));

  // ---- a scanned product in the user's library
  const bar = FoodItem(
    id: 'demo_protein_bar',
    name: 'Protein bar chocolate',
    brand: 'DemoBrand',
    barcode: '4000000000017',
    per100g: Macros(kcal: 365, protein: 33, fat: 12, carbs: 30, fiber: 14, sugar: 3),
    source: FoodSource.scanned,
  );
  final foods = ref.read(foodLibraryProvider.notifier)..upsert(bar);

  // ---- food diary: the last 7 days including today
  const menu = <String, List<(String, double)>>{
    'breakfast': [('std_oats', 50), ('std_greek_yogurt', 150), ('std_blueberries', 80)],
    'lunch': [('std_chicken_breast', 150), ('std_rice_brown', 180), ('std_broccoli', 120)],
    'dinner': [('std_salmon', 140), ('std_sweet_potato', 200), ('std_spinach', 60), ('std_olive_oil', 8)],
    'demo_snacks': [('demo_protein_bar', 45), ('std_apple', 150)],
  };
  final diary = ref.read(diaryProvider.notifier);
  for (var d = 0; d < 7; d++) {
    final day = today.subtract(Duration(days: d));
    var n = 0;
    menu.forEach((mealId, items) {
      // Vary portions a little per day; leave today's dinner unlogged.
      if (d == 0 && mealId == 'dinner') return;
      for (final (foodId, grams) in items) {
        final food = foods.byId(foodId);
        if (food == null) continue;
        final g = grams * (1 + ((d + n) % 3 - 1) * 0.1);
        diary.upsert(
          DiaryEntry(
            id: 'demo_entry_${d}_${n++}',
            date: day,
            mealId: mealId,
            foodId: food.id,
            foodName: food.displayName,
            grams: g,
            macros: food.per100g.scale(g / 100),
          ),
        );
      }
    });
  }

  // ---- 8 weekly check-ins with a steady downward trend
  final checkIns = ref.read(checkInsProvider.notifier);
  for (var w = 0; w < 8; w++) {
    final weeksAgo = 7 - w;
    checkIns.upsert(
      CheckIn(
        id: 'demo_checkin_$w',
        date: today.subtract(Duration(days: weeksAgo * 7)),
        weightKg: 74.0 - w * 0.45 + (w.isOdd ? 0.2 : 0),
        waistCm: 82.0 - w * 0.6,
        hipsCm: 101.0 - w * 0.4,
        armCm: 29.5 - w * 0.1,
        thighCm: 58.0 - w * 0.3,
        energy: 3 + (w ~/ 3),
        sleep: w.isEven ? 4 : 3,
        hunger: w < 3 ? 4 : 3,
        stress: w == 5 ? 4 : 2,
        motivation: w == 5 ? 2 : 4,
        digestion: 4,
        soreness: w.isEven ? 3 : 2,
        dietAdherence: w == 5 ? 3 : 4,
        trainingAdherence: w == 5 ? 3 : 5,
        wins: w == 7 ? 'New squat record and my jeans fit better' : '',
        challenges: w == 7 ? 'Weekend snacking' : '',
        avgSteps: 7200 + w * 250,
        avgWaterMl: 2100 + w * 50,
        notes: switch (w) {
          0 => 'Starting point. Want to lose fat and keep strength.',
          5 => 'Busy week at work, missed one workout.',
          7 => 'Feeling stronger, jeans fit better.',
          _ => '',
        },
        avgActiveKcal: 380 + w * 25.0,
      ),
    );
  }

  // ---- workout routines
  final routines = ref.read(routinesProvider.notifier);
  routines.upsert(
    const WorkoutRoutine(
      id: 'demo_routine_lower',
      name: 'Lower body A',
      exercises: [
        RoutineExercise(exerciseId: 'ex_squat', sets: 4, reps: 8, weightKg: 50),
        RoutineExercise(exerciseId: 'ex_rdl', sets: 3, reps: 10, weightKg: 40),
        RoutineExercise(exerciseId: 'ex_hip_thrust', sets: 3, reps: 12, weightKg: 60),
        RoutineExercise(exerciseId: 'ex_plank', sets: 3, reps: null, durationSeconds: 45, restSeconds: 60),
      ],
    ),
  );
  routines.upsert(
    const WorkoutRoutine(
      id: 'demo_routine_upper',
      name: 'Upper body A',
      exercises: [
        RoutineExercise(exerciseId: 'ex_lat_pulldown', sets: 3, reps: 10, weightKg: 35),
        RoutineExercise(exerciseId: 'ex_ohp', sets: 3, reps: 8, weightKg: 20),
        RoutineExercise(exerciseId: 'ex_row', sets: 3, reps: 10, weightKg: 14),
        RoutineExercise(exerciseId: 'ex_lateral_raise', sets: 3, reps: 15, weightKg: 5, restSeconds: 60),
      ],
    ),
  );

  for (final r in strengthSplit) {
    routines.upsert(r);
  }

  // ---- user recipes: one shared with the community, one private
  final recipes = ref.read(recipesProvider.notifier);
  recipes.upsert(
    const Recipe(
      id: 'demo_recipe_shakshuka',
      title: 'Spinach shakshuka',
      author: 'Demo User',
      servings: 2,
      mine: true,
      visibility: RecipeVisibility.community,
      ingredients: ['4 eggs', '400 g chopped tomatoes', '100 g spinach', '1 tsp olive oil', 'Cumin, paprika'],
      steps: ['Simmer tomatoes with spices for 10 min.', 'Stir in spinach.', 'Crack in eggs, cover, cook 6 min.'],
      kcal: 265,
      protein: 17,
      fat: 15,
      carbs: 12,
    ),
  );
  recipes.upsert(
    const Recipe(
      id: 'demo_recipe_pb_yogurt',
      title: 'Peanut butter yogurt bowl',
      author: 'Demo User',
      servings: 1,
      mine: true,
      ingredients: ['200 g Greek yogurt 0%', '15 g peanut butter', '1 banana'],
      steps: ['Mix yogurt with peanut butter.', 'Top with sliced banana.'],
      kcal: 320,
      protein: 24,
      fat: 9,
      carbs: 36,
    ),
  );

  // ---- 8 weeks of training history with steady progression (charts + PRs)
  final logs = ref.read(workoutLogsProvider.notifier);
  for (var w = 0; w < 8; w++) {
    // Week w's workouts: lower body 4 days and upper body 2 days before that week's check-in.
    final checkInDay = today.subtract(Duration(days: (7 - w) * 7));
    List<SetLog> sets(String id, int n, int reps, double kg) => [
      for (var i = 0; i < n; i++) SetLog(exerciseId: id, reps: reps - (i == n - 1 ? 1 : 0), weightKg: kg),
    ];
    logs.upsert(
      WorkoutLog(
        id: 'demo_log_lower_$w',
        routineId: 'demo_routine_lower',
        routineName: 'Lower body A',
        date: checkInDay.subtract(const Duration(days: 4)).add(const Duration(hours: 18)),
        durationMinutes: 55,
        sets: [
          ...sets('ex_squat', 4, 8, 40 + w * 2.5),
          ...sets('ex_rdl', 3, 10, 32.5 + (w ~/ 2) * 2.5),
          ...sets('ex_hip_thrust', 3, 10 + (w % 3), 50 + w * 5),
          for (var i = 0; i < 3; i++) SetLog(exerciseId: 'ex_plank', reps: 1, durationSeconds: 30 + w * 5),
        ],
      ),
    );
    logs.upsert(
      WorkoutLog(
        id: 'demo_log_upper_$w',
        routineId: 'demo_routine_upper',
        routineName: 'Upper body A',
        date: checkInDay.subtract(const Duration(days: 2)).add(const Duration(hours: 18)),
        durationMinutes: 48,
        sets: [
          ...sets('ex_lat_pulldown', 3, 10, 27.5 + (w ~/ 2) * 2.5),
          ...sets('ex_ohp', 3, 8 + (w % 2), 14 + (w ~/ 3) * 2),
          ...sets('ex_row', 3, 10, 10 + (w ~/ 2) * 2),
          ...sets('ex_lateral_raise', 3, 12 + (w % 4), 4 + (w ~/ 4) * 1.0),
        ],
      ),
    );
  }

  // ---- cardio this week and last week
  final cardio = ref.read(cardioProvider.notifier);
  const plan = <(int, CardioType, int, double?, double?)>[
    (0, CardioType.treadmillWalk, 35, 3.2, 10),
    (2, CardioType.stairmaster, 20, null, null),
    (4, CardioType.walking, 50, 4.6, null),
    (8, CardioType.treadmillWalk, 30, 2.8, 8),
    (11, CardioType.cycling, 40, 15, null),
  ];
  for (final (daysAgo, type, min, km, incline) in plan) {
    cardio.upsert(
      CardioSession(
        id: 'demo_cardio_$daysAgo',
        date: today.subtract(Duration(days: daysAgo)).add(const Duration(hours: 7)),
        type: type,
        minutes: min,
        distanceKm: km,
        inclinePercent: incline,
        kcal: CardioSession.estimateKcal(type, min, 71, incline: incline),
      ),
    );
  }

  // ---- meals ticked off as done (past days, not today)
  final done = ref.read(completedMealsProvider.notifier);
  for (var d = 1; d < 7; d++) {
    for (final meal in ['breakfast', 'lunch', 'dinner']) {
      if (!done.isDone(today.subtract(Duration(days: d)), meal)) done.toggle(today.subtract(Duration(days: d)), meal);
    }
  }

  // ---- activity goals, steps and water for the last 14 days
  ref
      .read(activityGoalsProvider.notifier)
      .set(const ActivityGoals(steps: 10000, waterMl: 2500, workoutsPerWeek: 4, cardioMinutesPerWeek: 120));
  final steps = ref.read(stepsProvider.notifier), water = ref.read(waterProvider.notifier);
  for (var d = 1; d < 14; d++) {
    final day = today.subtract(Duration(days: d));
    steps.set(day, 6500 + (d * 1373) % 5200);
    water.set(day, 1750 + (d * 250) % 1250);
  }
  water.set(today, 1250);
  steps.set(today, 6840);

  ref.read(onboardedProvider.notifier).done();
}
