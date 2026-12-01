import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../models/account.dart';
import '../models/food.dart';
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
      aiProcessing: true,
    ),
  );
  account.setPremium(true);

  // ---- goals and an extra custom meal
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

  ref.read(onboardedProvider.notifier).done();
}
