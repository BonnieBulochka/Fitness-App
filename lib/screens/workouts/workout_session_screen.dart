import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/workout.dart';
import '../../services/notification_service.dart';
import '../../services/records.dart';
import '../../theme.dart';
import '../../widgets/technique_button.dart';

class _SetRow {
  _SetRow({String kg = '', String reps = ''})
    : kg = TextEditingController(text: kg),
      reps = TextEditingController(text: reps);
  final TextEditingController kg;
  final TextEditingController reps; // seconds for timed exercises
  bool done = false;

  void dispose() {
    kg.dispose();
    reps.dispose();
  }
}

class _ExerciseBlock {
  _ExerciseBlock(this.item, this.exercise, this.rows, this.previous);
  final RoutineExercise item;
  final Exercise exercise;
  final List<_SetRow> rows;
  final List<SetLog> previous;

  bool get timed => exercise.timed;
  bool get bodyweight => exercise.equipment.toLowerCase().contains('bodyweight');
}

String _num(double? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : '$v');

/// The whole routine on one screen: every exercise with its sets, editable
/// kg and reps, and a tick per set. Ticking a set starts the rest countdown
/// (top-right) and schedules a notification for when the rest is over.
class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key, required this.routine});

  final WorkoutRoutine routine;

  @override
  ConsumerState<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  late final List<_ExerciseBlock> _blocks;
  final _startedAt = DateTime.now();
  final _records = <PersonalRecord>[];
  Timer? _timer;
  DateTime? _restEndsAt;
  WorkoutLog? _finished;
  bool _updateRoutine = true;

  @override
  void initState() {
    super.initState();
    final logs = ref.read(workoutLogsProvider);
    _blocks = [
      for (final item in widget.routine.exercises)
        () {
          final prev = lastPerformance(item.exerciseId, logs);
          final ex = exerciseById(item.exerciseId);
          return _ExerciseBlock(item, ex, [
            for (var i = 0; i < item.sets; i++)
              _SetRow(
                kg: _num(i < prev.length ? prev[i].weightKg ?? item.weightKg : item.weightKg),
                reps: ex.timed ? '${item.durationSeconds ?? 45}' : '${item.reps ?? 10}',
              ),
          ], prev);
        }(),
    ];
    NotificationService.instance.requestPermission();
  }

  @override
  void dispose() {
    _timer?.cancel();
    NotificationService.instance.cancelRest();
    for (final b in _blocks) {
      for (final r in b.rows) {
        r.dispose();
      }
    }
    super.dispose();
  }

  Duration get _remaining {
    final end = _restEndsAt;
    if (end == null) return Duration.zero;
    final d = end.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  int get _doneCount => _blocks.fold(0, (a, b) => a + b.rows.where((r) => r.done).length);
  int get _totalCount => _blocks.fold(0, (a, b) => a + b.rows.length);

  SetLog? _toLog(_ExerciseBlock b, _SetRow r) {
    final kg = double.tryParse(r.kg.text.replaceAll(',', '.'));
    final n = int.tryParse(r.reps.text);
    if (n == null || n <= 0) return null;
    return b.timed
        ? SetLog(exerciseId: b.exercise.id, reps: 1, durationSeconds: n, weightKg: kg)
        : SetLog(exerciseId: b.exercise.id, reps: n, weightKg: kg);
  }

  String? _nextUp() {
    for (final b in _blocks) {
      final i = b.rows.indexWhere((r) => !r.done);
      if (i >= 0) {
        final r = b.rows[i];
        final what = b.timed
            ? '${r.reps.text}s'
            : '${r.reps.text} reps${r.kg.text.isEmpty ? '' : ' @ ${r.kg.text} kg'}';
        return '${b.exercise.name} – set ${i + 1}, $what';
      }
    }
    return null;
  }

  Future<void> _toggleSet(_ExerciseBlock b, _SetRow r) async {
    if (r.done) {
      setState(() => r.done = false);
      return;
    }
    final log = _toLog(b, r);
    if (log == null) {
      _say(b.timed ? 'Enter the seconds you held first' : 'Enter your reps first');
      return;
    }
    if (!b.timed && !b.bodyweight && log.weightKg == null) {
      _say('Enter your working weight (kg) first');
      return;
    }
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();

    // Records: compare with all earlier workouts plus sets already done today.
    final history = [
      for (final l in ref.read(workoutLogsProvider)) ...l.sets,
      for (final other in _blocks)
        for (final row in other.rows)
          if (row.done) ?_toLog(other, row),
    ];
    final record = checkRecord(log, history);
    setState(() => r.done = true);

    final next = _nextUp();
    if (next != null) _startRest(b.item.restSeconds, next);
    if (record != null) {
      _records.add(record);
      await _celebrate(b.exercise.name, record);
    }
    if (next == null && mounted) _say('All sets done! Tap Finish to save your workout.');
  }

  void _startRest(int seconds, String nextUp) {
    if (seconds <= 0) return;
    _restEndsAt = DateTime.now().add(Duration(seconds: seconds));
    NotificationService.instance.scheduleRestOver(
      after: Duration(seconds: seconds),
      nextUp: nextUp,
    );
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining == Duration.zero) {
        t.cancel();
        _restEndsAt = null;
        HapticFeedback.heavyImpact();
      }
      if (mounted) setState(() {});
    });
    setState(() {});
  }

  void _adjustRest(int seconds) {
    if (_restEndsAt == null) return;
    _restEndsAt = _restEndsAt!.add(Duration(seconds: seconds));
    if (_remaining == Duration.zero) return _skipRest();
    NotificationService.instance.scheduleRestOver(after: _remaining, nextUp: _nextUp() ?? 'Finish your workout');
    setState(() {});
  }

  void _skipRest() {
    _timer?.cancel();
    NotificationService.instance.cancelRest();
    setState(() => _restEndsAt = null);
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _celebrate(String exercise, PersonalRecord record) {
    HapticFeedback.heavyImpact();
    return showDialog<void>(
      context: context,
      builder: (ctx) {
        final t = Theme.of(ctx);
        return AlertDialog(
          icon: const Icon(Icons.emoji_events, size: 56, color: AppColors.yellow),
          title: const Text('New personal record! 🎉'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(exercise, style: t.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(record.message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              const Text('That\'s what consistency looks like. Proud of you!', textAlign: TextAlign.center),
            ],
          ),
          actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep going 💪'))],
        );
      },
    );
  }

  void _finish() {
    final sets = [
      for (final b in _blocks)
        for (final r in b.rows)
          if (r.done) ?_toLog(b, r),
    ];
    _skipRest();
    final log = WorkoutLog(
      id: newId('log'),
      routineId: widget.routine.id,
      routineName: widget.routine.name,
      date: DateTime.now(),
      sets: sets,
      durationMinutes: DateTime.now().difference(_startedAt).inMinutes,
    );
    ref.read(workoutLogsProvider.notifier).upsert(log);
    setState(() => _finished = log);
  }

  void _closeSummary() {
    if (_updateRoutine) {
      // Next time starts from today's numbers.
      final updated = WorkoutRoutine(
        id: widget.routine.id,
        name: widget.routine.name,
        exercises: [
          for (final b in _blocks)
            () {
              final done = b.rows.where((r) => r.done).toList();
              final last = done.isEmpty ? null : _toLog(b, done.last);
              return RoutineExercise(
                exerciseId: b.item.exerciseId,
                sets: b.rows.length,
                reps: b.timed ? null : (last?.reps ?? b.item.reps),
                durationSeconds: b.timed ? (last?.durationSeconds ?? b.item.durationSeconds) : null,
                weightKg: last?.weightKg ?? b.item.weightKg,
                restSeconds: b.item.restSeconds,
              );
            }(),
        ],
      );
      if (ref.read(routinesProvider).any((r) => r.id == updated.id)) {
        ref.read(routinesProvider.notifier).upsert(updated);
      }
    }
    Navigator.of(context).pop();
  }

  Future<bool> _confirmLeave() async {
    if (_doneCount == 0) return true;
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave workout?'),
        content: Text('You have completed $_doneCount of $_totalCount sets.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'discard'), child: const Text('Discard')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep training')),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'finish'), child: const Text('Finish & save')),
        ],
      ),
    );
    if (r == 'finish') _finish();
    return r == 'discard';
  }

  @override
  Widget build(BuildContext context) {
    if (_finished != null) {
      return _Summary(
        log: _finished!,
        records: _records,
        routine: widget.routine,
        updateRoutine: _updateRoutine,
        onUpdateRoutine: (v) => setState(() => _updateRoutine = v),
        onDone: _closeSummary,
      );
    }

    final t = Theme.of(context);
    final r = _remaining;
    final resting = _restEndsAt != null;
    final mmss = '${r.inMinutes}:${(r.inSeconds % 60).toString().padLeft(2, '0')}';

    return PopScope(
      canPop: _doneCount == 0,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.routine.name),
          actions: [
            if (resting)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ActionChip(
                  avatar: const Icon(Icons.timer_outlined, size: 18),
                  label: Text(
                    mmss,
                    key: const Key('restCountdown'),
                    style: t.textTheme.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: t.colorScheme.onPrimary,
                    ),
                  ),
                  backgroundColor: t.colorScheme.primary,
                  side: BorderSide.none,
                  iconTheme: IconThemeData(color: t.colorScheme.onPrimary),
                  onPressed: _restSheet,
                ),
              ),
            TextButton(
              key: const Key('finishWorkout'),
              onPressed: _doneCount == 0 ? null : _finish,
              child: const Text('Finish'),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: _totalCount == 0 ? 0 : _doneCount / _totalCount),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 48),
          children: [for (var bi = 0; bi < _blocks.length; bi++) _exerciseCard(bi, _blocks[bi])],
        ),
      ),
    );
  }

  void _restSheet() => showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rest', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Up next: ${_nextUp() ?? '–'}', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(onPressed: () => _adjustRest(-15), child: const Text('−15 s')),
                  const SizedBox(width: 8),
                  OutlinedButton(onPressed: () => _adjustRest(30), child: const Text('+30 s')),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      _skipRest();
                      Navigator.pop(ctx);
                    },
                    child: const Text('Skip rest'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _exerciseCard(int bi, _ExerciseBlock b) {
    final t = Theme.of(context);
    final head = t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w800);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.exercise.name, style: t.textTheme.titleMedium),
                      Text(
                        '${b.exercise.muscleGroup} · rest ${b.item.restSeconds ~/ 60}:${(b.item.restSeconds % 60).toString().padLeft(2, '0')}',
                        style: t.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TechniqueButton(exercise: b.exercise),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                SizedBox(width: 36, child: Text('SET', style: head)),
                Expanded(flex: 3, child: Text('PREVIOUS', style: head)),
                Expanded(
                  flex: 2,
                  child: Text('KG', style: head, textAlign: TextAlign.center),
                ),
                Expanded(
                  flex: 2,
                  child: Text(b.timed ? 'SEC' : 'REPS', style: head, textAlign: TextAlign.center),
                ),
                const SizedBox(width: 48),
              ],
            ),
            for (var i = 0; i < b.rows.length; i++) _setRow(bi, b, i),
            Row(
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add set'),
                  onPressed: () => setState(() {
                    final last = b.rows.last;
                    b.rows.add(_SetRow(kg: last.kg.text, reps: last.reps.text));
                  }),
                ),
                if (b.rows.length > 1 && !b.rows.last.done)
                  TextButton.icon(
                    icon: const Icon(Icons.remove),
                    label: const Text('Remove set'),
                    onPressed: () => setState(() => b.rows.removeLast().dispose()),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _setRow(int bi, _ExerciseBlock b, int i) {
    final t = Theme.of(context);
    final r = b.rows[i];
    final prev = i < b.previous.length ? b.previous[i] : null;
    final prevText = prev == null
        ? '–'
        : b.timed
        ? '${prev.durationSeconds}s'
        : '${prev.weightKg == null ? '' : '${_num(prev.weightKg)} kg × '}${prev.reps}';
    InputDecoration deco(String hint) => InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: r.done ? Colors.transparent : t.colorScheme.surfaceContainerHighest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(vertical: 10),
    );
    final doneColor = t.colorScheme.secondary;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: r.done ? doneColor.withValues(alpha: 0.14) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text('${i + 1}', style: t.textTheme.titleSmall, textAlign: TextAlign.center),
          ),
          Expanded(flex: 3, child: Text(prevText, style: t.textTheme.bodySmall)),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: TextField(
                key: Key('kg_${bi}_$i'),
                controller: r.kg,
                enabled: !r.done,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: deco(b.bodyweight || b.timed ? 'BW' : 'kg'),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: TextField(
                key: Key('reps_${bi}_$i'),
                controller: r.reps,
                enabled: !r.done,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: deco(b.timed ? 's' : 'reps'),
              ),
            ),
          ),
          IconButton(
            key: Key('done_${bi}_$i'),
            tooltip: r.done ? 'Undo set' : 'Complete set',
            icon: Icon(r.done ? Icons.check_circle : Icons.check_circle_outline),
            color: r.done ? doneColor : null,
            onPressed: () => _toggleSet(b, r),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.log,
    required this.records,
    required this.routine,
    required this.updateRoutine,
    required this.onUpdateRoutine,
    required this.onDone,
  });

  final WorkoutLog log;
  final List<PersonalRecord> records;
  final WorkoutRoutine routine;
  final bool updateRoutine;
  final ValueChanged<bool> onUpdateRoutine;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final volume = log.sets.fold<double>(0, (a, s) => a + s.volume);
    Widget stat(String v, String l) => Column(
      children: [
        Text(v, style: t.textTheme.headlineSmall),
        Text(l, style: t.textTheme.labelMedium),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: Text(routine.name), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.emoji_events, size: 72, color: AppColors.yellow),
          const SizedBox(height: 8),
          Text('Workout complete!', textAlign: TextAlign.center, style: t.textTheme.headlineMedium),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              stat('${log.durationMinutes}', 'minutes'),
              stat('${log.sets.length}', 'sets'),
              stat('${volume.round()}', 'kg volume'),
            ],
          ),
          if (records.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Personal records 🏆', style: t.textTheme.titleMedium),
            for (final r in records)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.star, color: AppColors.yellow),
                title: Text(exerciseById(r.exerciseId).name),
                subtitle: Text(r.message),
              ),
          ],
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: updateRoutine,
            onChanged: onUpdateRoutine,
            title: const Text('Update the routine with today\'s sets, reps and weights'),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onDone, child: const Text('Done')),
        ],
      ),
    );
  }
}
