import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../screens/workouts/exercise_library_screen.dart';
import 'technique/dummy.dart';
import 'technique/moves.dart';

/// The in-app technique clip for an exercise: our own hosted video when one
/// exists, otherwise the animated mannequin. Never leaves the app.
class TechniqueView extends StatelessWidget {
  const TechniqueView({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(8),
      child: exercise.videoUrl != null
          ? ExerciseVideo(url: exercise.videoUrl!)
          : DummyPlayer(key: ValueKey(exercise.id), move: moveFor(exercise.id) ?? idle),
    );
  }
}

/// Bottom sheet with the looping demo and the key cues.
Future<void> openTechnique(BuildContext context, Exercise e) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (ctx) {
    final t = Theme.of(ctx);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(e.name, style: t.textTheme.titleLarge),
            Text('${e.muscleGroup} · ${e.equipment}', style: t.textTheme.labelMedium),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 4 / 3,
              child: TechniqueView(exercise: e),
            ),
            const SizedBox(height: 12),
            Text(e.instructions, style: t.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  },
);

class TechniqueButton extends StatelessWidget {
  const TechniqueButton({super.key, required this.exercise, this.compact = false});

  final Exercise exercise;
  final bool compact;

  @override
  Widget build(BuildContext context) => compact
      ? IconButton(
          tooltip: 'Watch technique',
          icon: const Icon(Icons.play_circle_fill),
          color: Theme.of(context).colorScheme.primary,
          onPressed: () => openTechnique(context, exercise),
        )
      : TextButton.icon(
          icon: const Icon(Icons.play_circle_fill),
          label: const Text('Technique'),
          onPressed: () => openTechnique(context, exercise),
        );
}
