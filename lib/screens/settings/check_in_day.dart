import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../data/providers.dart';

const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// Lets the user choose the weekly check-in day and time; saves it and
/// (re)schedules the reminder.
Future<void> pickCheckInDay(BuildContext context, WidgetRef ref, {String? intro}) async {
  final current = ref.read(checkInReminderProvider);
  var day = current.weekday;
  var time = TimeOfDay(hour: current.hour, minute: current.minute);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: const Text('Weekly check-in day'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (intro != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(intro)),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  ChoiceChip(
                    label: Text(weekdays[d - 1].substring(0, 3)),
                    selected: day == d,
                    onSelected: (_) => set(() => day = d),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.schedule),
              label: Text('Reminder at ${time.format(ctx)}'),
              onPressed: () async {
                final t = await showTimePicker(context: ctx, initialTime: time);
                if (t != null) set(() => time = t);
              },
            ),
            const SizedBox(height: 4),
            Text(
              'On that day you get a reminder. Once your weight, waist and front/side/back photos are in, '
              'your coach reviews everything automatically.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save'))],
      ),
    ),
  );
  if (ok != true) return;
  ref
      .read(checkInReminderProvider.notifier)
      .set(CheckInReminder(enabled: true, weekday: day, hour: time.hour, minute: time.minute));
  await syncCheckInReminder(ref);
}
