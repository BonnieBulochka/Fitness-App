import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/workout.dart';
import '../screens/workouts/exercise_library_screen.dart';

/// Opens the technique video for an exercise: our own clip in the in-app
/// player when it exists, otherwise technique videos on YouTube.
Future<void> openTechnique(BuildContext context, Exercise e) async {
  if (e.videoUrl != null) {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExerciseDetailScreen(exercise: e)));
    return;
  }
  final ok = await launchUrl(e.techniqueUri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the video')));
  }
}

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
