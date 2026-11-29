import '../models/food.dart';
import '../models/progress.dart';

class WeeklyReview {
  final String headline;
  final List<String> observations;
  final List<String> suggestions;
  const WeeklyReview({required this.headline, required this.observations, required this.suggestions});
}

class CoachInput {
  final List<CheckIn> checkIns;
  final List<DiaryEntry> lastWeekDiary;
  final MacroGoals goals;
  const CoachInput({required this.checkIns, required this.lastWeekDiary, required this.goals});
}

/// AI coach interface.
///
/// Production: the app calls a Supabase Edge Function, which checks the
/// user's subscription (RevenueCat webhook -> `entitlements` table) and AI
/// consent, builds the prompt from the week's data (and photos, if
/// consented), calls the Claude API and stores the review. The API key never
/// ships in the app. A scheduled job runs this weekly and sends a push.
abstract class CoachService {
  Future<WeeklyReview> weeklyReview(CoachInput input);
  Future<String> chat(String message, {required bool lifeCoach});
}

/// Rule-based stand-in so the PoC works offline without an API key.
class MockCoachService implements CoachService {
  @override
  Future<WeeklyReview> weeklyReview(CoachInput input) async {
    final obs = <String>[];
    final tips = <String>[];
    final c = input.checkIns;

    if (c.length >= 2) {
      final a = c[c.length - 2], b = c.last;
      if (a.weightKg != null && b.weightKg != null) {
        final d = b.weightKg! - a.weightKg!;
        obs.add('Weight ${d <= 0 ? 'down' : 'up'} ${d.abs().toStringAsFixed(1)} kg since the last check-in.');
        if (d > 0.3) {
          tips.add('Weight is trending up: consider a 150–200 kcal reduction or one extra walk per day.');
        }
        if (d < -1.0) {
          tips.add('You are losing more than 1 kg a week: add ~150 kcal to protect muscle and energy.');
        }
      }
      if (a.waistCm != null && b.waistCm != null) {
        final d = b.waistCm! - a.waistCm!;
        obs.add('Waist ${d <= 0 ? 'down' : 'up'} ${d.abs().toStringAsFixed(1)} cm.');
      }
      if ((b.energy ?? 3) <= 2) {
        tips.add('Energy is low: check sleep and make sure carbs are around training.');
      }
    } else {
      obs.add('Log at least two weekly check-ins to see trends.');
    }

    final days = input.lastWeekDiary.map((e) => e.date).toSet().length;
    if (days > 0) {
      final total = input.lastWeekDiary.fold(Macros.zero, (s, e) => s + e.macros);
      final avgKcal = total.kcal / days, avgProtein = total.protein / days;
      obs.add(
        'Average intake: ${avgKcal.round()} kcal, ${avgProtein.round()} g protein over $days logged days.',
      );
      if (avgProtein < input.goals.protein * 0.85) {
        tips.add('Protein is below target: add a portion of Greek yogurt, eggs or chicken to one meal.');
      }
    }
    final activity = c.isEmpty ? null : c.last.avgActiveKcal;
    if (activity != null) obs.add('Average active energy: ${activity.round()} kcal/day from your watch.');
    if (tips.isEmpty) tips.add('Keep going: the plan is working, no changes needed this week.');

    return WeeklyReview(headline: 'Your weekly review', observations: obs, suggestions: tips);
  }

  @override
  Future<String> chat(String message, {required bool lifeCoach}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return lifeCoach
        ? '(Demo life coach) Thanks for sharing. What would make this week feel like a win for you?'
        : '(Demo AI coach) In the real app this answer comes from the AI using your check-ins, food log and activity.';
  }
}
