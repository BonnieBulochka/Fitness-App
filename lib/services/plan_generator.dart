import '../models/food.dart';
import '../models/profile.dart';
import 'nutrition_safety.dart';

/// The starting plan shown after the questionnaire.
class StarterPlan {
  final MacroGoals goals;
  final int steps;
  final int waterMl;
  final int cardioMinutesPerWeek;
  final String cardio;
  final String split;
  final List<String> focusExercises; // exercise ids
  final List<String> programmes; // free programme ids from the Library
  final List<String> strategy;

  /// The hard limits this plan respects, and why it was limited.
  final SafetyLimits safety;

  const StarterPlan({
    required this.safety,
    required this.goals,
    required this.steps,
    required this.waterMl,
    required this.cardioMinutesPerWeek,
    required this.cardio,
    required this.split,
    required this.focusExercises,
    required this.programmes,
    required this.strategy,
  });
}

/// Builds the starting plan from the questionnaire.
///
/// Production: the same answers go to the AI coach on the backend, which
/// writes the plan in the coach's voice; this rule-based version gives the
/// same structure offline and is the fallback.
StarterPlan generatePlan(UserProfile p) {
  final safety = safetyLimitsFor(p);
  // Hard floors: never below the minimum intake, never faster than the
  // maximum weekly loss, no deficit when screening says so.
  final g = applySafety(p.recommendedGoals(), p, safety);
  final t = p.targetAreas.toSet();
  final losing = (p.goal == FitnessGoal.loseFat || p.goal == FitnessGoal.competitionPrep) && !safety.noDeficit;

  final steps = switch (p.goal) {
    FitnessGoal.competitionPrep => 12000,
    FitnessGoal.loseFat => 10000,
    FitnessGoal.recomposition => 9000,
    FitnessGoal.bulk => 7000,
    _ => 8000,
  };
  var cardioMin = switch (p.goal) {
    FitnessGoal.competitionPrep => 200,
    FitnessGoal.loseFat => 120,
    FitnessGoal.recomposition => 75,
    FitnessGoal.maintain => 60,
    FitnessGoal.leanGain => 45,
    FitnessGoal.bulk => 30,
  };
  if (losing && p.activity == ActivityLevel.sedentary) cardioMin += 30;
  final sessions = (cardioMin / 35).ceil().clamp(1, 6);
  final cardio = losing
      ? '$sessions × ${(cardioMin / sessions).round()} min low-intensity cardio a week (incline treadmill walk 10–12 %, '
            'stairmaster or bike at a pace where you can still talk), ideally after weights or on rest days. '
            'Add 1 short HIIT session only if recovery is good.'
      : '$sessions × ${(cardioMin / sessions).round()} min easy cardio a week for heart health and recovery – '
            'keep it light so it doesn\'t eat into your muscle-building.';

  final d = p.trainingDaysPerWeek;
  final glutes = t.contains('Rounder, bigger glutes');
  final split = switch (d) {
    <= 2 => '$d × full body per week',
    3 => glutes ? 'Glutes A · Upper body · Glutes B' : 'Full body A · Full body B · Full body A',
    4 =>
      glutes
          ? 'Glutes & hamstrings · Upper body · Glutes & quads · Upper body + core'
          : 'Upper · Lower · Upper · Lower',
    _ =>
      glutes
          ? 'Glutes heavy · Back & shoulders · Legs · Glutes pump · Upper body${d > 5 ? ' · Cardio & core' : ''}'
          : 'Push · Pull · Legs · Upper · Lower${d > 5 ? ' · Cardio & core' : ''}',
  };

  final focus = <String>{
    if (glutes) ...['ex_hip_thrust', 'ex_rdl', 'ex_bulgarian', 'ex_abduction'],
    if (t.contains('Defined back / V-taper') || t.contains('Tiny waist')) ...[
      'ex_lat_pulldown',
      'ex_cable_row',
      'ex_lateral_raise',
    ],
    if (t.contains('Toned arms')) ...['ex_triceps', 'ex_curl', 'ex_ohp'],
    if (t.contains('Rounder shoulders')) ...['ex_lateral_raise', 'ex_ohp', 'ex_face_pull'],
    if (t.contains('Flat, defined abs')) ...['ex_dead_bug', 'ex_plank'],
    if (t.contains('Lean, toned legs')) ...['ex_goblet_squat', 'ex_lunge', 'ex_step_up'],
    if (t.contains('Better posture')) ...['ex_face_pull', 'ex_band_pull_apart', 'ex_wall_angel'],
    if (t.contains('Overall strength') || t.isEmpty) ...['ex_squat', 'ex_rdl', 'ex_bench', 'ex_row'],
  }.take(8).toList();

  final programmes = <String>[
    if (glutes) 'prog_glutes',
    if (t.contains('Defined back / V-taper') || t.contains('Tiny waist')) 'prog_back',
    if (t.contains('Better posture')) 'prog_posture',
    if (p.experience == Experience.beginner && !glutes) 'prog_full_body',
  ];

  final weeklyLoss = (p.tdee - g.kcal) * 7 / kcalPerKgFat;
  final strategy = <String>[
    ...safety.notes,
    if (safety.noDeficit && (p.goal == FitnessGoal.loseFat || p.goal == FitnessGoal.competitionPrep))
      'Eat around maintenance (${g.kcal.round()} kcal) and focus on strength, energy and habits – not the scale.'
    else
      switch (p.goal) {
        FitnessGoal.loseFat =>
          'Eat ${g.kcal.round()} kcal (about ${(p.tdee - g.kcal).round()} below maintenance) – about '
              '${weeklyLoss.toStringAsFixed(1)} kg a week, never more than ${safety.maxWeeklyLossKg.toStringAsFixed(1)} kg.',
        FitnessGoal.competitionPrep =>
          'Prep deficit of ${g.kcal.round()} kcal with very high protein (never below ${safety.minKcal.round()} kcal or '
              'faster than ${safety.maxWeeklyLossKg.toStringAsFixed(1)} kg a week); we adjust weekly from photos, not just the scale.',
        FitnessGoal.recomposition =>
          'Eat close to maintenance (${g.kcal.round()} kcal), train hard and progressively: waist down, strength up, scale stable.',
        FitnessGoal.leanGain =>
          'Small surplus (${g.kcal.round()} kcal) to gain ~0.25–0.5 % a week – mostly muscle, minimal fat.',
        FitnessGoal.bulk =>
          'Surplus of ${g.kcal.round()} kcal for maximum muscle and strength; we watch waist to keep fat gain in check.',
        FitnessGoal.maintain => 'Eat around maintenance (${g.kcal.round()} kcal) and focus on performance and shape.',
      },
    'Protein ${g.protein.round()} g a day (${(g.protein / p.weightKg).toStringAsFixed(1)} g/kg) split over ${p.mealsPerDay} meals – it protects and builds muscle.',
    'Train $d× a week (${p.placeLabel}${p.coachIntakeDone ? ', about ${p.sessionMinutes} min each' : ''}): $split. '
        'Add a rep or a little weight every week (progressive overload).',
    if (glutes) 'Glutes: 2–3 sessions a week, heavy hip thrusts and RDLs in 6–10 reps, then high-rep pump work.',
    if (t.contains('Tiny waist')) 'Tiny waist: lose fat overall, build back and shoulders for the V-shape illusion, avoid heavy weighted side bends.',
    if (t.contains('Defined back / V-taper'))
      'Back: vertical pulls (pulldowns) for width, rows for thickness, 10–20 sets a week.',
    if (t.contains('Flat, defined abs'))
      'Abs show at lower body fat: nutrition first, plus anti-extension core work (dead bugs, planks) 2–3× a week.',
    if (p.firstMealTime.isNotEmpty && p.lastMealTime.isNotEmpty)
      'Eat your ${p.mealsPerDay} meals between ${p.firstMealTime} and ${p.lastMealTime}'
          '${p.hungriestTime.isEmpty || p.hungriestTime == 'About the same all day' ? '' : ', with the biggest one when you\'re hungriest (${p.hungriestTime.toLowerCase()})'}.',
    if (p.favouriteFoods.isNotEmpty)
      'Foods you love (${p.favouriteFoods}) fit into these targets – ask your coach for meal ideas with them.',
    '$steps steps a day – the most underrated tool for ${losing ? 'fat loss' : 'health and recovery'}.',
    'Cardio: $cardio',
    'Sleep ${p.sleepHours < 7 ? 'is short – aim for 7–9 h' : '7–9 h'}; ${p.stress >= 4 ? 'your stress is high, so walks outside and a fixed bedtime matter even more' : 'keep a regular bedtime'}.',
    'Weekly check-in: weight, waist and front/side/back photos. Your coach reviews them and adjusts the plan.',
    if (p.injuries.isNotEmpty)
      'Injuries noted (“${p.injuries}”): we avoid what hurts – get a physio\'s OK for anything painful.',
  ];

  return StarterPlan(
    safety: safety,
    goals: g,
    steps: steps,
    waterMl: ((p.weightKg * 35) / 250).round() * 250,
    cardioMinutesPerWeek: cardioMin,
    cardio: cardio,
    split: split,
    focusExercises: focus,
    programmes: programmes,
    strategy: strategy,
  );
}
