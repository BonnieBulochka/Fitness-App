import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../theme.dart';

/// A goal reached right now, to be celebrated once.
class Achievement {
  final String key;
  final IconData icon;
  final String title;
  final String message;
  const Achievement(this.key, this.icon, this.title, this.message);
}

DateTime _weekStart(DateTime d) => dateOnly(d).subtract(Duration(days: d.weekday - 1));

/// Goals reached today / this week that were not celebrated yet. Claims them.
List<Achievement> newAchievements(WidgetRef ref, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final goals = ref.read(activityGoalsProvider);
  final celebrated = ref.read(celebratedProvider.notifier);
  final out = <Achievement>[];
  void check(bool reached, Achievement a) {
    if (reached && celebrated.claim(a.key)) out.add(a);
  }

  final steps = ref.read(stepsProvider.notifier).of(today);
  check(
    goals.steps > 0 && steps >= goals.steps,
    Achievement(
      'steps|${dayKey(today)}',
      Icons.directions_walk,
      'Step goal smashed! 👟',
      '$steps steps today – your goal was ${goals.steps}.',
    ),
  );
  final water = ref.read(waterProvider.notifier).of(today);
  check(
    goals.waterMl > 0 && water >= goals.waterMl,
    Achievement(
      'water|${dayKey(today)}',
      Icons.water_drop,
      'Hydration goal reached! 💧',
      '${(water / 1000).toStringAsFixed(1)} L today. Your skin, energy and recovery thank you.',
    ),
  );
  final week = _weekStart(today);
  final workouts = ref.read(workoutLogsProvider).where((l) => !l.date.isBefore(week)).length;
  check(
    goals.workoutsPerWeek > 0 && workouts >= goals.workoutsPerWeek,
    Achievement(
      'workouts|${dayKey(week)}',
      Icons.fitness_center,
      'Weekly training goal done! 🏋️',
      '$workouts workouts this week. That\'s how results are built.',
    ),
  );
  final cardio = ref.read(cardioProvider).where((c) => !c.date.isBefore(week)).fold(0, (a, c) => a + c.minutes);
  check(
    goals.cardioMinutesPerWeek > 0 && cardio >= goals.cardioMinutesPerWeek,
    Achievement(
      'cardio|${dayKey(week)}',
      Icons.directions_run,
      'Cardio goal complete! 🔥',
      '$cardio minutes of cardio this week.',
    ),
  );
  return out;
}

/// Checks goals and shows a congratulation for each new one.
Future<void> celebrateGoals(BuildContext context, WidgetRef ref) async {
  for (final a in newAchievements(ref)) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(a.icon, size: 56, color: AppColors.lime),
        title: Text(a.title, textAlign: TextAlign.center),
        content: Text(a.message, textAlign: TextAlign.center),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Yes! 🎉'))],
      ),
    );
  }
}
