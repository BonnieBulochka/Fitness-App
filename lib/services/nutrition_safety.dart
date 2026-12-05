import 'dart:math' as math;

import '../models/food.dart';
import '../models/profile.dart';

/// Hard safety limits for any calorie target the app proposes: the starting
/// plan, the AI coach's weekly adjustments and the coach chat. They are not
/// medical advice; they stop the app from ever suggesting something unsafe.
class SafetyLimits {
  const SafetyLimits({
    required this.minKcal,
    required this.maxWeeklyLossKg,
    required this.noDeficit,
    required this.seeProfessional,
    required this.notes,
    this.maxProteinPerKg,
  });

  /// Never below this.
  final double minKcal;

  /// The deficit is capped so the expected loss stays at or under this.
  final double maxWeeklyLossKg;

  /// No calorie deficit at all (pregnancy, breastfeeding, eating disorder
  /// history, under 18, underweight): maintenance at most.
  final bool noDeficit;

  /// Shown prominently: the plan should be checked by a doctor or dietitian.
  final bool seeProfessional;

  /// Protein cap, e.g. with kidney disease.
  final double? maxProteinPerKg;

  /// Why the plan was limited, in plain words, for the user.
  final List<String> notes;

  bool get limited => noDeficit || seeProfessional || notes.isNotEmpty;
}

/// Minimum daily intake by sex, used by most dietetic guidance as the floor
/// for unsupervised diets.
const minKcalFemale = 1200.0;
const minKcalMale = 1500.0;
const minKcalOther = 1350.0;

/// Fastest planned loss: 1 % of body weight a week, and never more than 1 kg.
const maxWeeklyLossShare = 0.01;
const maxWeeklyLossCapKg = 1.0;

/// Largest planned deficit: 20 % of the estimated daily energy needs (TDEE),
/// as promised in the Terms (clause 5.4).
const maxDeficitShare = 0.20;

/// kcal in 1 kg of body fat (approximately).
const kcalPerKgFat = 7700.0;

SafetyLimits safetyLimitsFor(UserProfile p) {
  final notes = <String>[];
  var noDeficit = false;
  var professional = false;
  double? proteinCap;

  if (p.age < 18) {
    noDeficit = true;
    notes.add('You are under 18: the plan supports growth and performance, without a calorie deficit.');
  }
  if (p.pregnancy == Pregnancy.pregnant) {
    noDeficit = true;
    professional = true;
    notes.add(
      'Pregnancy: no calorie deficit. Your needs rise in the second and third trimester – follow your '
      'midwife\'s or doctor\'s advice on eating and exercise.',
    );
  } else if (p.pregnancy == Pregnancy.breastfeeding) {
    noDeficit = true;
    professional = true;
    notes.add(
      'Breastfeeding: no calorie deficit here, as milk supply needs energy. Ask your midwife or doctor before '
      'any weight-loss plan.',
    );
  } else if (p.pregnancy == Pregnancy.trying) {
    notes.add('Trying to conceive: we keep any deficit gentle. Talk to your doctor about folic acid and nutrition.');
  }
  if (p.eatingDisorderHistory) {
    noDeficit = true;
    professional = true;
    notes.add(
      'You told us about an eating disorder history: this plan has no calorie deficit, and we recommend working '
      'with a doctor, dietitian or therapist before any diet. Your wellbeing comes first.',
    );
  }
  if (p.bmi < 18.5) {
    noDeficit = true;
    notes.add('Your BMI is ${p.bmi.toStringAsFixed(1)}, below the healthy range: the plan won\'t include a deficit.');
  }
  final target = p.targetWeightKg;
  if (target != null && target < p.weightKg) {
    final targetBmi = target / ((p.heightCm / 100) * (p.heightCm / 100));
    if (targetBmi < 18.5) {
      notes.add(
        'Your target weight (${target.toStringAsFixed(1)} kg) is below the healthy range for your height. '
        'The plan won\'t take you below a BMI of 18.5 (${(18.5 * math.pow(p.heightCm / 100, 2)).toStringAsFixed(1)} kg).',
      );
    }
  }
  if (p.conditions.isNotEmpty) {
    professional = true;
    final names = p.conditions.map(
      (c) => c == Condition.other && p.conditionsOther.isNotEmpty ? p.conditionsOther : c.label,
    );
    notes.add(
      'Medical conditions (${names.join(', ')}): any deficit stays gentle, and please check this plan with your '
      'doctor before you start.',
    );
    if (p.conditions.contains(Condition.diabetes)) {
      notes.add('Diabetes: cutting carbs or calories can change how much medication you need – ask your doctor first.');
    }
    if (p.conditions.contains(Condition.kidney)) {
      proteinCap = 0.8;
      notes.add('Kidney disease: protein is limited to 0.8 g per kg. Your doctor may set a different amount.');
    }
  }

  final sexFloor = switch (p.sex) {
    Sex.female => minKcalFemale,
    Sex.male => minKcalMale,
    Sex.other => minKcalOther,
  };
  final maintenance = (p.tdee / 10).round() * 10.0;
  var minKcal = math.max(sexFloor, (p.bmr / 10).round() * 10.0);
  if (noDeficit) minKcal = math.max(minKcal, maintenance);
  // Never more than a 20 % deficit.
  minKcal = math.max(minKcal, (maintenance * (1 - maxDeficitShare) / 10).round() * 10.0);
  // Medical conditions or trying to conceive: at most a 10 % deficit.
  if (!noDeficit && (p.conditions.isNotEmpty || p.pregnancy == Pregnancy.trying)) {
    minKcal = math.max(minKcal, (maintenance * 0.9 / 10).round() * 10.0);
  }
  final maxLoss = noDeficit ? 0.0 : math.min(maxWeeklyLossCapKg, p.weightKg * maxWeeklyLossShare);
  return SafetyLimits(
    minKcal: minKcal,
    maxWeeklyLossKg: maxLoss,
    noDeficit: noDeficit,
    seeProfessional: professional,
    notes: notes,
    maxProteinPerKg: proteinCap,
  );
}

/// Applies the hard floors to proposed targets: calories never below the
/// minimum or a deficit that loses more than the weekly maximum; protein
/// within the cap; carbs take up the difference.
MacroGoals applySafety(MacroGoals g, UserProfile p, [SafetyLimits? limits]) {
  final l = limits ?? safetyLimitsFor(p);
  final deficitFloor = p.tdee - l.maxWeeklyLossKg * kcalPerKgFat / 7;
  final floor = math.max(l.minKcal, (deficitFloor / 10).ceil() * 10.0);
  final kcal = math.max(g.kcal, floor);
  final protein = l.maxProteinPerKg == null
      ? g.protein
      : math.min(g.protein, (p.weightKg * l.maxProteinPerKg!).roundToDouble());
  if (kcal == g.kcal && protein == g.protein) return g;
  final carbs = ((kcal - protein * 4 - g.fat * 9) / 4).clamp(50.0, double.infinity).roundToDouble();
  return MacroGoals(kcal: kcal, protein: protein, fat: g.fat, carbs: carbs);
}

/// The lowest safe daily calorie target for this person.
double safeMinimumKcal(UserProfile p) => applySafety(const MacroGoals(kcal: 0, protein: 0, fat: 0, carbs: 0), p).kcal;
