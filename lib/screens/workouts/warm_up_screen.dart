import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../models/workout.dart';
import '../../widgets/technique_button.dart';

/// One warm-up move: a library exercise (so its demo can be played) and a dose.
class WarmUpMove {
  const WarmUpMove(this.exerciseId, this.dose);
  final String exerciseId;
  final String dose;
}

/// What to warm up before [routine]: a few minutes of easy cardio, then
/// mobility and activation for the areas the routine trains, then ramp-up
/// sets of the first lift.
({List<WarmUpMove> moves, String? rampUp}) warmUpFor(WorkoutRoutine routine) {
  final groups = {for (final e in routine.exercises) exerciseById(e.exerciseId).muscleGroup};
  final lower = groups.intersection({'Legs', 'Glutes', 'Hamstrings'}).isNotEmpty;
  final upper = groups.intersection({'Chest', 'Back', 'Shoulders', 'Arms', 'Posture'}).isNotEmpty;
  final core = groups.contains('Core');
  final moves = <WarmUpMove>[
    const WarmUpMove('ex_jumping_jack', '2–3 min easy, or 5 min on the bike / incline walk'),
    if (lower || !upper) ...const [
      WarmUpMove('ex_glute_bridge', '2 × 12, squeeze 2 s at the top'),
      WarmUpMove('ex_banded_walk', '2 × 10 steps each way'),
      WarmUpMove('ex_fire_hydrant', '1 × 10 each side'),
    ],
    if (upper) ...const [
      WarmUpMove('ex_cat_cow', '1 × 8 slow'),
      WarmUpMove('ex_band_pull_apart', '2 × 15'),
      WarmUpMove('ex_wall_angel', '1 × 10'),
    ],
    if (core || lower) const WarmUpMove('ex_bird_dog', '1 × 8 each side'),
    if (core) const WarmUpMove('ex_dead_bug', '1 × 8 each side'),
  ];
  final first = routine.exercises.where((e) => !e.isTimed(exerciseById(e.exerciseId))).firstOrNull;
  final rampUp = first == null
      ? null
      : first.weightKg == null || first.weightKg! <= 0
      ? '${exerciseById(first.exerciseId).name}: 1–2 light sets before your working sets.'
      : '${exerciseById(first.exerciseId).name}: ${_kg(first.weightKg! * 0.5)} kg × 10, '
            'then ${_kg(first.weightKg! * 0.75)} kg × 5, then start your working sets.';
  return (moves: moves, rampUp: rampUp);
}

String _kg(double v) {
  final r = (v / 2.5).round() * 2.5;
  return r == r.roundToDouble() ? '${r.round()}' : r.toStringAsFixed(1);
}

/// Shown before a workout starts. Pops true to start the workout.
class WarmUpScreen extends StatefulWidget {
  const WarmUpScreen({super.key, required this.routine});
  final WorkoutRoutine routine;

  @override
  State<WarmUpScreen> createState() => _WarmUpScreenState();
}

class _WarmUpScreenState extends State<WarmUpScreen> {
  late final _plan = warmUpFor(widget.routine);
  final _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Warm up first')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            '5–8 minutes of warm-up raises your body temperature, wakes up the muscles you are about to train '
            'and lowers the risk of injury. Tick the moves as you go.',
            style: t.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _plan.moves.length; i++)
            () {
              final m = _plan.moves[i];
              final ex = exerciseById(m.exerciseId);
              return Card(
                child: CheckboxListTile(
                  key: Key('warm_${m.exerciseId}'),
                  value: _done.contains(i),
                  onChanged: (v) => setState(() => v! ? _done.add(i) : _done.remove(i)),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(ex.name),
                  subtitle: Text(m.dose),
                  secondary: TechniqueButton(exercise: ex, compact: true),
                ),
              );
            }(),
          if (_plan.rampUp case final ramp?) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.stacked_line_chart),
                title: const Text('Ramp-up sets'),
                subtitle: Text(ramp),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              TextButton(
                key: const Key('skipWarmUp'),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Skip'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('startAfterWarmUp'),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text("I'm warm – start workout"),
                  onPressed: () => Navigator.pop(context, true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
