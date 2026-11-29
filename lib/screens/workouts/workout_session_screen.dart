import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../models/workout.dart';
import '../../services/notification_service.dart';

/// Steps through every set of a routine. Completing a set starts the rest
/// timer (2 min by default) and schedules a banner notification for when it
/// ends, so the user is reminded even with the phone locked.
class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key, required this.routine});

  final WorkoutRoutine routine;

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  int _exercise = 0;
  int _set = 1;
  Timer? _timer;
  DateTime? _restEndsAt;
  bool _finished = false;

  RoutineExercise get _current => widget.routine.exercises[_exercise];

  @override
  void initState() {
    super.initState();
    NotificationService.instance.requestPermission();
  }

  @override
  void dispose() {
    _timer?.cancel();
    NotificationService.instance.cancelRest();
    super.dispose();
  }

  Duration get _remaining {
    final end = _restEndsAt;
    if (end == null) return Duration.zero;
    final d = end.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  String _describe(int exercise, int set) {
    final item = widget.routine.exercises[exercise];
    final name = exerciseById(item.exerciseId).name;
    final what = item.durationSeconds != null ? '${item.durationSeconds}s' : '${item.reps} reps';
    return '$name – set $set of ${item.sets}, $what';
  }

  void _completeSet() {
    final rest = _current.restSeconds;
    // Advance pointer to the next set.
    if (_set < _current.sets) {
      _set++;
    } else if (_exercise < widget.routine.exercises.length - 1) {
      _exercise++;
      _set = 1;
    } else {
      setState(() => _finished = true);
      return;
    }
    if (rest <= 0) {
      setState(() {});
      return;
    }
    _restEndsAt = DateTime.now().add(Duration(seconds: rest));
    NotificationService.instance.scheduleRestOver(
      after: Duration(seconds: rest),
      nextUp: _describe(_exercise, _set),
    );
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining == Duration.zero) {
        t.cancel();
        _restEndsAt = null;
      }
      if (mounted) setState(() {});
    });
    setState(() {});
  }

  void _skipRest() {
    _timer?.cancel();
    NotificationService.instance.cancelRest();
    setState(() => _restEndsAt = null);
  }

  void _addRest(int seconds) {
    if (_restEndsAt == null) return;
    _restEndsAt = _restEndsAt!.add(Duration(seconds: seconds));
    NotificationService.instance.scheduleRestOver(after: _remaining, nextUp: _describe(_exercise, _set));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.routine.name)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events, size: 72),
              const SizedBox(height: 12),
              Text('Workout complete!', style: t.textTheme.headlineSmall),
              const SizedBox(height: 24),
              FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
            ],
          ),
        ),
      );
    }

    final resting = _restEndsAt != null;
    final ex = exerciseById(_current.exerciseId);
    final r = _remaining;
    final mmss = '${r.inMinutes}:${(r.inSeconds % 60).toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: Text(widget.routine.name)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_exercise + (_set - 1) / _current.sets) / widget.routine.exercises.length,
            ),
            const Spacer(),
            if (resting) ...[
              Text('Rest', textAlign: TextAlign.center, style: t.textTheme.titleLarge),
              Text(
                mmss,
                key: const Key('restCountdown'),
                textAlign: TextAlign.center,
                style: t.textTheme.displayLarge,
              ),
              const SizedBox(height: 8),
              Text('Up next: ${_describe(_exercise, _set)}', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(onPressed: () => _addRest(30), child: const Text('+30 s')),
                  const SizedBox(width: 12),
                  FilledButton(onPressed: _skipRest, child: const Text('Skip rest')),
                ],
              ),
            ] else ...[
              Text(ex.name, textAlign: TextAlign.center, style: t.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Set $_set of ${_current.sets}',
                textAlign: TextAlign.center,
                style: t.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _current.durationSeconds != null
                    ? '${_current.durationSeconds} seconds'
                    : '${_current.reps} reps${_current.weightKg != null ? ' @ ${_current.weightKg} kg' : ''}',
                textAlign: TextAlign.center,
                style: t.textTheme.displaySmall,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                key: const Key('completeSet'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                icon: const Icon(Icons.check),
                label: const Text('Set done'),
                onPressed: _completeSet,
              ),
            ],
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
