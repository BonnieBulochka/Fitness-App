import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Holds done once per side.
const oneSidedHolds = {'ex_copenhagen', 'ex_side_plank'};

/// Keeps the screen on during a hold (nobody can touch the phone in a plank).
Future<void> _keepScreenOn(bool on) async {
  try {
    await const MethodChannel('befit/screen').invokeMethod<void>('keepOn', on);
  } catch (_) {
    // Not available on this platform: the time still counts right.
  }
}

enum _Phase { ready, hold, switchSides }

/// Stopwatch for planks and other holds: a short "get ready", then it counts
/// up, signals the target and goes on until the user stops. Pops with the
/// seconds held (the shorter side when done on both), or null if cancelled.
class HoldTimerScreen extends StatefulWidget {
  const HoldTimerScreen({super.key, required this.title, required this.target, this.sides = 1, this.best});

  final String title;
  final int target;
  final int sides;

  /// Last time's hold, shown as the one to beat.
  final int? best;

  static const getReady = 5;

  @override
  State<HoldTimerScreen> createState() => _HoldTimerScreenState();
}

class _HoldTimerScreenState extends State<HoldTimerScreen> {
  late final Timer _ticker;
  var _phase = _Phase.ready;
  var _from = clock.now();
  var _signalled = 0;
  final _held = <int>[];

  @override
  void initState() {
    super.initState();
    _keepScreenOn(true);
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker.cancel();
    _keepScreenOn(false);
    super.dispose();
  }

  Duration get _elapsed => clock.now().difference(_from);

  void _tick() {
    if (!mounted) return;
    final s = _elapsed.inSeconds;
    switch (_phase) {
      case _Phase.ready:
        if (s >= HoldTimerScreen.getReady) {
          _start();
          return;
        }
        if (s != _signalled) {
          _signalled = s;
          SystemSound.play(SystemSoundType.click);
        }
      case _Phase.hold:
        if (s >= widget.target && _signalled < widget.target) {
          _signalled = widget.target;
          HapticFeedback.heavyImpact();
          SystemSound.play(SystemSoundType.alert);
        }
      case _Phase.switchSides:
        break;
    }
    setState(() {});
  }

  void _start() {
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    setState(() {
      _phase = _Phase.hold;
      _from = clock.now();
      _signalled = 0;
    });
  }

  void _getReady() => setState(() {
    _phase = _Phase.ready;
    _from = clock.now();
    _signalled = 0;
  });

  void _stop() {
    HapticFeedback.mediumImpact();
    _held.add(max(1, _elapsed.inSeconds));
    if (_held.length < widget.sides) {
      setState(() => _phase = _Phase.switchSides);
    } else {
      _finish();
    }
  }

  void _finish() => Navigator.of(context).pop(_held.reduce(min));

  static String _mmss(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = _elapsed.inSeconds;
    final reached = _phase == _Phase.hold && s >= widget.target;
    final side = _held.length + 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              if (widget.sides > 1 && _phase != _Phase.switchSides)
                Text('Side $side of ${widget.sides}', style: t.textTheme.titleMedium),
              Text(
                switch (_phase) {
                  _Phase.ready => 'Get into position',
                  _Phase.hold => reached ? 'Target reached – keep going if you can!' : 'Hold',
                  _Phase.switchSides => 'First side: ${_held.first} s. Now switch sides.',
                },
                style: t.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (_phase != _Phase.switchSides)
                SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          strokeWidth: 12,
                          color: reached ? t.colorScheme.secondary : t.colorScheme.primary,
                          backgroundColor: t.colorScheme.surfaceContainerHighest,
                          value: _phase == _Phase.ready
                              ? 0
                              : (_elapsed.inMilliseconds / (widget.target * 1000)).clamp(0, 1).toDouble(),
                        ),
                      ),
                      Text(
                        _phase == _Phase.ready ? '${max(1, HoldTimerScreen.getReady - s)}' : _mmss(s),
                        key: const Key('holdTime'),
                        style: t.textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Target ${widget.target} s${widget.best == null ? '' : ' · last time ${widget.best} s'}',
                style: t.textTheme.bodyMedium,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 72,
                child: FilledButton(
                  key: const Key('holdMain'),
                  onPressed: switch (_phase) {
                    _Phase.ready => _start,
                    _Phase.hold => _stop,
                    _Phase.switchSides => _getReady,
                  },
                  child: Text(switch (_phase) {
                    _Phase.ready => 'Start now',
                    _Phase.hold => 'Stop',
                    _Phase.switchSides => 'Start the other side',
                  }, style: t.textTheme.titleLarge?.copyWith(color: t.colorScheme.onPrimary)),
                ),
              ),
              if (_phase == _Phase.switchSides)
                TextButton(key: const Key('holdOneSide'), onPressed: _finish, child: const Text('Save with one side')),
            ],
          ),
        ),
      ),
    );
  }
}
