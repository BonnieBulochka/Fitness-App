import '../models/workout.dart';

/// The user's own 4-day upper/lower split (added to the test account).
/// Weights are left empty for the user to fill in on the first session.
const strengthSplit = <WorkoutRoutine>[
  WorkoutRoutine(
    id: 'split_upper_1',
    name: 'Upper Day 1',
    exercises: [
      RoutineExercise(exerciseId: 'ex_close_pulldown', sets: 4, reps: 10),
      RoutineExercise(exerciseId: 'ex_cable_row', sets: 3, reps: 10),
      RoutineExercise(exerciseId: 'ex_face_pull', sets: 3, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_incline_db_press', sets: 3, reps: 10),
      RoutineExercise(exerciseId: 'ex_lateral_raise', sets: 4, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_hammer_curl', sets: 3, reps: 12, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_triceps', sets: 3, reps: 12, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_vacuum', sets: 3, reps: null, durationSeconds: 20, restSeconds: 30),
      RoutineExercise(exerciseId: 'ex_toes_to_bar', sets: 3, reps: 10, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_bench_leg_raise', sets: 3, reps: 12, restSeconds: 60),
    ],
  ),
  WorkoutRoutine(
    id: 'split_leg_1',
    name: 'Leg Day 1',
    exercises: [
      RoutineExercise(exerciseId: 'ex_hip_thrust_machine', sets: 4, reps: 8, restSeconds: 150),
      RoutineExercise(exerciseId: 'ex_rdl_db', sets: 3, reps: 10),
      RoutineExercise(exerciseId: 'ex_hack_squat', sets: 3, reps: 10),
      RoutineExercise(exerciseId: 'ex_seated_leg_curl', sets: 3, reps: 12, restSeconds: 90),
      RoutineExercise(exerciseId: 'ex_adduction', sets: 3, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_cable_kickback', sets: 3, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_standing_abduction', sets: 3, reps: 15, restSeconds: 60),
    ],
  ),
  WorkoutRoutine(
    id: 'split_upper_2',
    name: 'Upper Day 2',
    exercises: [
      RoutineExercise(exerciseId: 'ex_lat_pulldown', sets: 3, reps: 10),
      RoutineExercise(exerciseId: 'ex_high_row', sets: 3, reps: 12),
      RoutineExercise(exerciseId: 'ex_seated_row_machine', sets: 3, reps: 12),
      RoutineExercise(exerciseId: 'ex_machine_shoulder_press', sets: 3, reps: 10),
      RoutineExercise(exerciseId: 'ex_rear_delt_fly', sets: 3, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_lateral_raise', sets: 3, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_barbell_curl', sets: 3, reps: 10, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_overhead_triceps', sets: 3, reps: 12, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_vacuum', sets: 3, reps: null, durationSeconds: 20, restSeconds: 30),
      RoutineExercise(exerciseId: 'ex_hanging_leg_raise', sets: 3, reps: 10, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_ball_crunch', sets: 3, reps: 15, restSeconds: 60),
    ],
  ),
  WorkoutRoutine(
    id: 'split_leg_2',
    name: 'Leg Day 2',
    exercises: [
      RoutineExercise(exerciseId: 'ex_sumo_deadlift', sets: 4, reps: 6, restSeconds: 180),
      RoutineExercise(exerciseId: 'ex_hip_thrust_machine', sets: 3, reps: 15, restSeconds: 90),
      RoutineExercise(exerciseId: 'ex_bulgarian', sets: 3, reps: 10),
      RoutineExercise(exerciseId: 'ex_lateral_lunge', sets: 3, reps: 10, restSeconds: 90),
      RoutineExercise(exerciseId: 'ex_adduction', sets: 3, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_back_ext', sets: 3, reps: 15, restSeconds: 60),
      RoutineExercise(exerciseId: 'ex_copenhagen', sets: 3, reps: null, durationSeconds: 20, restSeconds: 45),
    ],
  ),
];
