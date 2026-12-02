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
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final groups = exerciseLibrary.map((e) => e.muscleGroup).toSet().toList()..sort();
    final words = _query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final list = exerciseLibrary.where((e) {
      if (_group != null && e.muscleGroup != _group) return false;
      final hay = '${e.name} ${e.muscleGroup} ${e.equipment}'.toLowerCase();
      return words.every(hay.contains);
    }).toList()..sort((a, b) => a.name.compareTo(b.name));
    return Scaffold(
      appBar: AppBar(title: Text(widget.pickMode ? 'Add exercise' : 'Exercise library')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              key: const Key('exerciseSearch'),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search, e.g. romanian dumbbell',
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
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
          if (list.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Text('No exercise matches. Try another word.')),
          Expanded(
            child: ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
          AspectRatio(aspectRatio: 0.95, child: TechniqueView(exercise: exercise)),
          const SizedBox(height: 16),
          Text('${exercise.muscleGroup} · ${exercise.equipment}', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TechniqueNotes(exercise: exercise),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Loops a produced technique clip: bundled with the app ([asset]) or
/// hosted ([url]).
class ExerciseVideo extends StatefulWidget {
  const ExerciseVideo({super.key, this.url, this.asset}) : assert(url != null || asset != null);
  final String? url;
  final String? asset;

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> {
  late final VideoPlayerController _c;

  @override
  void initState() {
    super.initState();
    _c =
        (widget.asset != null
              ? VideoPlayerController.asset(widget.asset!)
              : VideoPlayerController.networkUrl(Uri.parse(widget.url!)))
          ..setLooping(true)
          ..setVolume(0)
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
      ? ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(width: _c.value.size.width, height: _c.value.size.height, child: VideoPlayer(_c)),
          ),
        )
      : const Center(child: CircularProgressIndicator());
}
