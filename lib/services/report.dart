import '../data/providers.dart' show ActivityGoals, dateOnly, dayKey;
import '../models/coach.dart';
import '../models/food.dart';
import '../models/profile.dart';
import '../models/progress.dart';
import '../models/workout.dart';
import 'records.dart';

/// Everything the progress report reads. Built from providers by the screen.
class ReportInput {
  final String name;
  final UserProfile? profile;
  final MacroGoals goals;
  final ActivityGoals activityGoals;
  final List<CheckIn> checkIns;
  final List<DiaryEntry> diary;
  final Set<String> completedMeals;
  final List<WorkoutLog> workouts;
  final List<CardioSession> cardio;
  final Map<String, int> steps;
  final Map<String, int> water;
  final List<CoachMessage> coach;

  const ReportInput({
    required this.name,
    required this.profile,
    required this.goals,
    required this.activityGoals,
    required this.checkIns,
    required this.diary,
    required this.completedMeals,
    required this.workouts,
    required this.cardio,
    required this.steps,
    required this.water,
    required this.coach,
  });
}

class DayStat {
  final DateTime day;
  final double kcal, protein;
  final int steps, waterMl;
  const DayStat(this.day, this.kcal, this.protein, this.steps, this.waterMl);
}

class ExerciseProgress {
  final String exerciseId;
  final int sessions;
  final SetLog first, last; // top sets
  const ExerciseProgress(this.exerciseId, this.routineName, this.sessions, this.first, this.last);

  /// The same exercise in two workouts is followed separately.
  final String routineName;
}

/// A weekly or monthly summary for the user, a personal trainer, or a coach.
class ProgressReport {
  final String title;
  final DateTime from, to; // inclusive days
  final ReportInput input;

  late final List<DayStat> days;
  late final List<CheckIn> checkIns;
  late final CheckIn? before, after; // last check-in before/at start, last in period
  late final List<WorkoutLog> workouts;
  late final List<CardioSession> cardio;
  late final List<PersonalRecord> records;
  late final List<ExerciseProgress> exercises;
  late final int loggedDays;
  late final double avgKcal, avgProtein, avgCarbs, avgFat;
  late final int daysOnTarget; // kcal within ±10 %
  late final int? avgSteps, avgWater;
  late final int stepGoalDays, waterGoalDays;
  late final int mealsCompleted;

  /// The AI coach's assessments written in this period, oldest first. Kept
  /// apart from the raw data: the report itself never judges.
  late final List<CoachMessage> coachAssessments;

  ProgressReport(this.title, this.from, this.to, this.input) {
    bool inRange(DateTime d) => !dateOnly(d).isBefore(from) && !dateOnly(d).isAfter(to);
    final n = to.difference(from).inDays + 1;
    days = [
      for (var i = 0; i < n; i++)
        () {
          final d = from.add(Duration(days: i));
          final e = input.diary.where((x) => x.date == d);
          return DayStat(
            d,
            e.fold(0.0, (a, x) => a + x.macros.kcal),
            e.fold(0.0, (a, x) => a + x.macros.protein),
            input.steps[dayKey(d)] ?? 0,
            input.water[dayKey(d)] ?? 0,
          );
        }(),
    ];
    final diary = input.diary.where((x) => inRange(x.date)).toList();
    final logged = days.where((d) => d.kcal > 0).toList();
    loggedDays = logged.length;
    final tot = diary.fold(Macros.zero, (a, x) => a + x.macros);
    final div = loggedDays == 0 ? 1 : loggedDays;
    avgKcal = tot.kcal / div;
    avgProtein = tot.protein / div;
    avgCarbs = tot.carbs / div;
    avgFat = tot.fat / div;
    daysOnTarget = logged.where((d) => (d.kcal - input.goals.kcal).abs() <= input.goals.kcal * 0.1).length;
    final s = days.where((d) => d.steps > 0), w = days.where((d) => d.waterMl > 0);
    avgSteps = s.isEmpty ? null : s.fold(0, (a, d) => a + d.steps) ~/ s.length;
    avgWater = w.isEmpty ? null : w.fold(0, (a, d) => a + d.waterMl) ~/ w.length;
    stepGoalDays = days.where((d) => d.steps >= input.activityGoals.steps).length;
    waterGoalDays = days.where((d) => d.waterMl >= input.activityGoals.waterMl).length;
    mealsCompleted = input.completedMeals.where((k) {
      final d = DateTime.tryParse(k.split('|').first);
      return d != null && inRange(d);
    }).length;

    checkIns = input.checkIns.where((c) => inRange(c.date)).toList();
    final prior = input.checkIns.where((c) => c.date.isBefore(from)).toList();
    before = prior.isNotEmpty ? prior.last : (checkIns.isNotEmpty ? checkIns.first : null);
    after = checkIns.isNotEmpty ? checkIns.last : null;

    workouts = input.workouts.where((l) => inRange(l.date)).toList();
    cardio = input.cardio.where((c) => inRange(c.date)).toList();

    records = [
      for (final (l, r) in recordsIn(input.workouts))
        if (inRange(l.date)) r,
    ];

    // Top set per workout, per routine (and gym, for machines and cables).
    final byEx = <(String, String, String), List<(WorkoutLog, SetLog)>>{};
    for (final l in workouts) {
      for (final id in l.sets.map((x) => x.exerciseId).toSet()) {
        final top = l.sets
            .where((x) => x.exerciseId == id)
            .reduce((a, b) => (b.weightKg ?? 0) > (a.weightKg ?? 0) ? b : a);
        byEx.putIfAbsent((id, l.routineId, gymSpecific(id) ? l.gymId : ''), () => []).add((l, top));
      }
    }
    exercises = [
      for (final MapEntry(key: (id, _, _), value: tops) in byEx.entries)
        ExerciseProgress(id, tops.last.$1.routineName, tops.length, tops.first.$2, tops.last.$2),
    ];

    coachAssessments = input.coach.where((m) => m.kind == CoachMessageKind.weeklyReview && inRange(m.at)).toList();
  }

  int get totalSets => workouts.fold(0, (a, l) => a + l.sets.length);
  double get totalVolume => workouts.fold(0.0, (a, l) => a + l.sets.fold(0.0, (b, s) => b + s.volume));
  int get cardioMinutes => cardio.fold(0, (a, c) => a + c.minutes);
  double get cardioKcal => cardio.fold(0.0, (a, c) => a + c.kcal);

  /// Average 1–5 self-ratings across check-ins in the period.
  Map<String, double> get ratings {
    final out = <String, double>{};
    void add(String k, Iterable<int?> v) {
      final x = v.whereType<int>();
      if (x.isNotEmpty) out[k] = x.reduce((a, b) => a + b) / x.length;
    }

    add('Energy', checkIns.map((c) => c.energy));
    add('Sleep', checkIns.map((c) => c.sleep));
    add('Hunger', checkIns.map((c) => c.hunger));
    add('Stress', checkIns.map((c) => c.stress));
    add('Motivation', checkIns.map((c) => c.motivation));
    add('Digestion', checkIns.map((c) => c.digestion));
    add('Nutrition adherence', checkIns.map((c) => c.dietAdherence));
    add('Training adherence', checkIns.map((c) => c.trainingAdherence));
    return out;
  }
}
