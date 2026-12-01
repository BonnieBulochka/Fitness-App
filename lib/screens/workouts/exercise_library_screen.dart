import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../data/seed_data.dart';
import '../../models/workout.dart';
import '../../widgets/technique_button.dart';

/// Exercise library. With [pickMode], tapping an exercise pops it.
class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key, this.pickMode = false});

  final bool pickMode;

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  String? _group;

  @override
  Widget build(BuildContext context) {
    final groups = exerciseLibrary.map((e) => e.muscleGroup).toSet().toList()..sort();
    final list = exerciseLibrary.where((e) => _group == null || e.muscleGroup == _group).toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.pickMode ? 'Add exercise' : 'Exercise library')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _group == null,
                    onSelected: (_) => setState(() => _group = null),
                  ),
                ),
                for (final g in groups)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(g),
                      selected: _group == g,
                      onSelected: (_) => setState(() => _group = g),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final e = list[i];
                return ListTile(
                  leading: TechniqueButton(exercise: e, compact: true),
                  title: Text(e.name),
                  subtitle: Text('${e.muscleGroup} · ${e.equipment}${e.timed ? ' · timed' : ''}'),
                  trailing: widget.pickMode
                      ? IconButton(icon: const Icon(Icons.info_outline), onPressed: () => _openDetail(e))
                      : null,
                  onTap: () => widget.pickMode ? Navigator.of(context).pop(e) : _openDetail(e),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openDetail(Exercise e) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExerciseDetailScreen(exercise: e)));
}

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: exercise.videoUrl == null
                ? Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.ondemand_video, size: 48),
                        SizedBox(height: 8),
                        Text('Our own clip is coming soon'),
                      ],
                    ),
                  )
                : _ExerciseVideo(url: exercise.videoUrl!),
          ),
          const SizedBox(height: 16),
          Text('${exercise.muscleGroup} · ${exercise.equipment}', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Text(exercise.instructions, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          if (exercise.videoUrl == null)
            FilledButton.icon(
              icon: const Icon(Icons.play_circle_fill),
              label: const Text('Watch technique videos'),
              onPressed: () => openTechnique(context, exercise),
            ),
        ],
      ),
    );
  }
}

class _ExerciseVideo extends StatefulWidget {
  const _ExerciseVideo({required this.url});
  final String url;

  @override
  State<_ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<_ExerciseVideo> {
  late final VideoPlayerController _c;

  @override
  void initState() {
    super.initState();
    _c = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..setLooping(true)
      ..initialize().then((_) {
        if (mounted) setState(() {});
        _c.play();
      });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _c.value.isInitialized
      ? ClipRRect(borderRadius: BorderRadius.circular(12), child: VideoPlayer(_c))
      : const Center(child: CircularProgressIndicator());
}
