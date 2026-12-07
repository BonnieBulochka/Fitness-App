import 'dart:io';

import 'package:health/health.dart';

import '../models/workout.dart';

class ActivitySummary {
  final double avgActiveKcal;
  final int avgSteps;
  final int days;
  const ActivitySummary({required this.avgActiveKcal, required this.avgSteps, required this.days});
}

/// Reads activity written by Apple Watch, Wear OS, Garmin, Fitbit, Samsung etc.
/// via Apple Health (iOS) or Health Connect (Android).
class HealthService {
  HealthService._();
  static final instance = HealthService._();

  final _health = Health();
  static const _types = [HealthDataType.ACTIVE_ENERGY_BURNED, HealthDataType.STEPS, HealthDataType.WORKOUT];

  /// Health Connect keeps a workout's distance and calories as separate
  /// records, readable only with their own permissions. Apple Health puts
  /// them on the workout itself.
  static const _androidWorkoutTotals = [HealthDataType.DISTANCE_DELTA, HealthDataType.TOTAL_CALORIES_BURNED];

  static List<HealthDataType> get _requested => Platform.isAndroid ? [..._types, ..._androidWorkoutTotals] : _types;

  Future<bool> connect() async {
    await _health.configure();
    if (Platform.isAndroid) {
      final status = await _health.getHealthConnectSdkStatus();
      if (status == HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
        await _health.installHealthConnect();
        return false;
      }
      if (status != HealthConnectSdkStatus.sdkAvailable) return false;
    }
    return _health.requestAuthorization(_requested);
  }

  /// Gives the permission back where the platform allows it (Health
  /// Connect). On iPhone only the user can, in the Health app.
  Future<void> revoke() async {
    try {
      await _health.revokePermissions();
    } catch (_) {}
  }

  Future<ActivitySummary> lastDays(int days) async {
    await _health.configure();
    final end = DateTime.now();
    final start = DateTime(end.year, end.month, end.day).subtract(Duration(days: days - 1));
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.ACTIVE_ENERGY_BURNED],
      startTime: start,
      endTime: end,
    );
    final kcal = _health
        .removeDuplicates(points)
        .map((p) => p.value)
        .whereType<NumericHealthValue>()
        .fold<double>(0, (sum, v) => sum + v.numericValue.toDouble());
    final steps = await _health.getTotalStepsInInterval(start, end);
    return ActivitySummary(avgActiveKcal: kcal / days, avgSteps: steps ~/ days, days: days);
  }

  /// Steps on [day] (midnight to midnight, or to now for today).
  Future<int> stepsOn(DateTime day) async {
    await _health.configure();
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    final now = DateTime.now();
    return await _health.getTotalStepsInInterval(start, end.isAfter(now) ? now : end);
  }

  /// Cardio workouts recorded by the watch since [since], ready to import.
  Future<List<CardioSession>> cardioSince(DateTime since) async {
    await _health.configure();
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.WORKOUT],
      startTime: since,
      endTime: DateTime.now(),
    );
    final out = <CardioSession>[];
    for (final p in _health.removeDuplicates(points)) {
      final v = p.value;
      if (v is! WorkoutHealthValue) continue;
      final type = _cardioType(v.workoutActivityType);
      if (type == null) continue; // strength etc. are logged in the app
      final minutes = p.dateTo.difference(p.dateFrom).inMinutes;
      final kcal = (v.totalEnergyBurned as num?)?.toDouble();
      final meters = (v.totalDistance as num?)?.toDouble();
      out.add(
        CardioSession(
          id: 'watch_${p.uuid}',
          date: p.dateFrom,
          type: type,
          minutes: minutes,
          kcal: kcal ?? 0,
          distanceKm: meters == null || meters == 0 ? null : meters / 1000,
          notes: 'Imported from ${p.sourceName}',
        ),
      );
    }
    return out;
  }

  static CardioType? _cardioType(HealthWorkoutActivityType t) => switch (t) {
    HealthWorkoutActivityType.WALKING_TREADMILL => CardioType.treadmillWalk,
    HealthWorkoutActivityType.RUNNING_TREADMILL => CardioType.treadmillRun,
    HealthWorkoutActivityType.WALKING => CardioType.walking,
    HealthWorkoutActivityType.RUNNING => CardioType.running,
    HealthWorkoutActivityType.STAIR_CLIMBING ||
    HealthWorkoutActivityType.STAIR_CLIMBING_MACHINE => CardioType.stairmaster,
    HealthWorkoutActivityType.BIKING => CardioType.cycling,
    HealthWorkoutActivityType.ELLIPTICAL => CardioType.elliptical,
    HealthWorkoutActivityType.ROWING => CardioType.rowing,
    HealthWorkoutActivityType.SWIMMING || HealthWorkoutActivityType.SWIMMING_POOL => CardioType.swimming,
    HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING => CardioType.hiit,
    _ => null,
  };
}
