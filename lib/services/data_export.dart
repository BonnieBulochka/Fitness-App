import 'package:intl/intl.dart';

import '../data/providers.dart' show dateOnly, exerciseById;
import 'report.dart';

String _c(Object? v) {
  final s = v?.toString() ?? '';
  return s.contains(RegExp(r'[,"\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String _rows(List<List<Object?>> rows) => rows.map((r) => r.map(_c).join(',')).join('\n');

/// All raw data of a report period as CSV files: file name → content.
Map<String, String> exportCsv(ProgressReport r) {
  final d = DateFormat('yyyy-MM-dd');
  final i = r.input;
  bool inRange(DateTime x) => !dateOnly(x).isBefore(r.from) && !dateOnly(x).isAfter(r.to);
  final tag = '${d.format(r.from)}_${d.format(r.to)}';
  return {
    'daily_summary_$tag.csv': _rows([
      ['date', 'kcal', 'protein_g', 'steps', 'water_ml'],
      for (final s in r.days) [d.format(s.day), s.kcal.round(), s.protein.round(), s.steps, s.waterMl],
    ]),
    'food_diary_$tag.csv': _rows([
      ['date', 'meal', 'food', 'quantity', 'grams', 'kcal', 'protein_g', 'carbs_g', 'fat_g'],
      for (final e in i.diary.where((e) => inRange(e.date)))
        [
          d.format(e.date),
          e.mealId,
          e.foodName,
          e.quantityLabel,
          e.grams.round(),
          e.macros.kcal.round(),
          e.macros.protein.toStringAsFixed(1),
          e.macros.carbs.toStringAsFixed(1),
          e.macros.fat.toStringAsFixed(1),
        ],
    ]),
    'check_ins_$tag.csv': _rows([
      [
        'date',
        'weight_kg',
        'waist_cm',
        'hips_cm',
        'arm_cm',
        'thigh_cm',
        'energy',
        'sleep',
        'hunger',
        'stress',
        'motivation',
        'digestion',
        'soreness',
        'nutrition_adherence',
        'training_adherence',
        'cycle',
        'avg_steps',
        'avg_water_ml',
        'avg_active_kcal',
        'photos',
        'wins',
        'challenges',
        'notes',
      ],
      for (final c in r.checkIns)
        [
          d.format(c.date),
          c.weightKg,
          c.waistCm,
          c.hipsCm,
          c.armCm,
          c.thighCm,
          c.energy,
          c.sleep,
          c.hunger,
          c.stress,
          c.motivation,
          c.digestion,
          c.soreness,
          c.dietAdherence,
          c.trainingAdherence,
          c.cyclePhase,
          c.avgSteps,
          c.avgWaterMl,
          c.avgActiveKcal?.round(),
          c.photos.keys.map((p) => p.name).join('/'),
          c.wins,
          c.challenges,
          c.notes,
        ],
    ]),
    'workout_sets_$tag.csv': _rows([
      ['date', 'routine', 'exercise', 'set', 'weight_kg', 'reps', 'seconds'],
      for (final l in r.workouts)
        for (final (n, s) in l.sets.indexed)
          [
            d.format(l.date),
            l.routineName,
            exerciseById(s.exerciseId).name,
            n + 1,
            s.weightKg,
            s.reps,
            s.durationSeconds,
          ],
    ]),
    'cardio_$tag.csv': _rows([
      ['date', 'type', 'minutes', 'distance_km', 'speed_kmh', 'incline_pct', 'avg_hr', 'kcal', 'notes'],
      for (final c in r.cardio)
        [
          d.format(c.date),
          c.type.label,
          c.minutes,
          c.distanceKm,
          c.speedKmh,
          c.inclinePercent,
          c.avgHeartRate,
          c.kcal.round(),
          c.notes,
        ],
    ]),
  };
}
