import '../models/food.dart';
import '../models/progress.dart';
import '../models/workout.dart';

/// Standard foods, values per 100 g, rounded from USDA FoodData Central.
/// In production this table is imported from FoodData Central (public domain)
/// into the backend database.
const standardFoods = <FoodItem>[
  FoodItem(
    id: 'std_apple',
    name: 'Apple, raw',
    source: FoodSource.standard,
    per100g: Macros(kcal: 52, protein: 0.3, fat: 0.2, carbs: 13.8, fiber: 2.4, sugar: 10.4),
    micros: {'Vitamin C (mg)': 4.6},
  ),
  FoodItem(
    id: 'std_banana',
    name: 'Banana, raw',
    source: FoodSource.standard,
    per100g: Macros(kcal: 89, protein: 1.1, fat: 0.3, carbs: 22.8, fiber: 2.6, sugar: 12.2),
    micros: {'Potassium (mg)': 358},
  ),
  FoodItem(
    id: 'std_orange',
    name: 'Orange, raw',
    source: FoodSource.standard,
    per100g: Macros(kcal: 47, protein: 0.9, fat: 0.1, carbs: 11.8, fiber: 2.4, sugar: 9.4),
    micros: {'Vitamin C (mg)': 53.2},
  ),
  FoodItem(
    id: 'std_blueberries',
    name: 'Blueberries, raw',
    source: FoodSource.standard,
    per100g: Macros(kcal: 57, protein: 0.7, fat: 0.3, carbs: 14.5, fiber: 2.4, sugar: 10),
  ),
  FoodItem(
    id: 'std_oats',
    name: 'Oats, rolled, dry',
    source: FoodSource.standard,
    per100g: Macros(kcal: 379, protein: 13.2, fat: 6.5, carbs: 67.7, fiber: 10.1, sugar: 1),
  ),
  FoodItem(
    id: 'std_rice_white',
    name: 'Rice, white, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 130, protein: 2.7, fat: 0.3, carbs: 28.2, fiber: 0.4),
  ),
  FoodItem(
    id: 'std_rice_brown',
    name: 'Rice, brown, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 123, protein: 2.7, fat: 1, carbs: 25.6, fiber: 1.6),
  ),
  FoodItem(
    id: 'std_pasta',
    name: 'Pasta, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 158, protein: 5.8, fat: 0.9, carbs: 30.9, fiber: 1.8),
  ),
  FoodItem(
    id: 'std_quinoa',
    name: 'Quinoa, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 120, protein: 4.4, fat: 1.9, carbs: 21.3, fiber: 2.8),
  ),
  FoodItem(
    id: 'std_bread_wholemeal',
    name: 'Bread, wholemeal',
    source: FoodSource.standard,
    per100g: Macros(kcal: 247, protein: 13, fat: 3.4, carbs: 41, fiber: 7),
  ),
  FoodItem(
    id: 'std_potato',
    name: 'Potato, boiled',
    source: FoodSource.standard,
    per100g: Macros(kcal: 87, protein: 1.9, fat: 0.1, carbs: 20.1, fiber: 1.8),
  ),
  FoodItem(
    id: 'std_sweet_potato',
    name: 'Sweet potato, baked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 90, protein: 2, fat: 0.2, carbs: 20.7, fiber: 3.3),
  ),
  FoodItem(
    id: 'std_chicken_breast',
    name: 'Chicken breast, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 165, protein: 31, fat: 3.6, carbs: 0),
  ),
  FoodItem(
    id: 'std_salmon',
    name: 'Salmon, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 206, protein: 22.1, fat: 12.4, carbs: 0),
  ),
  FoodItem(
    id: 'std_tuna',
    name: 'Tuna, canned in water',
    source: FoodSource.standard,
    per100g: Macros(kcal: 116, protein: 25.5, fat: 0.8, carbs: 0),
  ),
  FoodItem(
    id: 'std_beef_lean',
    name: 'Beef mince, 5% fat, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 164, protein: 26, fat: 6.5, carbs: 0),
  ),
  FoodItem(
    id: 'std_egg',
    name: 'Egg, whole, boiled',
    source: FoodSource.standard,
    per100g: Macros(kcal: 155, protein: 12.6, fat: 10.6, carbs: 1.1),
  ),
  FoodItem(
    id: 'std_greek_yogurt',
    name: 'Greek yogurt, 0% fat',
    source: FoodSource.standard,
    per100g: Macros(kcal: 59, protein: 10.3, fat: 0.4, carbs: 3.6, sugar: 3.2),
  ),
  FoodItem(
    id: 'std_milk',
    name: 'Milk, semi-skimmed',
    source: FoodSource.standard,
    per100g: Macros(kcal: 46, protein: 3.4, fat: 1.6, carbs: 4.8, sugar: 4.8),
  ),
  FoodItem(
    id: 'std_cottage',
    name: 'Cottage cheese',
    source: FoodSource.standard,
    per100g: Macros(kcal: 98, protein: 11.1, fat: 4.3, carbs: 3.4),
  ),
  FoodItem(
    id: 'std_tofu',
    name: 'Tofu, firm',
    source: FoodSource.standard,
    per100g: Macros(kcal: 144, protein: 17.3, fat: 8.7, carbs: 2.8, fiber: 2.3),
  ),
  FoodItem(
    id: 'std_lentils',
    name: 'Lentils, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 116, protein: 9, fat: 0.4, carbs: 20.1, fiber: 7.9),
  ),
  FoodItem(
    id: 'std_chickpeas',
    name: 'Chickpeas, cooked',
    source: FoodSource.standard,
    per100g: Macros(kcal: 164, protein: 8.9, fat: 2.6, carbs: 27.4, fiber: 7.6),
  ),
  FoodItem(
    id: 'std_broccoli',
    name: 'Broccoli, raw',
    source: FoodSource.standard,
    per100g: Macros(kcal: 34, protein: 2.8, fat: 0.4, carbs: 6.6, fiber: 2.6),
    micros: {'Vitamin C (mg)': 89.2},
  ),
  FoodItem(
    id: 'std_spinach',
    name: 'Spinach, raw',
    source: FoodSource.standard,
    per100g: Macros(kcal: 23, protein: 2.9, fat: 0.4, carbs: 3.6, fiber: 2.2),
    micros: {'Iron (mg)': 2.7},
  ),
  FoodItem(
    id: 'std_tomato',
    name: 'Tomato, raw',
    source: FoodSource.standard,
    per100g: Macros(kcal: 18, protein: 0.9, fat: 0.2, carbs: 3.9, fiber: 1.2),
  ),
  FoodItem(
    id: 'std_avocado',
    name: 'Avocado',
    source: FoodSource.standard,
    per100g: Macros(kcal: 160, protein: 2, fat: 14.7, carbs: 8.5, fiber: 6.7),
  ),
  FoodItem(
    id: 'std_almonds',
    name: 'Almonds',
    source: FoodSource.standard,
    per100g: Macros(kcal: 579, protein: 21.2, fat: 49.9, carbs: 21.6, fiber: 12.5),
  ),
  FoodItem(
    id: 'std_peanut_butter',
    name: 'Peanut butter',
    source: FoodSource.standard,
    per100g: Macros(kcal: 588, protein: 25, fat: 50, carbs: 20, fiber: 6),
  ),
  FoodItem(
    id: 'std_olive_oil',
    name: 'Olive oil',
    source: FoodSource.standard,
    per100g: Macros(kcal: 884, protein: 0, fat: 100, carbs: 0),
  ),
];

const exerciseLibrary = <Exercise>[
  Exercise(
    id: 'ex_squat',
    name: 'Barbell back squat',
    muscleGroup: 'Legs',
    equipment: 'Barbell',
    instructions: 'Bar on upper back, feet shoulder-width. Sit down and back until thighs are parallel, then drive up through the heels.',
  ),
  Exercise(
    id: 'ex_goblet_squat',
    name: 'Goblet squat',
    muscleGroup: 'Legs',
    equipment: 'Dumbbell',
    instructions: 'Hold a dumbbell at your chest, elbows inside the knees at the bottom. Keep the chest up.',
  ),
  Exercise(
    id: 'ex_rdl',
    name: 'Romanian deadlift',
    muscleGroup: 'Hamstrings',
    equipment: 'Barbell',
    instructions:
        'Soft knees, hinge at the hips with a flat back until you feel the hamstrings stretch, then stand tall.',
  ),
  Exercise(
    id: 'ex_hip_thrust',
    name: 'Hip thrust',
    muscleGroup: 'Glutes',
    equipment: 'Barbell',
    instructions: 'Upper back on a bench, bar over the hips. Drive the hips up until the body is in a straight line, squeeze the glutes.',
  ),
  Exercise(
    id: 'ex_lunge',
    name: 'Walking lunge',
    muscleGroup: 'Legs',
    equipment: 'Dumbbells',
    instructions:
        'Step forward and lower the back knee towards the floor. Push through the front heel into the next step.',
  ),
  Exercise(
    id: 'ex_bench',
    name: 'Bench press',
    muscleGroup: 'Chest',
    equipment: 'Barbell',
    instructions: 'Shoulder blades squeezed, lower the bar to mid-chest, press up over the shoulders.',
  ),
  Exercise(
    id: 'ex_pushup',
    name: 'Push-up',
    muscleGroup: 'Chest',
    equipment: 'Bodyweight',
    instructions: 'Hands under shoulders, body in a straight line. Lower the chest to the floor and press back up.',
  ),
  Exercise(
    id: 'ex_row',
    name: 'Dumbbell row',
    muscleGroup: 'Back',
    equipment: 'Dumbbell',
    instructions: 'One hand on a bench, pull the dumbbell towards the hip, keep the back flat.',
  ),
  Exercise(
    id: 'ex_lat_pulldown',
    name: 'Lat pulldown',
    muscleGroup: 'Back',
    equipment: 'Cable',
    instructions: 'Pull the bar to the upper chest, elbows down and back, control the way up.',
  ),
  Exercise(
    id: 'ex_ohp',
    name: 'Overhead press',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbells',
    instructions: 'Press the dumbbells from shoulder height to overhead without arching the lower back.',
  ),
  Exercise(
    id: 'ex_lateral_raise',
    name: 'Lateral raise',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbells',
    instructions: 'Raise the dumbbells out to the side to shoulder height with a slight bend in the elbows.',
  ),
  Exercise(
    id: 'ex_curl',
    name: 'Biceps curl',
    muscleGroup: 'Arms',
    equipment: 'Dumbbells',
    instructions: 'Elbows by your sides, curl the weights up and lower slowly.',
  ),
  Exercise(
    id: 'ex_triceps',
    name: 'Triceps rope pushdown',
    muscleGroup: 'Arms',
    equipment: 'Cable',
    instructions: 'Elbows fixed at your sides, push the rope down and spread it at the bottom.',
  ),
  Exercise(
    id: 'ex_plank',
    name: 'Plank',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    timed: true,
    instructions: 'Forearms under shoulders, body in a straight line. Brace the core and hold.',
  ),
  Exercise(
    id: 'ex_dead_bug',
    name: 'Dead bug',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions:
        'On your back, arms up, knees at 90°. Lower the opposite arm and leg while keeping the lower back down.',
  ),
  Exercise(
    id: 'ex_jump_rope',
    name: 'Jump rope',
    muscleGroup: 'Cardio',
    equipment: 'Rope',
    timed: true,
    instructions: 'Light, quick jumps on the balls of your feet, turning the rope with the wrists.',
  ),
  Exercise(
    id: 'ex_bulgarian',
    name: 'Bulgarian split squat',
    muscleGroup: 'Glutes',
    equipment: 'Dumbbells',
    instructions:
        'Rear foot on a bench, lean the torso slightly forward and sink straight down. Drive through the front heel.',
  ),
  Exercise(
    id: 'ex_cable_kickback',
    name: 'Cable glute kickback',
    muscleGroup: 'Glutes',
    equipment: 'Cable',
    instructions: 'Ankle strap on, slight forward lean. Kick the leg back and up without arching the lower back; squeeze at the top.',
  ),
  Exercise(
    id: 'ex_abduction',
    name: 'Hip abduction machine',
    muscleGroup: 'Glutes',
    equipment: 'Machine',
    instructions: 'Lean slightly forward, push the knees out against the pads, pause, control the way back.',
  ),
  Exercise(
    id: 'ex_glute_bridge',
    name: 'Glute bridge',
    muscleGroup: 'Glutes',
    equipment: 'Bodyweight',
    instructions: 'Lying on your back, feet flat. Drive the hips up by squeezing the glutes, ribs down, pause one second at the top.',
  ),
  Exercise(
    id: 'ex_step_up',
    name: 'Dumbbell step-up',
    muscleGroup: 'Glutes',
    equipment: 'Dumbbells',
    instructions: 'Whole foot on a knee-high box. Push through the heel to stand up, lower slowly; do not push off the back foot.',
  ),
  Exercise(
    id: 'ex_sl_rdl',
    name: 'Single-leg Romanian deadlift',
    muscleGroup: 'Hamstrings',
    equipment: 'Dumbbell',
    instructions:
        'Weight in the opposite hand, hinge on one leg with hips square until you feel a deep hamstring stretch.',
  ),
  Exercise(
    id: 'ex_cable_row',
    name: 'Seated cable row',
    muscleGroup: 'Back',
    equipment: 'Cable',
    instructions: 'Chest up, pull the handle to the lower ribs leading with the elbows, squeeze the shoulder blades, stretch forward under control.',
  ),
  Exercise(
    id: 'ex_straight_arm',
    name: 'Straight-arm pulldown',
    muscleGroup: 'Back',
    equipment: 'Cable',
    instructions: 'Arms almost straight, hinge slightly and sweep the bar to the thighs using the lats. No elbow bend.',
  ),
  Exercise(
    id: 'ex_face_pull',
    name: 'Face pull',
    muscleGroup: 'Shoulders',
    equipment: 'Cable',
    instructions: 'Rope at face height. Pull towards the forehead, elbows high, finish with the hands beside the ears.',
  ),
  Exercise(
    id: 'ex_back_ext',
    name: 'Back extension',
    muscleGroup: 'Back',
    equipment: 'Bodyweight',
    instructions: 'Hips on the pad, hinge down with a neutral spine and come up until the body is in a straight line.',
  ),
  Exercise(
    id: 'ex_band_pull_apart',
    name: 'Band pull-apart',
    muscleGroup: 'Shoulders',
    equipment: 'Band',
    instructions:
        'Arms straight at shoulder height, pull the band apart to the chest by squeezing the shoulder blades.',
  ),
  Exercise(
    id: 'ex_wall_angel',
    name: 'Wall angel',
    muscleGroup: 'Posture',
    equipment: 'Bodyweight',
    instructions: 'Back, head and arms against the wall. Slide the arms up and down keeping contact and ribs down.',
  ),
  Exercise(
    id: 'ex_bird_dog',
    name: 'Bird dog',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions: 'On all fours, reach the opposite arm and leg long without rotating the hips. Pause, switch sides.',
  ),
  Exercise(
    id: 'ex_chin_tuck',
    name: 'Chin tuck',
    muscleGroup: 'Posture',
    equipment: 'Bodyweight',
    instructions: 'Glide the head straight back to make a double chin, hold 3 seconds. Keeps the neck stacked over the shoulders.',
  ),
  Exercise(
    id: 'ex_cat_cow',
    name: 'Cat-cow',
    muscleGroup: 'Posture',
    equipment: 'Bodyweight',
    instructions:
        'On all fours, slowly round the spine up then let it sink while lifting the chest. Move with your breath.',
  ),
  Exercise(
    id: 'ex_side_plank',
    name: 'Side plank',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    timed: true,
    instructions: 'Elbow under the shoulder, body in a straight line, hips high. Switch sides halfway.',
  ),
];

final officialRecipes = <Recipe>[
  const Recipe(
    id: 'rec_overnight_oats',
    title: 'High-protein overnight oats',
    author: 'Coach',
    servings: 1,
    official: true,
    visibility: RecipeVisibility.community,
    ingredients: [
      '50 g rolled oats',
      '150 g Greek yogurt 0%',
      '100 ml semi-skimmed milk',
      '80 g blueberries',
      '1 tsp honey',
    ],
    steps: ['Mix oats, yogurt and milk in a jar.', 'Top with blueberries and honey.', 'Refrigerate overnight.'],
    kcal: 386,
    protein: 25,
    fat: 5,
    carbs: 60,
  ),
  const Recipe(
    id: 'rec_chicken_bowl',
    title: 'Chicken quinoa power bowl',
    author: 'Coach',
    servings: 2,
    official: true,
    visibility: RecipeVisibility.community,
    ingredients: [
      '300 g chicken breast',
      '300 g cooked quinoa',
      '1 avocado',
      '200 g cherry tomatoes',
      '100 g spinach',
      'Lemon, salt, pepper',
    ],
    steps: [
      'Season and grill the chicken, then slice.',
      'Divide quinoa and spinach between two bowls.',
      'Top with chicken, tomatoes and avocado. Finish with lemon juice.',
    ],
    kcal: 612,
    protein: 54,
    fat: 21,
    carbs: 48,
  ),
];

RoutineExercise _e(String id, int sets, int reps, {int rest = 90}) =>
    RoutineExercise(exerciseId: id, sets: sets, reps: reps, restSeconds: rest);
RoutineExercise _t(String id, int sets, int seconds, {int rest = 45}) =>
    RoutineExercise(exerciseId: id, sets: sets, reps: null, durationSeconds: seconds, restSeconds: rest);

/// Free programmes from the owner. Not editable in the Library; adding one
/// copies its workouts into the user's routines.
final freeProgrammes = <Programme>[
  Programme(
    id: 'prog_glutes',
    title: 'Glute focus',
    level: 'All levels',
    daysPerWeek: 3,
    summary: 'Build rounder, stronger glutes: one heavy day, one pump day, one unilateral day.',
    tips: [
      'Add weight or a rep every week on hip thrusts and RDLs.',
      'Squeeze for one second at the top of every rep.',
      'Rest at least one day between glute sessions.',
    ],
    workouts: [
      WorkoutRoutine(
        id: 'prog_glutes_a',
        name: 'Glutes A – heavy',
        exercises: [
          _e('ex_hip_thrust', 4, 8, rest: 120),
          _e('ex_rdl', 3, 10, rest: 120),
          _e('ex_goblet_squat', 3, 12),
          _e('ex_abduction', 3, 20, rest: 60),
        ],
      ),
      WorkoutRoutine(
        id: 'prog_glutes_b',
        name: 'Glutes B – pump',
        exercises: [
          _e('ex_glute_bridge', 3, 20, rest: 60),
          _e('ex_cable_kickback', 3, 15, rest: 60),
          _e('ex_step_up', 3, 12),
          _e('ex_abduction', 3, 25, rest: 45),
        ],
      ),
      WorkoutRoutine(
        id: 'prog_glutes_c',
        name: 'Glutes C – unilateral',
        exercises: [
          _e('ex_bulgarian', 3, 10, rest: 120),
          _e('ex_sl_rdl', 3, 10),
          _e('ex_lunge', 3, 12),
          _e('ex_hip_thrust', 2, 15),
        ],
      ),
    ],
  ),
  Programme(
    id: 'prog_back',
    title: 'Back focus',
    level: 'Intermediate',
    daysPerWeek: 2,
    summary: 'Width and thickness for a V-taper and a smaller-looking waist.',
    tips: ['Lead every pull with the elbows.', 'Control the stretch on the way back – 2 seconds.'],
    workouts: [
      WorkoutRoutine(
        id: 'prog_back_a',
        name: 'Back A – width',
        exercises: [
          _e('ex_lat_pulldown', 4, 10, rest: 120),
          _e('ex_straight_arm', 3, 12),
          _e('ex_row', 3, 10),
          _e('ex_face_pull', 3, 15, rest: 60),
        ],
      ),
      WorkoutRoutine(
        id: 'prog_back_b',
        name: 'Back B – thickness',
        exercises: [
          _e('ex_cable_row', 4, 10, rest: 120),
          _e('ex_row', 3, 12),
          _e('ex_back_ext', 3, 15),
          _e('ex_face_pull', 3, 15, rest: 60),
        ],
      ),
    ],
  ),
  Programme(
    id: 'prog_posture',
    title: 'Posture focus',
    level: 'Beginner · home',
    daysPerWeek: 4,
    summary: '20 minutes against desk posture: open the chest, wake up the upper back, stabilise the core.',
    tips: ['Slow and controlled beats heavy here.', 'Set a phone reminder to do chin tucks at your desk.'],
    workouts: [
      WorkoutRoutine(
        id: 'prog_posture_a',
        name: 'Posture routine',
        exercises: [
          _e('ex_cat_cow', 2, 10, rest: 30),
          _e('ex_chin_tuck', 2, 10, rest: 30),
          _e('ex_wall_angel', 3, 10, rest: 45),
          _e('ex_band_pull_apart', 3, 15, rest: 45),
          _e('ex_bird_dog', 3, 10, rest: 45),
          _e('ex_glute_bridge', 3, 15, rest: 45),
          _t('ex_side_plank', 2, 40),
        ],
      ),
    ],
  ),
  Programme(
    id: 'prog_full_body',
    title: 'Full body starter',
    level: 'Beginner',
    daysPerWeek: 3,
    summary: 'Learn the main lifts and build a base. Alternate A and B, three times a week.',
    tips: [
      'Start light and own the technique – watch the video for each exercise.',
      'Add weight when you hit the top of the rep range on every set.',
    ],
    workouts: [
      WorkoutRoutine(
        id: 'prog_full_a',
        name: 'Full body A',
        exercises: [
          _e('ex_goblet_squat', 3, 10),
          _e('ex_pushup', 3, 8),
          _e('ex_lat_pulldown', 3, 10),
          _e('ex_glute_bridge', 3, 15),
          _t('ex_plank', 3, 30),
        ],
      ),
      WorkoutRoutine(
        id: 'prog_full_b',
        name: 'Full body B',
        exercises: [
          _e('ex_rdl', 3, 10),
          _e('ex_ohp', 3, 10),
          _e('ex_row', 3, 10),
          _e('ex_lunge', 2, 10),
          _e('ex_dead_bug', 3, 10, rest: 45),
        ],
      ),
    ],
  ),
];
