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

  /// Id of the exercise whose 3D demonstration this one reuses (same
  /// movement pattern, e.g. dumbbell RDL → barbell RDL). Null = its own.
  final String? demoAs;

  /// Coaching scenarios: how stance, grip or set-up shifts the work between
  /// muscles ("feet turned out 45° → more glutes").
  final List<String> variations;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.instructions,
    this.videoUrl,
    this.timed = false,
    this.demoAs,
    this.variations = const [],
  });

  String get demoId => demoAs ?? id;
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

  RoutineExercise copyWith({int? sets, int? reps, int? durationSeconds, double? weightKg, int? restSeconds}) =>
      RoutineExercise(
        exerciseId: exerciseId,
        sets: sets ?? this.sets,
        reps: reps ?? this.reps,
        durationSeconds: durationSeconds ?? this.durationSeconds,
        weightKg: weightKg ?? this.weightKg,
        restSeconds: restSeconds ?? this.restSeconds,
      );

  /// Held for time instead of counted in reps: always for holds such as
  /// planks, and for any other exercise the user switched to time.
  bool isTimed(Exercise e) => e.timed || durationSeconds != null;

  /// The same exercise counted in reps again.
  RoutineExercise asReps() => RoutineExercise(
    exerciseId: exerciseId,
    sets: sets,
    reps: reps ?? 10,
    weightKg: weightKg,
    restSeconds: restSeconds,
  );

  /// The same exercise with [kg] as the working weight (null: none).
  RoutineExercise withWeight(double? kg) => RoutineExercise(
    exerciseId: exerciseId,
    sets: sets,
    reps: reps,
    durationSeconds: durationSeconds,
    weightKg: kg,
    restSeconds: restSeconds,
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

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'exercises': exercises.map((e) => e.toJson()).toList()};

  factory WorkoutRoutine.fromJson(Map<String, dynamic> j) => WorkoutRoutine(
    id: j['id'] as String,
    name: j['name'] as String,
    exercises: (j['exercises'] as List)
        .map((e) => RoutineExercise.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}

/// One performed set.
class SetLog {
  final String exerciseId;
  final int reps;
  final double? weightKg;
  final int? durationSeconds;

  const SetLog({required this.exerciseId, required this.reps, this.weightKg, this.durationSeconds});

  /// Epley estimate, used to compare sets with different weight/reps.
  double get estimated1Rm => (weightKg ?? 0) * (1 + reps / 30);
  double get volume => (weightKg ?? 0) * reps;

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'reps': reps,
    'weightKg': weightKg,
    'durationSeconds': durationSeconds,
  };

  factory SetLog.fromJson(Map<String, dynamic> j) => SetLog(
    exerciseId: j['exerciseId'] as String,
    reps: j['reps'] as int? ?? 0,
    weightKg: (j['weightKg'] as num?)?.toDouble(),
    durationSeconds: j['durationSeconds'] as int?,
  );
}

/// A finished workout: what was actually done, set by set.
class WorkoutLog {
  final String id;
  final String routineId;
  final String routineName;
  final DateTime date;
  final List<SetLog> sets;
  final int durationMinutes;

  /// Exact length of the workout (newer logs only).
  final int? durationSeconds;

  const WorkoutLog({
    required this.id,
    required this.routineId,
    required this.routineName,
    required this.date,
    required this.sets,
    this.durationMinutes = 0,
    this.durationSeconds,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'routineId': routineId,
    'routineName': routineName,
    'date': date.toIso8601String(),
    'sets': sets.map((s) => s.toJson()).toList(),
    'durationMinutes': durationMinutes,
    if (durationSeconds != null) 'durationSeconds': durationSeconds,
  };

  factory WorkoutLog.fromJson(Map<String, dynamic> j) => WorkoutLog(
    id: j['id'] as String,
    routineId: j['routineId'] as String,
    routineName: j['routineName'] as String? ?? '',
    date: DateTime.parse(j['date'] as String),
    sets: (j['sets'] as List).map((e) => SetLog.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    durationMinutes: j['durationMinutes'] as int? ?? 0,
    durationSeconds: j['durationSeconds'] as int?,
  );
}

enum CardioType {
  treadmillWalk('Treadmill walk', 4.5),
  treadmillRun('Treadmill run', 9.0),
  walking('Outdoor walk', 3.8),
  running('Outdoor run', 9.8),
  stairmaster('Stairmaster', 9.0),
  cycling('Cycling / bike', 7.0),
  elliptical('Elliptical', 5.0),
  rowing('Rowing', 7.0),
  swimming('Swimming', 6.0),
  hiit('HIIT', 8.0),
  other('Other', 5.0);

  const CardioType(this.label, this.met);
  final String label;

  /// Metabolic equivalent, for a kcal estimate when no watch data is given.
  final double met;
}

class CardioSession {
  final String id;
  final DateTime date;
  final CardioType type;
  final int minutes;
  final double? distanceKm;
  final double? speedKmh;
  final double? inclinePercent;
  final int? avgHeartRate;
  final double kcal;
  final String notes;

  const CardioSession({
    required this.id,
    required this.date,
    required this.type,
    required this.minutes,
    required this.kcal,
    this.distanceKm,
    this.speedKmh,
    this.inclinePercent,
    this.avgHeartRate,
    this.notes = '',
  });

  /// kcal ≈ MET × kg × hours, nudged up for treadmill incline.
  static double estimateKcal(CardioType type, int minutes, double bodyWeightKg, {double? incline}) {
    final met = type.met + ((incline ?? 0) > 0 ? (incline! * 0.35) : 0);
    return met * bodyWeightKg * minutes / 60;
  }

  /// With the calories estimated from type, time and [bodyWeightKg] when the
  /// source gave none (e.g. a watch workout without calorie data).
  CardioSession withKcalEstimate(double bodyWeightKg) {
    if (kcal > 0 || minutes <= 0) return this;
    return CardioSession(
      id: id,
      date: date,
      type: type,
      minutes: minutes,
      kcal: estimateKcal(type, minutes, bodyWeightKg, incline: inclinePercent).roundToDouble(),
      distanceKm: distanceKm,
      speedKmh: speedKmh,
      inclinePercent: inclinePercent,
      avgHeartRate: avgHeartRate,
      notes: notes.isEmpty ? 'Calories estimated' : '$notes · calories estimated',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'type': type.name,
    'minutes': minutes,
    'distanceKm': distanceKm,
    'speedKmh': speedKmh,
    'inclinePercent': inclinePercent,
    'avgHeartRate': avgHeartRate,
    'kcal': kcal,
    'notes': notes,
  };

  factory CardioSession.fromJson(Map<String, dynamic> j) => CardioSession(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    type: CardioType.values.byName(j['type'] as String),
    minutes: j['minutes'] as int,
    distanceKm: (j['distanceKm'] as num?)?.toDouble(),
    speedKmh: (j['speedKmh'] as num?)?.toDouble(),
    inclinePercent: (j['inclinePercent'] as num?)?.toDouble(),
    avgHeartRate: j['avgHeartRate'] as int?,
    kcal: (j['kcal'] as num).toDouble(),
    notes: j['notes'] as String? ?? '',
  );
}

/// A free, ready-made programme from the app owner (Library tab).
class Programme {
  final String id;
  final String title;
  final String level;
  final int daysPerWeek;
  final String summary;
  final List<String> tips;
  final List<WorkoutRoutine> workouts;

  const Programme({
    required this.id,
    required this.title,
    required this.level,
    required this.daysPerWeek,
    required this.summary,
    required this.tips,
    required this.workouts,
  });
}
