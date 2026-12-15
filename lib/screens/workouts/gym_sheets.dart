import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../data/seed_data.dart';
import '../../models/workout.dart';
import '../../services/records.dart';
import 'exercise_library_screen.dart';

/// "20 kg × 10, 20 kg × 9" or "45s, 40s".
String setsText(List<SetLog> sets) => sets
    .map(
      (s) => s.durationSeconds != null
          ? '${s.durationSeconds}s'
          : '${s.weightKg == null ? '' : '${kgText(s.weightKg!)} kg × '}${s.reps}',
    )
    .join(', ');

String kgText(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

Future<String?> _askText(BuildContext context, {required String title, String hint = '', String initial = ''}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        key: const Key('gymText'),
        controller: c,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        maxLines: null,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
          key: const Key('gymTextOk'),
          onPressed: () => Navigator.pop(ctx, c.text.trim()),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

/// A note on an exercise at one gym; null if cancelled.
Future<String?> askExerciseNote(BuildContext context, Exercise e, Gym gym, String now) => _askText(
  context,
  title: '${e.name} – ${gym.name}',
  hint: 'Equipment and settings, e.g. "blue machine by the window, seat 4"',
  initial: now,
);

/// Choose, add, rename or remove a gym. Pops with the chosen one.
Future<Gym?> pickGym(BuildContext context) => showModalBottomSheet<Gym>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _GymSheet(),
);

class _GymSheet extends ConsumerWidget {
  const _GymSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gyms = ref.watch(gymsProvider);
    final current = ref.watch(currentGymProvider);
    final notifier = ref.read(gymsProvider.notifier);
    final t = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Where are you training?', style: t.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Machines and cables differ from gym to gym, so their weights, records and charts are kept for each '
              'gym. Dumbbells, barbells and bodyweight count the same everywhere.',
              style: t.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final g in gyms)
              ListTile(
                key: Key('gym_${g.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(g.id == current.id ? Icons.check_circle : Icons.circle_outlined),
                title: Text(g.name),
                trailing: PopupMenuButton<String>(
                  onSelected: (a) async {
                    if (a == 'remove') return notifier.remove(g.id);
                    final name = await _askText(context, title: 'Rename gym', initial: g.name);
                    if (name != null && name.isNotEmpty) notifier.upsert(Gym(id: g.id, name: name));
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'rename', child: Text('Rename')),
                    if (gyms.length > 1) const PopupMenuItem(value: 'remove', child: Text('Remove from the list')),
                  ],
                ),
                onTap: () => Navigator.pop(context, g),
              ),
            OutlinedButton.icon(
              key: const Key('addGym'),
              icon: const Icon(Icons.add),
              label: const Text('Add a gym'),
              onPressed: () async {
                final name = await _askText(context, title: 'New gym', hint: 'Name, e.g. "Hotel gym"');
                if (name == null || name.isEmpty) return;
                final gym = Gym(id: newId('gym'), name: name);
                notifier.upsert(gym);
                if (context.mounted) Navigator.pop(context, gym);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Exercises that can stand in for [e] when its equipment is missing: the
/// same movement first, then others for the same muscles.
List<Exercise> alternativesFor(Exercise e) {
  final same = exerciseLibrary
      .where((x) => x.id != e.id && x.muscleGroup == e.muscleGroup && x.timed == e.timed)
      .toList();
  int rank(Exercise x) => (x.demoId == e.demoId ? 0 : 2) + (x.equipment == e.equipment ? 1 : 0);
  return same..sort((a, b) => rank(a) != rank(b) ? rank(a) - rank(b) : a.name.compareTo(b.name));
}

/// Pick another exercise instead of [e]; shows what was done last time.
Future<Exercise?> pickAlternative(BuildContext context, Exercise e, List<SetLog> Function(String id) lastTime) =>
    showModalBottomSheet<Exercise>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text('Instead of ${e.name}', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Same muscles, other equipment. Only for today, unless you choose to keep it.'),
            for (final x in alternativesFor(e))
              ListTile(
                key: Key('alt_${x.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(x.name),
                subtitle: Text(
                  [x.equipment, if (lastTime(x.id) case final s when s.isNotEmpty) 'last: ${setsText(s)}'].join(' · '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(ctx, x),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Search all exercises'),
              onPressed: () async {
                final x = await Navigator.of(ctx)
                    .push<Exercise>(MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen(pickMode: true)));
                if (x != null && ctx.mounted) Navigator.pop(ctx, x);
              },
            ),
          ],
        ),
      ),
    );

/// "Last time at Home gym (3 Dec): 20 kg × 10" for a machine the user has
/// only used elsewhere; null if there is nothing to say.
String? elsewhereText(String exerciseId, List<WorkoutLog> logs, {required String routineId, required Gym gym}) {
  if (!gymSpecific(exerciseId)) return null;
  for (final l in logs.reversed) {
    if (l.routineId != routineId || l.gymId == gym.id) continue;
    final sets = l.sets.where((s) => s.exerciseId == exerciseId).toList();
    if (sets.isEmpty) continue;
    return 'First time at ${gym.name}: find your weight here. At ${l.gymName ?? 'your other gym'} '
        '(${DateFormat.MMMd().format(l.date)}) it was ${setsText(sets)}.';
  }
  return null;
}
