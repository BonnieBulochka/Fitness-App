import 'dart:io';

import 'package:health/health.dart';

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
  static const _types = [HealthDataType.ACTIVE_ENERGY_BURNED, HealthDataType.STEPS];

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
    return _health.requestAuthorization(_types);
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
}
