import '../data/providers.dart' show ActivityGoals;
import '../models/coach.dart';
import '../models/food.dart';
import '../models/profile.dart';
import '../models/progress.dart';
import '../models/workout.dart';
import 'nutrition_safety.dart';
import 'records.dart';

// The coach's instructions (persona, safety limits, how to reason from the
// user's own data) live on the server: supabase/functions/coach/index.ts.

/// Everything the coach looks at. [toJson] is the payload the app will send
/// to the backend; photos go as signed URLs of the private storage bucket.
class CoachContext {
  final String name;
  final UserProfile? profile;
  final MacroGoals goals;
  final List<CheckIn> checkIns;
  final List<DiaryEntry> diary; // last 7 days

  /// Food log of the last 14 days, for root causes (e.g. what was eaten
  /// before a symptom the user reports).
  final List<DiaryEntry> foodHistory;

  /// The coach's earlier assessments, newest last.
  final List<String> previousAssessments;
  final int mealsCompleted; // last 7 days
  final List<WorkoutLog> workouts; // all, for progress
  final List<CardioSession> cardio; // last 7 days
  final List<int> steps; // last 7 days
  final List<int> waterMl; // last 7 days
  final ActivityGoals activityGoals;
  final DateTime now;

  const CoachContext({
    required this.name,
    required this.profile,
    required this.goals,
    required this.checkIns,
    required this.diary,
    required this.mealsCompleted,
    required this.workouts,
    required this.cardio,
    required this.now,
    this.steps = const [],
    this.waterMl = const [],
    this.activityGoals = const ActivityGoals(),
    this.foodHistory = const [],
    this.previousAssessments = const [],
  });

  int? get avgSteps {
    final d = steps.where((s) => s > 0);
    return d.isEmpty ? null : d.reduce((a, b) => a + b) ~/ d.length;
  }

  int? get avgWaterMl {
    final d = waterMl.where((s) => s > 0);
    return d.isEmpty ? null : d.reduce((a, b) => a + b) ~/ d.length;
  }

  DateTime get weekStart => DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
  List<WorkoutLog> get workoutsThisWeek => workouts.where((w) => !w.date.isBefore(weekStart)).toList();

  /// Personal records set this week.
  List<PersonalRecord> get recordsThisWeek {
    final out = <PersonalRecord>[];
    final history = <SetLog>[];
    for (final w in workouts) {
      for (final s in w.sets) {
        final r = checkRecord(s, history);
        if (r != null && !w.date.isBefore(weekStart)) out.add(r);
        history.add(s);
      }
    }
    return out;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'profile': profile?.toJson(),
    'goals': goals.toJson(),
    'checkIns': [
      for (final c in checkIns) {...c.toJson(), 'photos': c.photos.keys.map((p) => p.name).toList()},
    ],
    'diary': diary.map((e) => e.toJson()).toList(),
    'mealsCompleted': mealsCompleted,
    'workouts': workouts.map((w) => w.toJson()).toList(),
    'cardio': cardio.map((c) => c.toJson()).toList(),
    'steps': steps,
    'waterMl': waterMl,
    'activityGoals': activityGoals.toJson(),
  };
}

class WeeklyReview {
  final String text;
  final MacroGoals? proposedGoals;
  const WeeklyReview(this.text, {this.proposedGoals});
}

/// AI coach interface.
///
/// Production: the app calls the `coach` Supabase Edge Function, which checks
/// the subscription (`profiles.premium`, set by `verify-purchase`) and AI consent,
/// sends [coachPersona] plus [CoachContext.toJson] and the photos to the AI
/// model and returns its answer; the app stores it. The API key never ships in the app.
abstract class CoachService {
  Future<WeeklyReview> weeklyReview(CoachContext context);
  Future<String> chat(CoachContext context, List<CoachMessage> history, String message);
}

String _f(double v, [int digits = 1]) => v.toStringAsFixed(digits);
String _signed(double v, String unit) => '${v > 0 ? '+' : ''}${_f(v)} $unit';

/// Rule-based stand-in used only when the app has no server (development and
/// tests). The real coach is [RemoteCoachService].
class MockCoachService implements CoachService {
  @override
  Future<WeeklyReview> weeklyReview(CoachContext c) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final out = StringBuffer();
    final plan = <String>[];
    final goal = c.profile?.goal ?? FitnessGoal.maintain;
    MacroGoals? newGoals;
    final checkIns = c.checkIns;
    final last = checkIns.isEmpty ? null : checkIns.last;
    final prev = checkIns.length >= 2 ? checkIns[checkIns.length - 2] : null;

    out.writeln('Hi ${c.name}! Here is my review of week ${checkIns.length}.');
    out.writeln();

    // ---- results
    out.writeln('## Results');
    double? ratePct;
    if (last?.weightKg != null && prev?.weightKg != null) {
      final d = last!.weightKg! - prev!.weightKg!;
      ratePct = d / prev.weightKg! * 100;
      out.writeln('• Weight ${_signed(d, 'kg')} (${_signed(ratePct, '%')} of body weight) since last check-in.');
    } else {
      out.writeln('• This is our baseline. From next week I can read your trend.');
    }
    if (last?.waistCm != null && prev?.waistCm != null) {
      out.writeln(
        '• Waist ${_signed(last!.waistCm! - prev!.waistCm!, 'cm')}'
        '${last.hipsCm != null && prev.hipsCm != null ? ', hips ${_signed(last.hipsCm! - prev.hipsCm!, 'cm')}' : ''}.',
      );
    }
    if (checkIns.length >= 3 && checkIns.first.weightKg != null && last?.weightKg != null) {
      out.writeln(
        '• Since you started: ${_signed(last!.weightKg! - checkIns.first.weightKg!, 'kg')}'
        '${checkIns.first.waistCm != null && last.waistCm != null ? ', waist ${_signed(last.waistCm! - checkIns.first.waistCm!, 'cm')}' : ''}.',
      );
    }
    final (lo, hi) = switch (goal) {
      FitnessGoal.loseFat || FitnessGoal.competitionPrep => (-1.0, -0.5),
      FitnessGoal.leanGain => (0.15, 0.5),
      FitnessGoal.bulk => (0.4, 1.0),
      FitnessGoal.recomposition || FitnessGoal.maintain => (-0.4, 0.3),
    };
    final onTrack = ratePct == null ? null : ratePct >= lo && ratePct <= hi;
    if (onTrack == true) out.writeln('• That is exactly the rate I want for ${goal.label.toLowerCase()}. 👏');
    out.writeln();

    // ---- nutrition
    out.writeln('## Nutrition');
    final days = c.diary.map((e) => e.date).toSet().length;
    double adherence = 0;
    if (days == 0) {
      out.writeln('• No food logged this week. I can\'t coach what I can\'t see – log at least 5 days.');
      plan.add('Log your food at least 5 of 7 days, even roughly.');
    } else {
      final total = c.diary.fold(Macros.zero, (s, e) => s + e.macros);
      final kcal = total.kcal / days, protein = total.protein / days;
      adherence = 1 - ((kcal - c.goals.kcal).abs() / c.goals.kcal);
      out.writeln('• Logged $days/7 days, ${c.mealsCompleted} meals ticked off.');
      out.writeln(
        '• Average ${kcal.round()} kcal (target ${c.goals.kcal.round()}), protein ${protein.round()} g '
        '(target ${c.goals.protein.round()}), carbs ${(total.carbs / days).round()} g, fat ${(total.fat / days).round()} g.',
      );
      final water = c.avgWaterMl;
      if (water != null) {
        out.writeln(
          '• Water: ${(water / 1000).toStringAsFixed(1)} L a day (goal ${(c.activityGoals.waterMl / 1000).toStringAsFixed(1)} L).',
        );
        if (water < c.activityGoals.waterMl * 0.8) {
          plan.add('Drink a big glass of water with every meal – you are short on hydration.');
        }
      }
      if (last?.dietAdherence != null) out.writeln('• You rated your nutrition adherence ${last!.dietAdherence}/5.');
      if (protein < c.goals.protein * 0.9) {
        out.writeln('• Protein is short. It protects your muscle – this is non-negotiable in my teams.');
        plan.add(
          'Hit ${c.goals.protein.round()} g protein daily: a palm of lean protein in every meal, plus Greek yogurt or a shake.',
        );
      } else {
        out.writeln('• Protein on point – that\'s the foundation. 💪');
      }
    }
    out.writeln();

    // ---- training
    out.writeln('## Training');
    final sessions = c.workoutsThisWeek;
    final planned = c.profile?.trainingDaysPerWeek ?? 3;
    out.writeln('• ${sessions.length} strength session${sessions.length == 1 ? '' : 's'} this week (plan: $planned).');
    final prs = c.recordsThisWeek;
    if (prs.isNotEmpty) {
      out.writeln(
        '• Personal records: ${prs.length} 🏆 – e.g. ${prs.first.message}. Strength going up while '
        '${goal == FitnessGoal.loseFat ? 'dieting means you are keeping muscle' : 'building is exactly the signal I want'}.',
      );
    }
    if (sessions.length < planned) {
      plan.add(
        'Schedule your ${planned - sessions.length} missed session${planned - sessions.length == 1 ? '' : 's'} in your calendar like appointments.',
      );
    } else if (prs.isEmpty && sessions.isNotEmpty) {
      plan.add('Progressive overload: add 1 rep or 2.5 kg on your first exercise of each session.');
    }
    out.writeln();

    // ---- cardio & activity
    out.writeln('## Cardio & activity');
    final cardioMin = c.cardio.fold(0, (a, s) => a + s.minutes);
    final cardioKcal = c.cardio.fold<double>(0, (a, s) => a + s.kcal);
    out.writeln(
      '• Cardio: $cardioMin min in ${c.cardio.length} session${c.cardio.length == 1 ? '' : 's'} (~${cardioKcal.round()} kcal).',
    );
    if (last?.avgActiveKcal != null) {
      out.writeln('• Watch: ${last!.avgActiveKcal!.round()} active kcal per day on average.');
    }
    final steps = c.avgSteps;
    if (steps != null) {
      out.writeln('• Steps: $steps a day on average (goal ${c.activityGoals.steps}).');
    }
    out.writeln();

    // ---- recovery
    if (last != null) {
      out.writeln('## Recovery');
      out.writeln(
        '• Energy ${last.energy ?? '–'}/5 · sleep ${last.sleep ?? '–'}/5 · hunger ${last.hunger ?? '–'}/5 · stress ${last.stress ?? '–'}/5.',
      );
      if (last.motivation != null || last.digestion != null || last.soreness != null) {
        out.writeln(
          '• Motivation ${last.motivation ?? '–'}/5 · digestion ${last.digestion ?? '–'}/5 · soreness ${last.soreness ?? '–'}/5.',
        );
      }
      if ((last.digestion ?? 3) <= 2) {
        out.writeln('• Digestion is off: more water and fibre, fewer sweeteners; tell me if it continues.');
      }
      if ((last.soreness ?? 3) >= 4) {
        plan.add('Soreness is high: keep the weights, drop one set per exercise this week and walk on rest days.');
      }
      if ((last.motivation ?? 3) <= 2) {
        out.writeln('• Motivation dips are normal. Small wins: hit your protein and steps, nothing more, for 3 days.');
      }
      if (last.cyclePhase == 'Luteal / PMS' || last.cyclePhase == 'Period') {
        out.writeln(
          '• Cycle: ${last.cyclePhase} – expect 0.5–1.5 kg of water on the scale. Judge the trend next week, not today.',
        );
      }
      if ((last.sleep ?? 3) <= 2) {
        plan.add('Sleep: lights out 30 minutes earlier, no screens in bed. Recovery is where you change.');
      }
      if ((last.hunger ?? 3) >= 4) {
        out.writeln('• High hunger: more volume foods (veg, berries, potatoes) and keep protein high at breakfast.');
      }
      if ((last.stress ?? 3) >= 4) {
        out.writeln('• Stress is high – that holds water and hides fat loss. Daily 20-min walk outside.');
      }
      out.writeln();
    }

    // ---- photos
    out.writeln('## Photos');
    final poses = last?.photos.keys.toSet() ?? {};
    if (poses.length == 3) {
      out.writeln('• Front, side and back received.');
    } else {
      final missing = PhotoPose.values.where((p) => !poses.contains(p)).map((p) => p.label.toLowerCase()).join(', ');
      out.writeln('• Missing: $missing. Photos tell me more than the scale – same spot, same light every week.');
    }
    out.writeln();

    // ---- notes
    if (last != null && (last.wins.isNotEmpty || last.challenges.isNotEmpty)) {
      out.writeln('## Wins & challenges');
      if (last.wins.isNotEmpty) {
        out.writeln('• Win: “${last.wins}” – that\'s exactly the kind of progress that sticks. 🙌');
      }
      if (last.challenges.isNotEmpty) {
        out.writeln('• Challenge: “${last.challenges}” – ${_replyToNote(last.challenges, c)}');
      }
      out.writeln();
    }
    if (last != null && last.notes.isNotEmpty) {
      out.writeln('## Your notes');
      out.writeln('“${last.notes}”');
      out.writeln('• ${_replyToNote(last.notes, c)}');
      out.writeln();
    }

    // ---- adjustments
    if (ratePct != null && days >= 5 && adherence >= 0.85) {
      final losing = goal == FitnessGoal.loseFat || goal == FitnessGoal.competitionPrep;
      final gaining = goal == FitnessGoal.leanGain || goal == FitnessGoal.bulk;
      double delta = 0;
      if (losing && ratePct > lo / 2) delta = -150; // too slow
      if (losing && ratePct < lo * 1.2) delta = 150; // too fast
      if (gaining && ratePct < lo) delta = 150;
      if (gaining && ratePct > hi * 1.3) delta = -100;
      if (delta != 0) {
        final g = c.goals;
        // Move carbs first, keep protein fixed.
        newGoals = MacroGoals(
          kcal: g.kcal + delta,
          protein: g.protein,
          fat: g.fat,
          carbs: (g.carbs + delta / 4).roundToDouble(),
        );
        // Hard floors: never below the minimum or faster than the safe rate.
        if (c.profile case final p?) newGoals = applySafety(newGoals, p);
        final applied = newGoals.kcal - g.kcal;
        if (applied == 0) {
          newGoals = null;
          plan.add(
            'Your calories are already at the safe minimum, so they stay at ${g.kcal.round()} kcal. '
            'Instead: +2,000 steps a day and keep protein high. Slow progress is still progress.',
          );
        } else {
          plan.add(
            'New target: ${newGoals.kcal.round()} kcal (${applied > 0 ? '+' : ''}${applied.round()}, all from carbs). '
            'Tap "Apply new targets" below.',
          );
        }
      }
    } else if (ratePct != null && onTrack == false) {
      plan.add('Before changing calories, give me 6/7 days on target – adherence first, then we adjust.');
    }
    if (steps != null && steps < c.activityGoals.steps * 0.85) {
      plan.add(
        'Steps: you averaged $steps – aim for ${c.activityGoals.steps}. Two 15-minute walks after meals close the gap.',
      );
    } else if (goal == FitnessGoal.loseFat && (last?.avgActiveKcal ?? 400) < 350) {
      plan.add('Add 2,000 steps a day – the cheapest fat loss tool there is.');
    }

    out.writeln('## Plan for next week');
    if (plan.isEmpty) plan.add('No changes. Same plan, same effort – it\'s working. Consistency wins titles.');
    for (final p in plan) {
      out.writeln('• $p');
    }
    out.writeln();
    out.write('Proud of the work. Talk to me any time in the chat. – Your coach');
    return WeeklyReview(out.toString(), proposedGoals: newGoals);
  }

  /// Foods in the log that commonly cause bloating, with how often they appear.
  static const gutSuspects = [
    'garlic',
    'onion',
    'beans',
    'lentil',
    'chickpea',
    'cabbage',
    'broccoli',
    'cauliflower',
    'milk',
    'cheese',
    'yogurt',
    'wheat',
    'bread',
    'pasta',
    'apple',
    'pear',
    'sweetener',
    'protein bar',
    'sugar-free',
  ];

  static Map<String, int> suspectsIn(List<DiaryEntry> food) {
    final out = <String, int>{};
    for (final e in food) {
      final name = e.foodName.toLowerCase();
      for (final s in gutSuspects) {
        if (name.contains(s)) out[s] = (out[s] ?? 0) + 1;
      }
    }
    return out;
  }

  String _replyToNote(String note, CoachContext c) {
    final n = note.toLowerCase();
    final tracksCycle = c.checkIns.any((x) => x.cyclePhase != null && x.cyclePhase != 'Not tracking');
    if (n.contains('bloat') || n.contains('gut') || n.contains('stomach') || n.contains('digest')) {
      final named = gutSuspects.where(n.contains).toList();
      final logged = suspectsIn(c.foodHistory.isEmpty ? c.diary : c.foodHistory);
      final gutCondition = c.profile?.conditions.contains(Condition.gi) ?? false;
      final parts = <String>[
        if (named.isNotEmpty) 'You link it to ${named.join(' and ')} yourself – that is the first suspect.',
        if (logged.isNotEmpty)
          'In your log of the last two weeks: ${logged.entries.map((e) => '${e.key} ${e.value}×').join(', ')}.',
        if (gutCondition) 'With the gut condition you told me about, these foods matter even more.',
        'Test it: leave ${named.isNotEmpty ? named.first : 'the main suspect'} out for 2 weeks, note bloating '
            'in your check-in, then bring it back in a small portion. If it continues, see your doctor or a dietitian.',
      ];
      return parts.join(' ');
    }
    if (n.contains('miss') || n.contains('busy') || n.contains('work')) {
      return 'Busy weeks happen. Plan B: three 40-minute full-body sessions beat zero perfect ones.';
    }
    if (n.contains('hungry') || n.contains('craving')) {
      return 'Hunger is data: let\'s move 20 g carbs to the evening and add more veg.';
    }
    if (n.contains('tired') || n.contains('sleep')) {
      return 'Tired weeks: keep the weights heavy but drop one set per exercise.';
    }
    if (tracksCycle && (n.contains('period') || n.contains('cycle'))) {
      return 'Water retention around your cycle is normal – compare with the same phase last month, not last week.';
    }
    if (n.contains('pain') || n.contains('injur') || n.contains('hurt')) {
      return 'Pain is a stop sign: skip what hurts and get it checked by a physio or doctor. We train around it.';
    }
    if (n.contains('strong') || n.contains('fit') || n.contains('better')) {
      return 'Love hearing that – that\'s the feeling we build on.';
    }
    return 'Thanks for telling me – this helps me coach you, keep writing these notes.';
  }

  @override
  Future<String> chat(CoachContext c, List<CoachMessage> history, String message) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final m = message.toLowerCase();
    final g = c.goals;
    if (m.contains('protein') || m.contains('macro') || m.contains('calorie') || m.contains('kcal')) {
      return 'Your targets are ${g.kcal.round()} kcal: ${g.protein.round()} g protein, ${g.carbs.round()} g carbs, ${g.fat.round()} g fat. '
          'Split protein over ${c.profile?.mealsPerDay ?? 3}–4 meals, ~${(g.protein / (c.profile?.mealsPerDay ?? 4)).round()} g each. '
          'Carbs around training, fats away from it.';
    }
    if (m.contains('glute') || m.contains('booty') || m.contains('bum')) {
      return 'For glutes: hip thrusts and RDLs heavy in 6–10 reps, then high-rep kickbacks/abductions to finish. '
          '2–3 glute sessions a week, progressive load every week. Check the free "Glute focus" programme in the Library.';
    }
    if (m.contains('cardio') || m.contains('steps') || m.contains('treadmill')) {
      return 'Steps first (8–12k/day), then 2–4 × 25–40 min low-intensity cardio such as incline walking at 10–12 %. '
          'Keep HIIT to 1–2 sessions so it doesn\'t eat into your leg recovery.';
    }
    if (m.contains('plateau') || m.contains('stuck') || m.contains('not losing')) {
      return 'A real plateau is 2–3 weeks with no change in weight AND waist at good adherence. If that\'s you: '
          '−150 kcal from carbs or +2,000 steps – one change only – then reassess in two weeks.';
    }
    if (m.contains('hungry') || m.contains('craving')) {
      return 'Protein and volume: 30–40 g protein at breakfast, big portions of veg, potatoes over rice, and keep a planned treat of ~150 kcal daily.';
    }
    if (m.contains('pain') || m.contains('injur') || m.contains('hurt')) {
      return 'Please get that checked by a physio or doctor before loading it. Meanwhile we train what doesn\'t hurt – send me what you can do pain-free.';
    }
    return 'I can\'t reach the AI coach in this version of the app, so I can only answer questions about '
        'macros, cardio, glutes, plateaus, hunger and pain here.';
  }
}
