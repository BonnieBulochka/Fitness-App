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
  const ExerciseProgress(this.exerciseId, this.sessions, this.first, this.last);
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
  late final List<String> achievements, shortcomings, improvements;
  late final String? coachSummary;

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

    final history = <SetLog>[];
    final recs = <PersonalRecord>[];
    for (final l in input.workouts) {
      for (final set in l.sets) {
        final r = checkRecord(set, history);
        if (r != null && inRange(l.date)) recs.add(r);
        history.add(set);
      }
    }
    records = recs;

    final byEx = <String, List<SetLog>>{}; // top set per workout
    final count = <String, int>{};
    for (final l in workouts) {
      final ids = l.sets.map((x) => x.exerciseId).toSet();
      for (final id in ids) {
        final sets = l.sets.where((x) => x.exerciseId == id).toList()
          ..sort((a, b) => (b.weightKg ?? 0).compareTo(a.weightKg ?? 0));
        byEx.putIfAbsent(id, () => []).add(sets.first);
        count[id] = (count[id] ?? 0) + 1;
      }
    }
    exercises = [for (final e in byEx.entries) ExerciseProgress(e.key, count[e.key]!, e.value.first, e.value.last)];

    final weeks = n / 7;
    final ag = input.activityGoals;
    final cardioMin = cardio.fold(0, (a, c) => a + c.minutes);
    final dW = before?.weightKg != null && after?.weightKg != null ? after!.weightKg! - before!.weightKg! : null;
    final dWaist = before?.waistCm != null && after?.waistCm != null ? after!.waistCm! - before!.waistCm! : null;
    final goal = input.profile?.goal;
    final losing = goal == FitnessGoal.loseFat || goal == FitnessGoal.competitionPrep;

    achievements = [
      if (dW != null && (losing || goal == null) && dW < 0) 'Lost ${(-dW).toStringAsFixed(1)} kg',
      if (dW != null && !losing && goal != null && goal != FitnessGoal.maintain && dW > 0)
        'Gained ${dW.toStringAsFixed(1)} kg',
      if (dWaist != null && dWaist < 0) 'Waist down ${(-dWaist).toStringAsFixed(1)} cm',
      if (records.isNotEmpty) '${records.length} personal record${records.length == 1 ? '' : 's'}',
      if (workouts.length >= (ag.workoutsPerWeek * weeks).floor() && workouts.isNotEmpty)
        'Hit the training goal: ${workouts.length} workouts',
      if (stepGoalDays > 0) 'Step goal reached on $stepGoalDays of $n days',
      if (waterGoalDays > 0) 'Water goal reached on $waterGoalDays of $n days',
      if (loggedDays >= (n * 0.85).floor() && loggedDays > 0) 'Food logged on $loggedDays of $n days',
      if (cardioMin >= ag.cardioMinutesPerWeek * weeks && cardioMin > 0) 'Cardio goal done: $cardioMin min',
    ];
    shortcomings = [
      if (loggedDays < n * 0.7) 'Food logged on only $loggedDays of $n days',
      if (loggedDays > 0 && avgProtein < input.goals.protein * 0.9)
        'Protein below target (${avgProtein.round()} of ${input.goals.protein.round()} g)',
      if (loggedDays > 0 && daysOnTarget < loggedDays * 0.6)
        'Calories on target on only $daysOnTarget of $loggedDays logged days',
      if (avgSteps != null && avgSteps! < ag.steps * 0.85) 'Steps below goal (avg ${avgSteps!} of ${ag.steps})',
      if (avgWater != null && avgWater! < ag.waterMl * 0.8)
        'Water below goal (avg ${(avgWater! / 1000).toStringAsFixed(1)} L)',
      if (workouts.length < (ag.workoutsPerWeek * weeks).floor())
        '${workouts.length} of ${(ag.workoutsPerWeek * weeks).floor()} planned workouts',
      if (cardioMin < ag.cardioMinutesPerWeek * weeks * 0.8)
        'Cardio $cardioMin of ${(ag.cardioMinutesPerWeek * weeks).round()} min',
      if (checkIns.isEmpty) 'No check-in in this period',
      if (after != null && after!.photos.length < 3) 'Progress photos incomplete',
    ];
    improvements = [
      if (loggedDays < n * 0.7) 'Log every day, even roughly – meal scan makes it a 10-second job.',
      if (loggedDays > 0 && avgProtein < input.goals.protein * 0.9)
        'Add one protein serving per day (Greek yogurt, eggs, shake) to close the gap.',
      if (avgSteps != null && avgSteps! < ag.steps * 0.85) 'Two 15-minute walks after meals add ~3,000 steps.',
      if (avgWater != null && avgWater! < ag.waterMl * 0.8)
        'Drink a glass of water with every meal and before training.',
      if (workouts.length < (ag.workoutsPerWeek * weeks).floor())
        'Book training sessions in your calendar like appointments.',
      if (records.isEmpty && workouts.isNotEmpty)
        'Progressive overload: add a rep or 2.5 kg on your first exercise each session.',
      if (checkIns.isEmpty || (after != null && after!.photos.length < 3))
        'Complete the weekly check-in with front, side and back photos so your coach can see the change.',
    ];

    final reviews = input.coach.where((m) => m.kind == CoachMessageKind.weeklyReview && inRange(m.at)).toList();
    coachSummary = reviews.isEmpty ? null : reviews.last.text;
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
