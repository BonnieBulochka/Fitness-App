import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'health_service.dart';

class HealthLink {
  const HealthLink({this.connected = false, this.lastRun, this.seen = const {}});
  final bool connected;
  final DateTime? lastRun;

  /// Watch workouts already imported (or deleted by the user): never again.
  final Set<String> seen;
}

/// Once the user allows Apple Health / Health Connect, steps and watch
/// cardio workouts are imported by themselves: when the app opens, when it
/// comes back to the front, and every 15 minutes while it is open.
class HealthSyncNotifier extends Notifier<HealthLink> {
  static const key = 'health_link';
  static const every = Duration(minutes: 15);
  Timer? _timer;
  bool _running = false;

  @override
  HealthLink build() {
    final j = ref.read(localStoreProvider).readObject(key);
    final link = j == null
        ? const HealthLink()
        : HealthLink(
            connected: j['connected'] as bool? ?? false,
            lastRun: j['lastRun'] == null ? null : DateTime.parse(j['lastRun'] as String),
            seen: {...(j['seen'] as List? ?? const []).cast<String>()},
          );
    final life = AppLifecycleListener(onResume: run);
    ref.onDispose(() {
      _timer?.cancel();
      life.dispose();
    });
    if (link.connected) _startTimer();
    return link;
  }

  void _save(HealthLink l) {
    state = l;
    ref.read(localStoreProvider).writeObject(key, {
      'connected': l.connected,
      'lastRun': l.lastRun?.toIso8601String(),
      'seen': l.seen.toList(),
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(every, (_) => run());
  }

  /// Asks for access the first time only, remembers it and imports straight
  /// away. Once connected nothing is asked (or logged as a consent) again.
  Future<bool> connect({String source = 'health connection'}) async {
    if (state.connected) {
      await run();
      return true;
    }
    final ok = await HealthService.instance.connect();
    if (!ok) return false;
    ref.read(accountProvider.notifier).setHealthConnection(true, source: source);
    _save(HealthLink(connected: true, lastRun: state.lastRun, seen: state.seen));
    _startTimer();
    await run();
    return true;
  }

  /// Stops importing. With [withdraw] the consent is withdrawn too (and
  /// logged), and the permission is given back where the platform allows.
  Future<void> disconnect({bool withdraw = false, String source = 'settings – privacy'}) async {
    _timer?.cancel();
    _save(HealthLink(seen: state.seen));
    if (withdraw) {
      ref.read(accountProvider.notifier).setHealthConnection(false, source: source);
      await HealthService.instance.revoke();
    }
  }

  /// Imports steps for yesterday and today and new watch cardio from the
  /// last 7 days. Silent: errors are ignored and retried next time.
  Future<int> run() async {
    if (!state.connected || _running || !ref.read(accountProvider).hasDataConsent) return 0;
    _running = true;
    var added = 0;
    try {
      final now = DateTime.now();
      final steps = ref.read(stepsProvider.notifier);
      for (final day in [now.subtract(const Duration(days: 1)), now]) {
        final n = await HealthService.instance.stepsOn(day);
        if (n > steps.of(day)) steps.set(day, n);
      }
      final found = await HealthService.instance.cardioSince(now.subtract(const Duration(days: 7)));
      final cardio = ref.read(cardioProvider.notifier);
      final known = {...ref.read(cardioProvider).map((c) => c.id), ...state.seen};
      final weight = ref.read(bodyWeightProvider);
      for (final c in found) {
        if (known.contains(c.id)) continue;
        cardio.upsert(c.withKcalEstimate(weight));
        added++;
      }
      _save(HealthLink(connected: true, lastRun: now, seen: {...state.seen, ...found.map((c) => c.id)}));
    } catch (_) {
      // Not allowed any more, or no data source: try again later.
    } finally {
      _running = false;
    }
    return added;
  }
}

final healthSyncProvider = NotifierProvider<HealthSyncNotifier, HealthLink>(HealthSyncNotifier.new);
