import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/workout.dart';
import '../../services/notification_service.dart';
import '../../services/records.dart';
import '../../theme.dart';
import '../../widgets/technique_button.dart';
import 'exercise_library_screen.dart';
import 'gym_sheets.dart';
import 'hold_timer.dart';

/// One set. The fields start empty and show last time's numbers as grey
/// suggestions: tap and type to change them, or tick to accept them.
class _SetRow {
  _SetRow({this.kgHint = '', this.repsHint = ''});
  final TextEditingController kg = TextEditingController();
  final TextEditingController reps = TextEditingController(); // seconds for timed exercises
  String kgHint;
  String repsHint;
  bool done = false;

  String get kgValue => kg.text.trim().isEmpty ? kgHint : kg.text.trim();
  String get repsValue => reps.text.trim().isEmpty ? repsHint : reps.text.trim();

  void dispose() {
    kg.dispose();
    reps.dispose();
  }
}

class _ExerciseBlock {
  _ExerciseBlock(this.item, this.exercise, this.rows, {this.fromRoutine = true, this.insteadOf});
  final RoutineExercise item;
  final Exercise exercise;
  final List<_SetRow> rows;

  /// The same exercise last time in this workout (and, for machines and
  /// cables, at this gym).
  List<SetLog> previous = const [];

  /// Done elsewhere only: what to know about it, see [elsewhereText].
  String? elsewhere;

  /// Part of the routine, not added during this workout.
  final bool fromRoutine;

  /// Removed during this workout: hidden, not saved, and (if it is part of
  /// the routine) left in the routine as it was.
  bool removed = false;

  /// Taken out of the routine itself, for good.
  bool gone = false;

  /// The exercise this one stands in for today (other equipment).
  final _ExerciseBlock? insteadOf;

  /// ... and from now on.
  bool keepSwap = false;

  bool get timed => item.isTimed(exercise);
  bool get bodyweight => exercise.equipment.toLowerCase().contains('bodyweight');

  /// Core work is often done without extra weight, so kg is optional.
  bool get core => exercise.muscleGroup.toLowerCase() == 'core';
  bool get weightOptional => timed || bodyweight || core;
}

/// 1:05:09 or 42:17.
String formatDuration(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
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
  late Gym _gym = ref.read(currentGymProvider);
  final _startedAt = clock.now();
  final _records = <PersonalRecord>[];
  Timer? _clock;
  DateTime? _restEndsAt;
  int? _lastBeep;
  DateTime? _goUntil;
  WorkoutLog? _finished;
  bool _updateRoutine = true;

  @override
  void initState() {
    super.initState();
    _blocks = [for (final item in widget.routine.exercises) _block(item)];
    NotificationService.instance.requestPermission();
    // Keeps the workout clock and the rest countdown moving.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// The exercises still in this workout.
  List<_ExerciseBlock> get _active => [
    for (final b in _blocks)
      if (!b.removed) b,
  ];

  _ExerciseBlock _block(RoutineExercise item, {bool fromRoutine = true, _ExerciseBlock? insteadOf}) {
    final b = _ExerciseBlock(
      item,
      exerciseById(item.exerciseId),
      [for (var i = 0; i < item.sets; i++) _SetRow()],
      fromRoutine: fromRoutine,
      insteadOf: insteadOf,
    );
    _suggest(b);
    return b;
  }

  /// Fills in "previous" and suggests last time's weight and reps, set by
  /// set, from this same workout. Never done here before: the plan.
  void _suggest(_ExerciseBlock b) {
    final logs = ref.read(workoutLogsProvider);
    final id = b.exercise.id;
    final here = comparableLogs(id, logs, routineId: widget.routine.id, gymId: _gym.id);
    b.previous = [
      for (final s in lastPerformance(id, here))
        if ((s.durationSeconds != null) == b.timed) s,
    ];
    b.elsewhere = b.previous.isEmpty ? elsewhereText(id, logs, routineId: widget.routine.id, gym: _gym) : null;
    for (var i = 0; i < b.rows.length; i++) {
      final (kg, reps) = _hintFor(b, i);
      b.rows[i]
        ..kgHint = kg
        ..repsHint = reps;
    }
  }

  (String kg, String reps) _hintFor(_ExerciseBlock b, int i) {
    final item = b.item;
    // More sets than last time: the extra ones start from its last set.
    final last = b.previous.isEmpty ? null : b.previous[i < b.previous.length ? i : b.previous.length - 1];
    final kg = last == null ? (b.elsewhere == null ? item.weightKg : null) : last.weightKg ?? item.weightKg;
    return (
      _num(kg),
      b.timed ? '${last?.durationSeconds ?? item.durationSeconds ?? 45}' : '${last?.reps ?? item.reps ?? 10}',
    );
  }

  Future<void> _changeGym() async {
    final gym = await pickGym(context);
    if (!mounted) return;
    // Closed without choosing: the gym may have been renamed or removed.
    final same = ref.read(gymsProvider).where((g) => g.id == _gym.id);
    final Gym now = gym ?? (same.isEmpty ? ref.read(currentGymProvider) : same.first);
    ref.read(currentGymProvider.notifier).set(now);
    setState(() {
      _gym = now;
      _blocks.forEach(_suggest);
    });
  }

  Future<void> _editNote(_ExerciseBlock b) async {
    final notes = ref.read(exerciseNotesProvider.notifier);
    final text = await askExerciseNote(context, b.exercise, _gym, notes.of(_gym.id, b.exercise.id));
    if (text == null || !mounted) return;
    notes.set(_gym.id, b.exercise.id, text);
    setState(() {});
  }

  bool get _routineSaved => ref.read(routinesProvider).any((r) => r.id == widget.routine.id);

  /// Changes the saved routine straight away: [b]'s exercise is replaced, or
  /// taken out if [by] is null.
  void _editRoutine(_ExerciseBlock b, {RoutineExercise? by}) {
    final saved = ref.read(routinesProvider).where((r) => r.id == widget.routine.id).firstOrNull;
    if (saved == null) return;
    final i = saved.exercises.indexWhere((e) => e.exerciseId == b.item.exerciseId);
    if (i < 0) return;
    final exercises = [...saved.exercises];
    by == null ? exercises.removeAt(i) : exercises[i] = by;
    ref.read(routinesProvider.notifier).upsert(WorkoutRoutine(id: saved.id, name: saved.name, exercises: exercises));
  }

  /// Another exercise instead of [b], e.g. because this gym has no such
  /// machine: today, or from now on.
  Future<void> _swap(_ExerciseBlock b) async {
    if (b.rows.any((r) => r.done)) {
      _say('Undo the completed sets of ${b.exercise.name} first, or add the other exercise below');
      return;
    }
    final logs = ref.read(workoutLogsProvider);
    final ex = await pickAlternative(
      context,
      b.exercise,
      (id) => lastPerformance(id, comparableLogs(id, logs, routineId: widget.routine.id, gymId: _gym.id)),
    );
    if (ex == null || !mounted || ex.id == b.exercise.id) return;
    final item = RoutineExercise(
      exerciseId: ex.id,
      sets: b.rows.length,
      reps: ex.timed ? null : b.item.reps ?? 10,
      durationSeconds: ex.timed ? b.item.durationSeconds ?? 45 : null,
      restSeconds: b.item.restSeconds,
    );
    // Swapping a swap: both stand in for the routine's exercise.
    final original = b.insteadOf ?? (b.fromRoutine ? b : null);
    final block = _block(item, fromRoutine: false, insteadOf: original);
    setState(() {
      b.removed = true;
      _blocks.insert(_blocks.indexOf(b) + 1, block);
    });
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Text('${ex.name} today instead of ${b.exercise.name}'),
        action: original == null || original.gone || !_routineSaved
            ? null
            : SnackBarAction(
                label: 'Always',
                onPressed: () {
                  if (!mounted) return;
                  _editRoutine(original, by: item);
                  original.gone = true;
                  block.keepSwap = true;
                  _say('${ex.name} is now part of ${widget.routine.name}');
                },
              ),
      ),
    );
  }

  /// Times the next open set of a hold; stopping completes the set.
  Future<void> _timeHold(_ExerciseBlock b, _SetRow r) async {
    FocusScope.of(context).unfocus();
    final i = b.rows.indexOf(r);
    final seconds = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => HoldTimerScreen(
          title: '${b.exercise.name} · set ${i + 1}',
          target: int.tryParse(r.repsValue) ?? b.item.durationSeconds ?? 45,
          sides: oneSidedHolds.contains(b.exercise.id) ? 2 : 1,
          best: i < b.previous.length ? b.previous[i].durationSeconds : null,
        ),
      ),
    );
    if (seconds == null || !mounted) return;
    r.reps.text = '$seconds';
    await _toggleSet(b, r);
  }

  /// Adds an exercise in the middle of the workout.
  Future<void> _addExercise() async {
    final ex = await Navigator.of(context)
        .push<Exercise>(MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen(pickMode: true)));
    if (ex == null || !mounted) return;
    final last = lastPerformance(ex.id, ref.read(workoutLogsProvider));
    final item = ex.timed
        ? RoutineExercise(exerciseId: ex.id, sets: 3, reps: null, durationSeconds: 45)
        : RoutineExercise(
            exerciseId: ex.id,
            sets: last.isEmpty ? 3 : last.length,
            reps: last.isEmpty ? 10 : last.first.reps,
            weightKg: last.isEmpty ? null : last.first.weightKg,
          );
    setState(() => _blocks.add(_block(item, fromRoutine: false)));
    _say('${ex.name} added at the end');
  }

  /// Takes an exercise out of today's workout, with its sets, or out of the
  /// routine for good.
  Future<void> _removeExercise(_ExerciseBlock b) async {
    final done = b.rows.where((r) => r.done).length;
    final permanent = b.fromRoutine && _routineSaved;
    if (done > 0 || permanent) {
      final answer = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Remove ${b.exercise.name}?'),
          content: Text(
            [
              if (done > 0) 'The $done completed ${done == 1 ? 'set' : 'sets'} of this exercise will not be saved.',
              if (permanent) 'Only today, or from ${widget.routine.name} for good? Past workouts stay in your history.',
            ].join('\n\n'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            if (permanent)
              TextButton(
                key: const Key('removeForGood'),
                onPressed: () => Navigator.pop(ctx, 'always'),
                child: const Text('Permanently'),
              ),
            FilledButton(
              key: const Key('confirmRemoveExercise'),
              onPressed: () => Navigator.pop(ctx, 'today'),
              child: Text(permanent ? 'Only today' : 'Remove'),
            ),
          ],
        ),
      );
      if (answer == null || !mounted) return;
      if (answer == 'always') {
        _editRoutine(b);
        b.gone = true;
      }
    }
    setState(() => b.removed = true);
    if (_restEndsAt != null) {
      final next = _nextUp();
      if (next == null) {
        _skipRest();
      } else {
        NotificationService.instance.scheduleRestOver(after: _remaining, nextUp: next);
      }
    }
    _say(
      b.gone
          ? '${b.exercise.name} removed from ${widget.routine.name}'
          : b.fromRoutine
          ? '${b.exercise.name} removed from today\'s workout'
          : '${b.exercise.name} removed',
    );
  }

  void _tick() {
    if (!mounted) return;
    final r = _remaining;
    if (_restEndsAt != null) {
      final s = (r.inMilliseconds / 1000).ceil();
      if (s <= 3 && s > 0 && s != _lastBeep) {
        _lastBeep = s;
        HapticFeedback.mediumImpact();
        SystemSound.play(SystemSoundType.click);
      }
      if (r == Duration.zero) {
        _restEndsAt = null;
        _lastBeep = null;
        _goUntil = clock.now().add(const Duration(milliseconds: 1200));
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.alert);
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _clock?.cancel();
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
    final d = end.difference(clock.now());
    return d.isNegative ? Duration.zero : d;
  }

  int get _doneCount => _active.fold(0, (a, b) => a + b.rows.where((r) => r.done).length);
  int get _totalCount => _active.fold(0, (a, b) => a + b.rows.length);

  SetLog? _toLog(_ExerciseBlock b, _SetRow r) {
    final kg = double.tryParse(r.kgValue.replaceAll(',', '.'));
    final n = int.tryParse(r.repsValue);
    if (n == null || n <= 0) return null;
    return b.timed
        ? SetLog(exerciseId: b.exercise.id, reps: 1, durationSeconds: n, weightKg: kg)
        : SetLog(exerciseId: b.exercise.id, reps: n, weightKg: kg);
  }

  String? _nextUp() {
    for (final b in _active) {
      final i = b.rows.indexWhere((r) => !r.done);
      if (i >= 0) {
        final r = b.rows[i];
        final what = b.timed
            ? '${r.repsValue}s'
            : '${r.repsValue} reps${r.kgValue.isEmpty ? '' : ' @ ${r.kgValue} kg'}';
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
    if (!b.weightOptional && log.weightKg == null) {
      _say('Enter your working weight (kg) first');
      return;
    }
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();

    // Records: compare with this workout's earlier sessions (machines and
    // cables: at this gym) plus sets already done today.
    final history = [
      for (final l in comparableLogs(
        b.exercise.id,
        ref.read(workoutLogsProvider),
        routineId: widget.routine.id,
        gymId: _gym.id,
      ))
        ...l.sets,
      for (final other in _active)
        for (final row in other.rows)
          if (row.done) ?_toLog(other, row),
    ];
    final record = checkRecord(log, history);
    setState(() {
      // Accepted suggestions become the set's numbers.
      if (r.kg.text.trim().isEmpty) r.kg.text = r.kgHint;
      if (r.reps.text.trim().isEmpty) r.reps.text = r.repsHint;
      r.done = true;
    });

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
    _restEndsAt = clock.now().add(Duration(seconds: seconds));
    _lastBeep = null;
    NotificationService.instance.scheduleRestOver(
      after: Duration(seconds: seconds),
      nextUp: nextUp,
    );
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
    NotificationService.instance.cancelRest();
    setState(() {
      _restEndsAt = null;
      _lastBeep = null;
    });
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
      for (final b in _active)
        for (final r in b.rows)
          if (r.done) ?_toLog(b, r),
    ];
    _skipRest();
    _clock?.cancel();
    final took = clock.now().difference(_startedAt);
    final log = WorkoutLog(
      id: newId('log'),
      routineId: widget.routine.id,
      routineName: widget.routine.name,
      date: clock.now(),
      sets: sets,
      durationMinutes: took.inMinutes,
      durationSeconds: took.inSeconds,
      gymId: _gym.id,
      gymName: _gym.name,
      swaps: {
        for (final b in _active)
          if (b.insteadOf case final o?) b.exercise.id: o.exercise.id,
      },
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
          // An exercise skipped today stays in the routine as it was.
          for (final b in _blocks)
            if (b.removed && !b.gone && (b.fromRoutine || b.keepSwap))
              b.item
            else if (!b.removed && (b.insteadOf == null || b.keepSwap))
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
    final countdown = resting && r.inMilliseconds <= 3000 ? (r.inMilliseconds / 1000).ceil() : null;
    final go = _goUntil != null && clock.now().isBefore(_goUntil!);

    return PopScope(
      canPop: _doneCount == 0,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave() && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.routine.name, overflow: TextOverflow.ellipsis),
              Text(
                '⏱ ${formatDuration(clock.now().difference(_startedAt))}',
                key: const Key('workoutClock'),
                style: t.textTheme.labelMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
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
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 48),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: ActionChip(
                    key: const Key('gymChip'),
                    avatar: const Icon(Icons.place_outlined, size: 18),
                    label: Text(_gym.name),
                    onPressed: _changeGym,
                  ),
                ),
                if (_active.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Add your first exercise to start.', textAlign: TextAlign.center),
                  ),
                for (var bi = 0; bi < _blocks.length; bi++)
                  if (!_blocks[bi].removed) _exerciseCard(bi, _blocks[bi]),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const Key('addExerciseLive'),
                  icon: const Icon(Icons.add),
                  label: const Text('Add exercise'),
                  onPressed: _addExercise,
                ),
              ],
            ),
            if (countdown != null || go)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.45),
                    child: Center(
                      child: Text(
                        go ? 'GO!' : '$countdown',
                        key: const Key('restCountdownBig'),
                        style: t.textTheme.displayLarge?.copyWith(
                          fontSize: 140,
                          fontWeight: FontWeight.w900,
                          color: go ? t.colorScheme.secondary : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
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
    final note = ref.watch(exerciseNotesProvider.notifier).of(_gym.id, b.exercise.id);
    final open = b.rows.where((r) => !r.done).firstOrNull;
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
                      if (b.insteadOf case final o?)
                        Text('Instead of ${o.exercise.name}', style: t.textTheme.labelSmall),
                      Text(
                        '${b.exercise.muscleGroup} · rest ${b.item.restSeconds ~/ 60}:${(b.item.restSeconds % 60).toString().padLeft(2, '0')}',
                        style: t.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TechniqueButton(exercise: b.exercise),
                IconButton(
                  key: Key('removeExercise_$bi'),
                  tooltip: 'Remove exercise',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeExercise(b),
                ),
              ],
            ),
            if (note.isNotEmpty)
              InkWell(
                onTap: () => _editNote(b),
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, right: 8),
                  child: Text('📝 $note', style: t.textTheme.bodySmall),
                ),
              ),
            if (b.elsewhere case final text?)
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 8),
                child: Text(
                  text,
                  key: Key('elsewhere_$bi'),
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.primary),
                ),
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
            if (b.timed && open != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, right: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    key: Key('holdTimer_$bi'),
                    icon: const Icon(Icons.timer_outlined),
                    label: Text('Time set ${b.rows.indexOf(open) + 1}'),
                    onPressed: () => _timeHold(b, open),
                  ),
                ),
              ),
            Row(
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add set'),
                  onPressed: () => setState(() {
                    final last = b.rows.last;
                    // Last time's set with this number, else like the one above.
                    final (kg, reps) = b.rows.length < b.previous.length
                        ? _hintFor(b, b.rows.length)
                        : (last.kgValue, last.repsValue);
                    b.rows.add(_SetRow(kgHint: kg, repsHint: reps));
                  }),
                ),
                if (b.rows.length > 1 && !b.rows.last.done)
                  IconButton(
                    tooltip: 'Remove the last set',
                    icon: const Icon(Icons.remove),
                    onPressed: () => setState(() => b.rows.removeLast().dispose()),
                  ),
                const Spacer(),
                IconButton(
                  key: Key('swapExercise_$bi'),
                  tooltip: 'Swap for another exercise',
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => _swap(b),
                ),
                IconButton(
                  key: Key('noteExercise_$bi'),
                  tooltip: 'Note for this gym',
                  icon: const Icon(Icons.edit_note),
                  onPressed: () => _editNote(b),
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
      hintStyle: TextStyle(color: t.colorScheme.onSurfaceVariant.withValues(alpha: 0.6)),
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
                decoration: deco(r.kgHint.isNotEmpty ? r.kgHint : (b.weightOptional ? 'BW' : 'kg')),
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
                decoration: deco(r.repsHint.isNotEmpty ? r.repsHint : (b.timed ? 's' : 'reps')),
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
              stat(formatDuration(Duration(seconds: log.durationSeconds ?? log.durationMinutes * 60)), 'total time'),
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
