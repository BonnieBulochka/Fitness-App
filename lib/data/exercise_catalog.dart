import '../models/workout.dart';

/// How to lower the weight. Shown with every non-timed exercise.
///
/// Sources: NASM recommends a 3–5 s lowering phase for hypertrophy work;
/// Stronger by Science's review finds a 2–8 s rep works and that a fast
/// lift with a controlled lowering is as effective as slower tempos.
const tempoNote =
    'Tempo: lower the weight under control for 2–3 seconds (3–4 s on light or isolation work), '
    'pause for a moment in the stretch without bouncing, then lift with intent in about 1 second. '
    'A controlled lowering keeps the muscle under tension, lets you feel the target muscle working '
    'and protects the joints.';

/// Coaching scenarios for the original library exercises.
const coreVariations = <String, List<String>>{
  'ex_squat': [
    'Feet shoulder-width, toes out 15–30°: balanced quads and glutes.',
    'Wider stance, toes out 30–45°: more glutes and inner thighs (adductors).',
    'Narrow stance, more upright torso: more quads.',
    'Below parallel (if mobility allows): more glute and adductor work than a half squat.',
  ],
  'ex_goblet_squat': [
    'Elbows inside the knees at the bottom keeps the chest up and the knees out.',
    'Heels raised on a plate: more quads.',
    'Wide sumo stance: more glutes and adductors.',
  ],
  'ex_rdl': [
    'Hip-width stance, soft knees, bar close to the legs: hamstrings and glutes.',
    'Slightly more knee bend and pushing the hips far back: more glutes.',
    'Straighter legs, stop when the back wants to round: more hamstring stretch.',
    'Lower only as far as your back stays flat – usually mid-shin.',
  ],
  'ex_hip_thrust': [
    'Shins vertical at the top: most glute work.',
    'Feet further forward: more hamstrings. Feet closer: more quads.',
    'Toes turned out slightly and knees pushed out: more upper glutes (glute medius).',
    'Chin tucked, ribs down – the movement comes from the hips, not the lower back.',
  ],
  'ex_lunge': [
    'Long step, torso leaning slightly forward: more glutes.',
    'Short step, upright torso, knee travels over the toes: more quads.',
    'Reverse lunge is easier on the knees than a forward lunge.',
  ],
  'ex_bulgarian': [
    'Front foot further away and torso leaning forward: more glutes.',
    'Front foot closer and torso upright: more quads.',
    'Back foot on its laces, not the toes, for balance.',
  ],
  'ex_step_up': [
    'Higher box (knee above hip) and lean forward: more glutes.',
    'Lower box, upright torso: more quads.',
    'Drive through the whole front foot; don\'t push off the back leg.',
  ],
  'ex_glute_bridge': [
    'Feet close to the glutes: more quads; further away: more hamstrings.',
    'Band above the knees and push out: more glute medius.',
  ],
  'ex_cable_kickback': [
    'Kick back and slightly out (diagonal): more upper glutes.',
    'Lean the torso forward and keep a slight knee bend: less lower back, more glute.',
  ],
  'ex_abduction': [
    'Lean the torso forward on the machine: more glute maximus (upper part).',
    'Sit upright against the pad: more glute medius.',
  ],
  'ex_back_ext': [
    'Round the upper back and turn the toes out: more glutes.',
    'Neutral spine: more lower back (erectors) and hamstrings.',
  ],
  'ex_bench': [
    'Wider grip: more chest. Narrow grip: more triceps.',
    'Shoulder blades squeezed together and down to protect the shoulders.',
  ],
  'ex_pushup': [
    'Hands wider than shoulders: more chest. Hands under the shoulders, elbows tucked: more triceps.',
    'Hands on a bench to make it easier, feet on a bench to make it harder.',
  ],
  'ex_row': [
    'Pull towards the hip with elbows close: more lats.',
    'Pull towards the lower chest with elbows out: more upper back and rear delts.',
  ],
  'ex_cable_row': [
    'Narrow (V) handle to the belly button: more lats.',
    'Wide bar to the lower chest, elbows out: more upper back and rear delts.',
    'Let the shoulders reach forward at the start for a full stretch, keep the torso still.',
  ],
  'ex_lat_pulldown': [
    'Wide overhand grip: more lats width (the V-taper).',
    'Narrow or underhand grip: more lower lats and biceps.',
    'Lean back only slightly (10–20°); pull the elbows down to the ribs, not behind you.',
  ],
  'ex_straight_arm': [
    'Rope and a slight hip hinge: longer range for the lats.',
    'Keep the elbows soft but fixed – the arms are only levers.',
  ],
  'ex_face_pull': ['Pull to the eyes with thumbs pointing back: rear delts and rotator cuff for posture.'],
  'ex_ohp': [
    'Standing: more core work. Seated with back support: more shoulder isolation.',
    'Ribs down, glutes squeezed – do not lean back.',
  ],
  'ex_lateral_raise': [
    'Lean slightly forward and lead with the elbows: more side delts, less traps.',
    'Raise only to shoulder height; going higher shifts work to the traps.',
    'Cable version keeps tension at the bottom, where dumbbells are easiest.',
  ],
  'ex_curl': [
    'Palms up (supinated): biceps. Neutral (hammer): more brachialis and forearm.',
    'Elbows slightly behind the body (incline curl): more long head stretch.',
  ],
  'ex_triceps': [
    'Rope and spread at the bottom: more lateral head.',
    'Overhead extension: more long head (the back of the arm).',
  ],
};

/// Coaching scenarios for any exercise.
List<String> variationsOf(Exercise e) => e.variations.isNotEmpty ? e.variations : coreVariations[e.id] ?? const [];

/// The extended library. Each reuses the 3D demonstration of the closest
/// movement pattern ([Exercise.demoAs]).
const extraExercises = <Exercise>[
  // ---------------------------------------------------------------- legs
  Exercise(
    id: 'ex_hack_squat',
    name: 'Hack squat (machine)',
    muscleGroup: 'Legs',
    equipment: 'Machine',
    instructions:
        'Back and hips flat on the pad, shoulders under the pads. Unlock, lower until the thighs are at least '
        'parallel to the platform, then press through the whole foot without locking the knees.',
    variations: [
      'Feet turned out about 45°, wider stance: more glutes and adductors.',
      'Feet parallel, hip-width: more quads.',
      'Feet high on the platform: more glutes and hamstrings. Feet low: more quads (knees travel forward).',
      'Narrow stance, feet low: maximum quad (outer thigh "sweep").',
    ],
  ),
  Exercise(
    id: 'ex_leg_press',
    name: 'Leg press (45°)',
    muscleGroup: 'Legs',
    equipment: 'Machine',
    instructions:
        'Lower back pressed into the seat the whole time. Lower the sled until the knees are about 90° or as deep '
        'as you can without the hips lifting, then press up without locking out.',
    variations: [
      'Feet high and wide, toes out: more glutes and hamstrings.',
      'Feet low and hip-width: more quads.',
      'Feet very wide, toes out 45°: more adductors (inner thighs).',
      'Single leg: fixes left/right differences.',
    ],
  ),
  Exercise(
    id: 'ex_smith_squat',
    name: 'Smith machine squat',
    muscleGroup: 'Legs',
    equipment: 'Smith machine',
    demoAs: 'ex_squat',
    instructions: 'Bar on the upper back, feet slightly in front of the bar. Sit down between the heels, drive up.',
    variations: ['Feet further forward: more glutes and hamstrings.', 'Feet under the bar: more quads.'],
  ),
  Exercise(
    id: 'ex_front_squat',
    name: 'Barbell front squat',
    muscleGroup: 'Legs',
    equipment: 'Barbell',
    demoAs: 'ex_goblet_squat',
    instructions: 'Bar on the front of the shoulders, elbows high. Sit straight down keeping the torso upright.',
    variations: ['Upright torso puts more work on the quads and upper back than a back squat.'],
  ),
  Exercise(
    id: 'ex_sumo_squat',
    name: 'Sumo squat (dumbbell)',
    muscleGroup: 'Glutes',
    equipment: 'Dumbbell',
    instructions: 'Wide stance, toes out 30–45°, hold one dumbbell between the legs. Sit down, knees follow the toes.',
    variations: ['Standing on two plates lets the weight go lower: more stretch for glutes and adductors.'],
  ),
  Exercise(
    id: 'ex_leg_extension',
    name: 'Leg extension',
    muscleGroup: 'Legs',
    equipment: 'Machine',
    instructions: 'Knees in line with the machine\'s pivot. Straighten the legs, squeeze 1 s, lower slowly.',
    variations: [
      'Lean the seat back / recline: more rectus femoris (front of the thigh).',
      'Toes pointed slightly out: more inner quad (teardrop); slightly in: more outer quad.',
    ],
  ),
  Exercise(
    id: 'ex_walking_lunge',
    name: 'Walking lunge (dumbbells)',
    muscleGroup: 'Glutes',
    equipment: 'Dumbbell',
    demoAs: 'ex_lunge',
    instructions: 'Long steps, back knee almost touches the floor, push through the front heel into the next step.',
    variations: ['Longer steps and slight forward lean: more glutes. Shorter steps: more quads.'],
  ),
  Exercise(
    id: 'ex_reverse_lunge',
    name: 'Reverse lunge',
    muscleGroup: 'Glutes',
    equipment: 'Dumbbell',
    demoAs: 'ex_lunge',
    instructions: 'Step back, lower the back knee towards the floor, drive up through the front foot.',
  ),
  Exercise(
    id: 'ex_curtsy_lunge',
    name: 'Curtsy lunge',
    muscleGroup: 'Glutes',
    equipment: 'Dumbbell',
    demoAs: 'ex_lunge',
    instructions: 'Step back and across behind the front leg, lower, return. Hips stay square.',
    variations: ['Targets the glute medius (side of the hip) more than a straight lunge.'],
  ),
  Exercise(
    id: 'ex_split_squat_smith',
    name: 'Split squat (Smith machine)',
    muscleGroup: 'Glutes',
    equipment: 'Smith machine',
    demoAs: 'ex_lunge',
    instructions: 'Staggered stance under the bar, lower straight down, front heel stays planted.',
  ),
  Exercise(
    id: 'ex_calf_raise',
    name: 'Standing calf raise',
    muscleGroup: 'Legs',
    equipment: 'Machine',
    instructions: 'Balls of the feet on the edge. Lower the heels fully (2 s stretch), rise as high as possible.',
    variations: [
      'Straight knees: gastrocnemius. Seated (bent knees): soleus.',
      'Pause 1–2 s at the bottom stretch – calves respond well to it.',
    ],
  ),
  Exercise(
    id: 'ex_adduction',
    name: 'Hip adduction machine',
    muscleGroup: 'Legs',
    equipment: 'Machine',
    instructions: 'Start with the legs wide, squeeze them together, return slowly.',
  ),
  // ---------------------------------------------------------- hamstrings
  Exercise(
    id: 'ex_rdl_db',
    name: 'Romanian deadlift (dumbbells)',
    muscleGroup: 'Hamstrings',
    equipment: 'Dumbbell',
    demoAs: 'ex_rdl',
    instructions:
        'Dumbbells in front of the thighs, soft knees. Push the hips back, slide the dumbbells down the legs with a '
        'flat back until you feel the hamstrings stretch, then squeeze the glutes to stand.',
    variations: [
      'Dumbbells beside the legs (neutral grip): easier to keep the back flat.',
      'More knee bend and hips far back: more glutes. Straighter legs: more hamstrings.',
      'Lower only as far as the back stays flat.',
    ],
  ),
  Exercise(
    id: 'ex_rdl_smith',
    name: 'Romanian deadlift (Smith machine)',
    muscleGroup: 'Hamstrings',
    equipment: 'Smith machine',
    demoAs: 'ex_rdl',
    instructions: 'Stand slightly behind the bar so it travels close to the legs. Hinge back, flat back, stand up.',
  ),
  Exercise(
    id: 'ex_deadlift',
    name: 'Conventional deadlift',
    muscleGroup: 'Hamstrings',
    equipment: 'Barbell',
    instructions:
        'Bar over mid-foot, hips higher than knees, chest up, lats tight. Push the floor away and stand tall; '
        'lower the bar along the legs.',
    variations: ['Sumo stance (wide, toes out): more glutes and adductors, shorter range for the back.'],
  ),
  Exercise(
    id: 'ex_sumo_deadlift',
    name: 'Sumo deadlift',
    muscleGroup: 'Glutes',
    equipment: 'Barbell',
    instructions: 'Wide stance, toes out, hands inside the knees. Push the knees out and stand up.',
  ),
  Exercise(
    id: 'ex_good_morning',
    name: 'Good morning',
    muscleGroup: 'Hamstrings',
    equipment: 'Barbell',
    instructions: 'Bar on the upper back, soft knees, hinge forward with a flat back until the hamstrings stretch.',
  ),
  Exercise(
    id: 'ex_lying_leg_curl',
    name: 'Lying leg curl',
    muscleGroup: 'Hamstrings',
    equipment: 'Machine',
    instructions: 'Hips pressed into the pad. Curl the heels to the glutes, lower slowly for 3 s.',
    variations: [
      'Toes pointed (plantar flexed): more hamstrings, less calves.',
      'Toes turned out: more outer hamstring (biceps femoris); in: more inner hamstrings.',
    ],
  ),
  Exercise(
    id: 'ex_seated_leg_curl',
    name: 'Seated leg curl',
    muscleGroup: 'Hamstrings',
    equipment: 'Machine',
    instructions: 'Lean the torso forward slightly for a bigger stretch. Curl, squeeze, lower slowly.',
    variations: ['Seated curls train the hamstrings in a longer position than lying curls – great for growth.'],
  ),
  Exercise(
    id: 'ex_nordic',
    name: 'Nordic hamstring curl',
    muscleGroup: 'Hamstrings',
    equipment: 'Bodyweight',
    instructions: 'Kneel with the ankles anchored. Lower the body forward as slowly as possible, catch with the hands.',
  ),
  // -------------------------------------------------------------- glutes
  Exercise(
    id: 'ex_hip_thrust_machine',
    name: 'Hip thrust (machine)',
    muscleGroup: 'Glutes',
    equipment: 'Machine',
    demoAs: 'ex_hip_thrust',
    instructions: 'Upper back on the pad, belt over the hips. Drive the hips up, hold 1 s, lower slowly.',
    variations: coreHipThrust,
  ),
  Exercise(
    id: 'ex_hip_thrust_smith',
    name: 'Hip thrust (Smith machine)',
    muscleGroup: 'Glutes',
    equipment: 'Smith machine',
    demoAs: 'ex_hip_thrust',
    instructions: 'Bench behind you, bar over the hip crease with a pad. Drive up until the hips are level.',
    variations: coreHipThrust,
  ),
  Exercise(
    id: 'ex_single_leg_hip_thrust',
    name: 'Single-leg hip thrust',
    muscleGroup: 'Glutes',
    equipment: 'Bodyweight',
    demoAs: 'ex_hip_thrust',
    instructions: 'One foot planted, other knee pulled in. Push through the heel, keep the hips level.',
  ),
  Exercise(
    id: 'ex_frog_pump',
    name: 'Frog pump',
    muscleGroup: 'Glutes',
    equipment: 'Bodyweight',
    instructions: 'Soles of the feet together, knees out. Bridge up squeezing the glutes hard, high reps.',
  ),
  Exercise(
    id: 'ex_kas_glute_bridge',
    name: 'B-stance hip thrust',
    muscleGroup: 'Glutes',
    equipment: 'Dumbbell',
    demoAs: 'ex_hip_thrust',
    instructions: 'One foot slightly forward on the heel as a kickstand; the other leg does most of the work.',
  ),
  Exercise(
    id: 'ex_glute_kickback_machine',
    name: 'Glute kickback (machine)',
    muscleGroup: 'Glutes',
    equipment: 'Machine',
    demoAs: 'ex_cable_kickback',
    instructions: 'Chest on the pad, push the platform back with the heel, squeeze, return slowly.',
  ),
  Exercise(
    id: 'ex_donkey_kick',
    name: 'Donkey kick',
    muscleGroup: 'Glutes',
    equipment: 'Bodyweight',
    instructions: 'On all fours, knee bent 90°, press the heel up to the ceiling without arching the back.',
  ),
  Exercise(
    id: 'ex_fire_hydrant',
    name: 'Fire hydrant',
    muscleGroup: 'Glutes',
    equipment: 'Band',
    instructions: 'On all fours, lift the bent knee out to the side, keeping the hips level.',
  ),
  Exercise(
    id: 'ex_banded_walk',
    name: 'Banded lateral walk',
    muscleGroup: 'Glutes',
    equipment: 'Band',
    instructions: 'Band above the knees or at the ankles, half squat, step sideways keeping tension.',
  ),
  Exercise(
    id: 'ex_cable_abduction',
    name: 'Standing cable hip abduction',
    muscleGroup: 'Glutes',
    equipment: 'Cable',
    instructions: 'Ankle cuff on the outer leg, lift the leg out to the side without leaning.',
  ),
  Exercise(
    id: 'ex_cable_pull_through',
    name: 'Cable pull-through',
    muscleGroup: 'Glutes',
    equipment: 'Cable',
    instructions: 'Facing away from a low cable with a rope between the legs, hinge back, then drive the hips forward.',
  ),
  Exercise(
    id: 'ex_reverse_hyper',
    name: 'Reverse hyperextension',
    muscleGroup: 'Glutes',
    equipment: 'Machine',
    instructions: 'Torso on the bench, legs hanging. Lift the legs to hip height by squeezing the glutes.',
  ),
  // ---------------------------------------------------------------- back
  Exercise(
    id: 'ex_pullup',
    name: 'Pull-up',
    muscleGroup: 'Back',
    equipment: 'Bodyweight',
    instructions: 'Hang with straight arms, pull the chest towards the bar by driving the elbows down.',
    variations: ['Use a band or the assisted machine until you can do 5 clean reps.'],
  ),
  Exercise(
    id: 'ex_assisted_pullup',
    name: 'Assisted pull-up (machine)',
    muscleGroup: 'Back',
    equipment: 'Machine',
    demoAs: 'ex_pullup',
    instructions: 'Knees on the pad. More counterweight = easier. Full hang at the bottom.',
  ),
  Exercise(
    id: 'ex_close_pulldown',
    name: 'Close-grip lat pulldown',
    muscleGroup: 'Back',
    equipment: 'Cable',
    demoAs: 'ex_lat_pulldown',
    instructions: 'V-handle, pull to the upper chest keeping the elbows close to the body.',
  ),
  Exercise(
    id: 'ex_single_arm_pulldown',
    name: 'Single-arm cable pulldown',
    muscleGroup: 'Back',
    equipment: 'Cable',
    demoAs: 'ex_lat_pulldown',
    instructions: 'Kneel or sit, pull the handle down to the side of the ribs, reach up fully on each rep.',
  ),
  Exercise(
    id: 'ex_db_row',
    name: 'One-arm dumbbell row',
    muscleGroup: 'Back',
    equipment: 'Dumbbell',
    demoAs: 'ex_row',
    instructions: 'Hand and knee on a bench, flat back. Row the dumbbell to the hip, lower to a full stretch.',
    variations: ['Row to the hip in an arc: more lats. Row straight up with the elbow out: more upper back.'],
  ),
  Exercise(
    id: 'ex_barbell_row',
    name: 'Barbell bent-over row',
    muscleGroup: 'Back',
    equipment: 'Barbell',
    instructions: 'Hinge to about 45°, flat back, pull the bar to the belly button.',
  ),
  Exercise(
    id: 'ex_chest_supported_row',
    name: 'Chest-supported row',
    muscleGroup: 'Back',
    equipment: 'Machine',
    demoAs: 'ex_seated_row_machine',
    instructions: 'Chest on the pad, pull the handles back squeezing the shoulder blades together.',
  ),
  Exercise(
    id: 'ex_tbar_row',
    name: 'T-bar row',
    muscleGroup: 'Back',
    equipment: 'Machine',
    demoAs: 'ex_barbell_row',
    instructions: 'Hinge, flat back, pull the handle to the lower chest.',
  ),
  Exercise(
    id: 'ex_pullover',
    name: 'Dumbbell pullover',
    muscleGroup: 'Back',
    equipment: 'Dumbbell',
    instructions:
        'Lying across a bench, lower the dumbbell behind the head with soft elbows, pull back over the chest.',
  ),
  Exercise(
    id: 'ex_shrug',
    name: 'Dumbbell shrug',
    muscleGroup: 'Back',
    equipment: 'Dumbbell',
    instructions: 'Lift the shoulders straight up towards the ears, hold 1 s, lower slowly.',
  ),
  // ------------------------------------------------------------ shoulders
  Exercise(
    id: 'ex_db_shoulder_press',
    name: 'Seated dumbbell shoulder press',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbell',
    demoAs: 'ex_ohp',
    instructions: 'Back against the bench, dumbbells at ear height. Press up, lower to ear level.',
  ),
  Exercise(
    id: 'ex_machine_shoulder_press',
    name: 'Machine shoulder press',
    muscleGroup: 'Shoulders',
    equipment: 'Machine',
    instructions: 'Handles at shoulder height, press up without locking out, lower under control.',
  ),
  Exercise(
    id: 'ex_arnold_press',
    name: 'Arnold press',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbell',
    demoAs: 'ex_ohp',
    instructions: 'Start palms facing you, rotate the palms forward while pressing up.',
  ),
  Exercise(
    id: 'ex_cable_lateral',
    name: 'Cable lateral raise',
    muscleGroup: 'Shoulders',
    equipment: 'Cable',
    demoAs: 'ex_lateral_raise',
    instructions: 'Cable at the lowest point, handle in the far hand. Raise out to shoulder height.',
  ),
  Exercise(
    id: 'ex_machine_lateral',
    name: 'Machine lateral raise',
    muscleGroup: 'Shoulders',
    equipment: 'Machine',
    demoAs: 'ex_lateral_raise',
    instructions: 'Pads on the outside of the arms, raise the elbows to shoulder height.',
  ),
  Exercise(
    id: 'ex_front_raise',
    name: 'Front raise',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbell',
    instructions: 'Raise the dumbbells in front to shoulder height, thumbs slightly up.',
  ),
  Exercise(
    id: 'ex_rear_delt_fly',
    name: 'Reverse fly machine (rear delts)',
    muscleGroup: 'Shoulders',
    equipment: 'Machine',
    instructions: 'Chest on the pad, arms slightly bent, open the arms wide leading with the elbows.',
  ),
  Exercise(
    id: 'ex_bent_rear_delt',
    name: 'Bent-over rear delt raise',
    muscleGroup: 'Shoulders',
    equipment: 'Dumbbell',
    instructions: 'Hinge forward, raise the dumbbells out to the sides with soft elbows.',
  ),
  Exercise(
    id: 'ex_upright_row',
    name: 'Cable upright row',
    muscleGroup: 'Shoulders',
    equipment: 'Cable',
    instructions: 'Wide grip, lead with the elbows up to chest height. Stop if the shoulders pinch.',
  ),
  // ---------------------------------------------------------------- chest
  Exercise(
    id: 'ex_db_bench',
    name: 'Dumbbell bench press',
    muscleGroup: 'Chest',
    equipment: 'Dumbbell',
    demoAs: 'ex_bench',
    instructions: 'Shoulder blades back and down, lower the dumbbells to chest level, press up and slightly in.',
  ),
  Exercise(
    id: 'ex_incline_db_press',
    name: 'Incline dumbbell press',
    muscleGroup: 'Chest',
    equipment: 'Dumbbell',
    instructions: 'Bench at 30°. Lower to the upper chest, press up.',
    variations: ['30° incline: more upper chest. Higher than 45° turns it into a shoulder press.'],
  ),
  Exercise(
    id: 'ex_chest_press_machine',
    name: 'Chest press (machine)',
    muscleGroup: 'Chest',
    equipment: 'Machine',
    instructions: 'Handles at mid-chest height, press forward, return slowly to a stretch.',
  ),
  Exercise(
    id: 'ex_pec_deck',
    name: 'Pec deck / machine fly',
    muscleGroup: 'Chest',
    equipment: 'Machine',
    instructions: 'Slight bend in the elbows, bring the handles together in front of the chest, open slowly.',
  ),
  Exercise(
    id: 'ex_cable_fly',
    name: 'Cable fly',
    muscleGroup: 'Chest',
    equipment: 'Cable',
    instructions: 'Step forward, arms wide, hug the handles together in front of the chest.',
    variations: ['High to low: lower chest. Low to high: upper chest.'],
  ),
  Exercise(
    id: 'ex_knee_pushup',
    name: 'Knee push-up',
    muscleGroup: 'Chest',
    equipment: 'Bodyweight',
    instructions: 'Knees on the floor, straight line from knees to head, lower the chest to the floor.',
  ),
  Exercise(
    id: 'ex_dips',
    name: 'Bench dip',
    muscleGroup: 'Arms',
    equipment: 'Bodyweight',
    instructions: 'Hands on a bench behind you, lower until the elbows are 90°, press up.',
  ),
  // ----------------------------------------------------------------- arms
  Exercise(
    id: 'ex_hammer_curl',
    name: 'Hammer curl',
    muscleGroup: 'Arms',
    equipment: 'Dumbbell',
    demoAs: 'ex_curl',
    instructions: 'Palms facing each other, curl without swinging, lower slowly.',
  ),
  Exercise(
    id: 'ex_cable_curl',
    name: 'Cable biceps curl',
    muscleGroup: 'Arms',
    equipment: 'Cable',
    demoAs: 'ex_curl',
    instructions: 'Elbows at the sides, curl the bar up, lower for 3 s.',
  ),
  Exercise(
    id: 'ex_ez_curl',
    name: 'EZ-bar curl',
    muscleGroup: 'Arms',
    equipment: 'Barbell',
    demoAs: 'ex_barbell_curl',
    instructions: 'Grip the angled part of the bar, elbows still, curl to the shoulders.',
  ),
  Exercise(
    id: 'ex_overhead_triceps',
    name: 'Overhead triceps extension',
    muscleGroup: 'Arms',
    equipment: 'Cable',
    instructions: 'Facing away from the cable, elbows by the head, straighten the arms overhead.',
  ),
  Exercise(
    id: 'ex_skull_crusher',
    name: 'Skull crusher',
    muscleGroup: 'Arms',
    equipment: 'Barbell',
    instructions: 'Lying on a bench, lower the bar towards the forehead by bending the elbows only.',
  ),
  Exercise(
    id: 'ex_kickback_triceps',
    name: 'Triceps kickback',
    muscleGroup: 'Arms',
    equipment: 'Dumbbell',
    instructions: 'Hinge forward, upper arm by the side, straighten the elbow, squeeze.',
  ),
  Exercise(
    id: 'ex_lateral_lunge',
    name: 'Lateral lunge',
    muscleGroup: 'Legs',
    equipment: 'Bodyweight',
    instructions:
        'Wide stance, toes forward. Shift the hips back and to one side, bending that knee while the other leg '
        'stays straight. Push back to the middle through the bent leg\'s heel.',
    variations: [
      'Sit the hips further back: more glutes. Torso upright: more quads and adductors.',
      'Holding a dumbbell at the chest makes it harder.',
    ],
  ),
  Exercise(
    id: 'ex_standing_abduction',
    name: 'Standing hip abduction machine (booty builder)',
    muscleGroup: 'Glutes',
    equipment: 'Machine',
    demoAs: 'ex_cable_abduction',
    instructions:
        'Stand side-on in the machine, pad on the outside of the working leg. Hold the handles, keep the torso '
        'still and push the leg out to the side, pause, return slowly.',
    variations: ['Lean the torso slightly towards the machine and point the toes forward: more glute medius.'],
  ),
  Exercise(
    id: 'ex_high_row',
    name: 'High row machine',
    muscleGroup: 'Back',
    equipment: 'Machine',
    instructions:
        'Sit with the thighs under the pad. Pull the handles down and back towards the shoulders, elbows down '
        'and back, squeeze the shoulder blades, return slowly.',
    variations: ['Neutral handles: more lats. Wide overhand: more upper back.'],
  ),
  Exercise(
    id: 'ex_seated_row_machine',
    name: 'Seated row machine',
    muscleGroup: 'Back',
    equipment: 'Machine',
    instructions:
        'Chest against the pad, reach forward. Pull the handles to the lower ribs, elbows back, squeeze the '
        'shoulder blades together, return slowly without leaving the pad.',
    variations: ['Elbows close: more lats. Elbows out: more upper back and rear delts.'],
  ),
  Exercise(
    id: 'ex_barbell_curl',
    name: 'Biceps bar curl (barbell)',
    muscleGroup: 'Arms',
    equipment: 'Barbell',
    instructions: 'Shoulder-width underhand grip, elbows by the sides. Curl without swinging, lower slowly.',
    variations: ['Narrow grip: more long head. Wide grip: more short head.', 'EZ bar is easier on the wrists.'],
  ),
  // ----------------------------------------------------------------- core
  Exercise(
    id: 'ex_crunch',
    name: 'Crunch',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions: 'Lower back on the floor, curl the ribs towards the hips, lower slowly.',
  ),
  Exercise(
    id: 'ex_cable_crunch',
    name: 'Cable crunch',
    muscleGroup: 'Core',
    equipment: 'Cable',
    instructions: 'Kneel, rope by the head, crunch the ribs down towards the hips – the hips stay still.',
  ),
  Exercise(
    id: 'ex_hanging_leg_raise',
    name: 'Hanging leg raise',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions:
        'Hang from a bar, shoulders active. Keep the legs straight and raise them to hip height (or higher) by '
        'tilting the pelvis, then lower slowly without swinging.',
    variations: [
      'Bent knees (knee raise): easier, start here.',
      'Straight legs to 90°: harder, more lower abs and hip flexors.',
      'Toes to the bar: hardest, needs a strong grip and lats.',
    ],
  ),
  Exercise(
    id: 'ex_hanging_knee_raise',
    name: 'Hanging knee raise',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions: 'Hang from a bar, curl the knees up to the chest by tilting the pelvis, lower without swinging.',
  ),
  Exercise(
    id: 'ex_toes_to_bar',
    name: 'Toes to bar',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions:
        'Hang from a bar, press the bar down with straight arms (lats on), curl the pelvis and lift straight '
        'legs until the toes touch the bar. Lower under control and stop the swing before the next rep.',
    variations: [
      'Bend the knees on the way up if you cannot reach yet.',
      'Strict (no swing): more abs. Kipping: more reps, more shoulder load.',
    ],
  ),
  Exercise(
    id: 'ex_bench_leg_raise',
    name: 'Leg raise on bench',
    muscleGroup: 'Core',
    equipment: 'Bench',
    instructions:
        'Lie on a flat bench and hold its edge behind your head. Lower back pressed into the bench, raise straight '
        'legs to vertical, then lower slowly until just above bench height.',
    variations: ['Lift the hips off the bench at the top: more lower abs.', 'Bent knees: easier on the lower back.'],
  ),
  Exercise(
    id: 'ex_ball_crunch',
    name: 'Crunch on ball (stability ball)',
    muscleGroup: 'Core',
    equipment: 'Stability ball',
    instructions:
        'Sit on the ball and walk the feet forward until the lower back rests on it. Let the back extend over '
        'the ball, then curl the ribs towards the hips. The ball allows a longer range than a floor crunch.',
    variations: ['Feet wider: more stable. Feet together: harder balance, more obliques.'],
  ),
  Exercise(
    id: 'ex_copenhagen',
    name: 'Copenhagen plank',
    muscleGroup: 'Core',
    equipment: 'Bench',
    timed: true,
    instructions:
        'Side plank on the forearm with the top leg on a bench (inner ankle or knee on it). Lift the hips into a '
        'straight line and raise the bottom leg to meet the bench once, then hold that position for the whole set. '
        'Lower only at the end. Trains the adductors and obliques.',
    variations: ['Knee on the bench: easier. Ankle on the bench: harder.', 'Bottom leg resting: easier.'],
  ),
  Exercise(
    id: 'ex_reverse_crunch',
    name: 'Reverse crunch',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions: 'Lying on your back, knees bent, roll the hips off the floor towards the chest.',
  ),
  Exercise(
    id: 'ex_russian_twist',
    name: 'Russian twist',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    instructions: 'Seated, lean back slightly, rotate the ribs side to side.',
  ),
  Exercise(
    id: 'ex_pallof',
    name: 'Pallof press',
    muscleGroup: 'Core',
    equipment: 'Cable',
    instructions: 'Side-on to the cable, press the handle straight out and resist the twist.',
  ),
  Exercise(
    id: 'ex_vacuum',
    name: 'Stomach vacuum',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    timed: true,
    instructions:
        'Exhale fully, draw the belly button in towards the spine and hold. Trains the deep core for a smaller waist.',
  ),
  Exercise(
    id: 'ex_hollow_hold',
    name: 'Hollow body hold',
    muscleGroup: 'Core',
    equipment: 'Bodyweight',
    timed: true,
    instructions: 'Lower back pressed into the floor, arms and legs extended just off the floor. Hold.',
  ),
  Exercise(
    id: 'ex_mountain_climber',
    name: 'Mountain climbers',
    muscleGroup: 'Cardio',
    equipment: 'Bodyweight',
    timed: true,
    instructions: 'Plank position, drive the knees to the chest one after the other.',
  ),
  // --------------------------------------------------------------- cardio
  Exercise(
    id: 'ex_burpee',
    name: 'Burpee',
    muscleGroup: 'Cardio',
    equipment: 'Bodyweight',
    instructions: 'Squat, hands down, jump the feet back, jump them in and jump up.',
  ),
  Exercise(
    id: 'ex_kb_swing',
    name: 'Kettlebell swing',
    muscleGroup: 'Glutes',
    equipment: 'Kettlebell',
    instructions: 'Hinge, hike the bell back, snap the hips forward so it floats to chest height. Glutes do the work.',
  ),
  Exercise(
    id: 'ex_jumping_jack',
    name: 'Jumping jacks',
    muscleGroup: 'Cardio',
    equipment: 'Bodyweight',
    timed: true,
    instructions: 'Jump the feet wide while raising the arms overhead, jump back.',
  ),
];

const coreHipThrust = [
  'Shins vertical at the top: most glute work.',
  'Feet further forward: more hamstrings. Feet closer: more quads.',
  'Toes turned out slightly and knees pushed out: more upper glutes (glute medius).',
];
