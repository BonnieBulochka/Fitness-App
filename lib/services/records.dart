import '../data/seed_data.dart' show exerciseLibrary;
import '../models/workout.dart';

/// A personal record hit by one set.
class PersonalRecord {
  final String exerciseId;
  final String message;
  const PersonalRecord(this.exerciseId, this.message);
}

String _kg(double v) => v == v.roundToDouble() ? '${v.round()} kg' : '${v.toStringAsFixed(1)} kg';

/// Compares [set] with every earlier set of the same exercise in [history].
/// Returns a record when the set beats the heaviest weight, or does more
/// reps at the same or a heavier weight, or holds longer (timed exercises).
/// No record on the very first time an exercise is done.
PersonalRecord? checkRecord(SetLog set, Iterable<SetLog> history) {
  final prior = history.where((s) => s.exerciseId == set.exerciseId).toList();
  if (prior.isEmpty) return null;

  if (set.durationSeconds != null) {
    final best = prior.map((s) => s.durationSeconds ?? 0).fold(0, (a, b) => a > b ? a : b);
    if (set.durationSeconds! > best) {
      return PersonalRecord(set.exerciseId, 'Longest hold: ${set.durationSeconds}s (was ${best}s)');
    }
    return null;
  }

  final w = set.weightKg ?? 0;
  final maxWeight = prior.map((s) => s.weightKg ?? 0).fold(0.0, (a, b) => a > b ? a : b);
  if (w > maxWeight && set.reps > 0) {
    return PersonalRecord(set.exerciseId, 'Heaviest yet: ${_kg(w)} × ${set.reps} (was ${_kg(maxWeight)})');
  }
  final repsAtOrAbove = prior.where((s) => (s.weightKg ?? 0) >= w).map((s) => s.reps);
  final bestReps = repsAtOrAbove.isEmpty ? 0 : repsAtOrAbove.reduce((a, b) => a > b ? a : b);
  if (repsAtOrAbove.isNotEmpty && set.reps > bestReps) {
    return PersonalRecord(
      set.exerciseId,
      w > 0
          ? 'Rep record: ${set.reps} reps at ${_kg(w)} (best was $bestReps)'
          : 'Rep record: ${set.reps} reps (best was $bestReps)',
    );
  }
  return null;
}

/// Whether a weight only means something on the equipment it was done with:
/// 20 kg on one cable tower or machine is not 20 kg on another. Dumbbells,
/// barbells and body weight are the same everywhere.
bool gymSpecific(String exerciseId) {
  final e = exerciseLibrary.where((e) => e.id == exerciseId).firstOrNull;
  if (e == null) return false;
  final q = e.equipment.toLowerCase();
  return q.contains('machine') || q.contains('cable');
}

/// The workouts in which [exerciseId] can be compared: the same routine (the
/// same exercise on another day is trained differently) and, for machines
/// and cables, the same gym.
List<WorkoutLog> comparableLogs(
  String exerciseId,
  List<WorkoutLog> logs, {
  required String routineId,
  required String gymId,
}) => [
  for (final l in logs)
    if (l.routineId == routineId && (l.gymId == gymId || !gymSpecific(exerciseId))) l,
];

/// Every personal record in [logs] (oldest first) with its workout, each set
/// compared only with comparable earlier ones.
List<(WorkoutLog, PersonalRecord)> recordsIn(Iterable<WorkoutLog> logs) {
  final out = <(WorkoutLog, PersonalRecord)>[];
  final history = <String, List<SetLog>>{};
  for (final l in logs) {
    for (final s in l.sets) {
      final earlier = history.putIfAbsent(
        '${l.routineId}|${s.exerciseId}|${gymSpecific(s.exerciseId) ? l.gymId : ''}',
        () => [],
      );
      final r = checkRecord(s, earlier);
      if (r != null) out.add((l, r));
      earlier.add(s);
    }
  }
  return out;
}

/// What the user did last time for an exercise, set by set (for "previous").
/// Pass [comparableLogs] to stay within one routine.
List<SetLog> lastPerformance(String exerciseId, List<WorkoutLog> logs) {
  for (final log in logs.reversed) {
    final sets = log.sets.where((s) => s.exerciseId == exerciseId).toList();
    if (sets.isNotEmpty) return sets;
  }
  return const [];
}

enum StrengthMetric {
  topWeight('Top weight', 'kg'),
  totalReps('Total reps', 'reps'),
  volume('Volume', 'kg'),
  estimated1Rm('Est. 1RM', 'kg'),
  longestHold('Longest hold', 's');

  const StrengthMetric(this.label, this.unit);
  final String label;
  final String unit;
}

class StrengthPoint {
  final DateTime date;
  final double value;
  final bool record;
  const StrengthPoint(this.date, this.value, this.record);
}

/// One point per workout for [exerciseId], marking workouts that set a new best.
List<StrengthPoint> strengthSeries(String exerciseId, List<WorkoutLog> logs, StrengthMetric metric) {
  final out = <StrengthPoint>[];
  var best = double.negativeInfinity;
  for (final log in logs) {
    final sets = log.sets.where((s) => s.exerciseId == exerciseId).toList();
    if (sets.isEmpty) continue;
    final v = switch (metric) {
      StrengthMetric.topWeight => sets.map((s) => s.weightKg ?? 0).reduce((a, b) => a > b ? a : b),
      StrengthMetric.totalReps => sets.fold<double>(0, (a, s) => a + s.reps),
      StrengthMetric.volume => sets.fold<double>(0, (a, s) => a + s.volume),
      StrengthMetric.estimated1Rm => sets.map((s) => s.estimated1Rm).reduce((a, b) => a > b ? a : b),
      StrengthMetric.longestHold =>
        sets.map((s) => (s.durationSeconds ?? 0).toDouble()).reduce((a, b) => a > b ? a : b),
    };
    out.add(StrengthPoint(log.date, v, out.isNotEmpty && v > best));
    if (v > best) best = v;
  }
  return out;
}
