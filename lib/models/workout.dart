class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final String equipment;
  final String instructions;

  /// Hosted video (e.g. Mux / Cloudflare Stream). Null until content is produced.
  final String? videoUrl;

  /// True for time-based exercises such as planks.
  final bool timed;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.instructions,
    this.videoUrl,
    this.timed = false,
  });
}

/// An exercise inside a routine with its prescription.
class RoutineExercise {
  final String exerciseId;
  final int sets;
  final int? reps;
  final int? durationSeconds;
  final double? weightKg;
  final int restSeconds;

  const RoutineExercise({
    required this.exerciseId,
    this.sets = 3,
    this.reps = 10,
    this.durationSeconds,
    this.weightKg,
    this.restSeconds = 120,
  });

  RoutineExercise copyWith({
    int? sets,
    int? reps,
    int? durationSeconds,
    double? weightKg,
    int? restSeconds,
  }) => RoutineExercise(
    exerciseId: exerciseId,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    weightKg: weightKg ?? this.weightKg,
    restSeconds: restSeconds ?? this.restSeconds,
  );

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'sets': sets,
    'reps': reps,
    'durationSeconds': durationSeconds,
    'weightKg': weightKg,
    'restSeconds': restSeconds,
  };

  factory RoutineExercise.fromJson(Map<String, dynamic> j) => RoutineExercise(
    exerciseId: j['exerciseId'] as String,
    sets: j['sets'] as int,
    reps: j['reps'] as int?,
    durationSeconds: j['durationSeconds'] as int?,
    weightKg: (j['weightKg'] as num?)?.toDouble(),
    restSeconds: j['restSeconds'] as int? ?? 120,
  );
}

class WorkoutRoutine {
  final String id;
  final String name;
  final List<RoutineExercise> exercises;

  const WorkoutRoutine({required this.id, required this.name, required this.exercises});

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };

  factory WorkoutRoutine.fromJson(Map<String, dynamic> j) => WorkoutRoutine(
    id: j['id'] as String,
    name: j['name'] as String,
    exercises: (j['exercises'] as List)
        .map((e) => RoutineExercise.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}
