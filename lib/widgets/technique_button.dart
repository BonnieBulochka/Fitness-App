import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/exercise_catalog.dart';
import '../data/providers.dart';
import '../models/workout.dart';
import '../screens/workouts/exercise_library_screen.dart';
import 'technique/dummy.dart';
import 'technique/moves.dart';
import 'technique/muscles.dart';

/// Who demonstrates the exercises: the mannequin or Bonnie. Remembered.
class BonnieDemoNotifier extends Notifier<bool> {
  static const _key = 'demo_bonnie';
  @override
  bool build() => ref.read(localStoreProvider).readObject(_key)?['on'] as bool? ?? false;
  void set(bool on) {
    state = on;
    ref.read(localStoreProvider).writeObject(_key, {'on': on});
  }
}

final bonnieDemoProvider = NotifierProvider<BonnieDemoNotifier, bool>(BonnieDemoNotifier.new);

/// A produced 360° clip shipped with the app, if there is one, for the
/// chosen demonstrator: `assets/technique/<id>_bonnie.mp4` or
/// `<id>_athlete.mp4`, else `<id>.mp4`, else the other demonstrator's clip.
/// `<id>` is the exercise or the one whose demo it reuses.
Future<String?> bundledTechniqueVideo(Exercise e, {bool bonnie = false}) async {
  try {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
    final mine = bonnie ? 'bonnie' : 'athlete', other = bonnie ? 'athlete' : 'bonnie';
    for (final suffix in ['_$mine', '', '_$other']) {
      for (final id in {e.id, e.demoId}) {
        final path = 'assets/technique/$id$suffix.mp4';
        if (assets.contains(path)) return path;
      }
    }
  } catch (_) {}
  return null;
}

/// Bonnie's own technique clip, if one is produced for this exercise. When
/// there is one, the viewer shows only that clip, without the mannequin.
Future<String?> bonnieTechniqueVideo(Exercise e) async {
  try {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
    for (final id in {e.id, e.demoId}) {
      final path = 'assets/technique/${id}_bonnie.mp4';
      if (assets.contains(path)) return path;
    }
  } catch (_) {}
  return null;
}

/// Instructions, set-up scenarios and the tempo cue.
class TechniqueNotes extends StatelessWidget {
  const TechniqueNotes({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final variations = variationsOf(exercise);
    Widget bullet(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7, right: 8),
            child: Icon(Icons.circle, size: 6, color: t.colorScheme.primary),
          ),
          Expanded(child: Text(text, style: t.textTheme.bodyMedium)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(exercise.instructions, style: t.textTheme.bodyLarge),
        if (variations.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Set-up changes the target', style: t.textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final v in variations) bullet(v),
        ],
        if (!exercise.timed) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.slow_motion_video, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(tempoNote, style: t.textTheme.bodySmall)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The in-app technique clip for an exercise: our own hosted video when one
/// exists, otherwise the animated 3D demonstrator with camera angles.
/// Never leaves the app.
class TechniqueView extends ConsumerWidget {
  const TechniqueView({super.key, required this.exercise, this.showAvatarSwitch = true});
  final Exercise exercise;
  final bool showAvatarSwitch;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<String?>(
    future: bonnieTechniqueVideo(exercise),
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      final clip = snap.data;
      return clip == null ? _withSwitch(context, ref) : _bonnieOnly(context, clip);
    },
  );

  /// Bonnie's AI-generated clip only: no mannequin, no switch.
  Widget _bonnieOnly(BuildContext context, String clip) {
    final t = Theme.of(context);
    return Column(
      key: const Key('bonnieOnlyTechnique'),
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(8),
            child: ExerciseVideo(asset: clip),
          ),
        ),
        if (musclesFor(exercise.id, exercise.demoId) case final m?) ...[
          const SizedBox(height: 6),
          MuscleLegend(targets: m),
        ],
      ],
    );
  }

  Widget _withSwitch(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final bonnie = ref.watch(bonnieDemoProvider);
    return Column(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(8),
            child: FutureBuilder<String?>(
              key: ValueKey(bonnie),
              future: bundledTechniqueVideo(exercise, bonnie: bonnie),
              builder: (context, snap) {
                final asset = snap.data;
                if (asset != null) return ExerciseVideo(asset: asset);
                if (exercise.videoUrl != null) return ExerciseVideo(url: exercise.videoUrl!);
                return DummyPlayer(
                  key: ValueKey(exercise.id),
                  move: moveFor(exercise.demoId) ?? idle,
                  bonnie: bonnie,
                  muscles: musclesFor(exercise.id, exercise.demoId),
                );
              },
            ),
          ),
        ),
        if (musclesFor(exercise.id, exercise.demoId) case final m?) ...[
          const SizedBox(height: 6),
          MuscleLegend(targets: m),
        ],
        if (showAvatarSwitch && exercise.videoUrl == null) ...[
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, icon: Icon(Icons.accessibility_new), label: Text('Mannequin')),
              ButtonSegment(value: true, icon: Icon(Icons.pets), label: Text('Bonnie')),
            ],
            selected: {bonnie},
            onSelectionChanged: (s) => ref.read(bonnieDemoProvider.notifier).set(s.first),
          ),
        ],
      ],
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
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.88),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(e.name, style: t.textTheme.titleLarge),
              Text('${e.muscleGroup} · ${e.equipment}', style: t.textTheme.labelMedium),
              const SizedBox(height: 12),
              AspectRatio(aspectRatio: 0.95, child: TechniqueView(exercise: e)),
              const SizedBox(height: 12),
              TechniqueNotes(exercise: e),
            ],
          ),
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

/// "Working" key under the demo: red = main muscles, orange = helpers.
class MuscleLegend extends StatelessWidget {
  const MuscleLegend({super.key, required this.targets});
  final MuscleTargets targets;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Widget item(Color c, String label, Iterable<Muscle> ms) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(child: Text('$label ${ms.map((m) => m.label).join(', ')}', style: t.textTheme.labelMedium)),
      ],
    );
    return Column(
      key: const Key('muscleLegend'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        item(const Color(0xFFE0362C), 'Working:', targets.primary),
        if (targets.secondary.isNotEmpty) ...[
          const SizedBox(height: 2),
          item(const Color(0xFFF08A4B), 'Helping:', targets.secondary),
        ],
      ],
    );
  }
}
