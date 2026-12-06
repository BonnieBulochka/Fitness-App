import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../backend/sync_controller.dart' show backendProvider;

import '../data/providers.dart';
import '../models/coach.dart';
import '../models/food.dart';
import '../models/progress.dart';
import 'coach_service.dart';
import 'nutrition_safety.dart';
import 'notification_service.dart';
import 'remote_coach_service.dart';

/// The real AI coach when the app has a server; the rule-based stand-in only
/// in builds without one (development, tests).
final coachServiceProvider = Provider<CoachService>((ref) {
  final backend = ref.watch(backendProvider);
  return backend.enabled ? RemoteCoachService(backend) : MockCoachService();
});

/// A new weekly assessment the user has not seen yet; the home screen shows
/// a pop-up for it while the app is open.
class AssessmentReadyNotifier extends Notifier<CoachMessage?> {
  @override
  CoachMessage? build() => null;
  void set(CoachMessage? m) => state = m;
}

final assessmentReadyProvider = NotifierProvider<AssessmentReadyNotifier, CoachMessage?>(AssessmentReadyNotifier.new);

const assessmentReadyTitle = 'Your weekly assessment is ready';
const assessmentReadyBody = 'Your coach has looked at your check-in – see your progress and next week\'s plan.';

final coachControllerProvider = Provider<CoachController>((ref) => CoachController(ref));

/// Builds the coach's view of the user and stores the conversation.
class CoachController {
  CoachController(this._ref);
  final Ref _ref;

  bool get available {
    final a = _ref.read(accountProvider);
    return a.canTrack && a.premium && (a.consent?.aiProcessing ?? false);
  }

  bool hasReviewFor(String checkInId) =>
      _ref.read(coachMessagesProvider).any((m) => m.checkInId == checkInId && m.kind == CoachMessageKind.weeklyReview);

  /// Reviews the latest check-in if it has all required data and no review
  /// yet (e.g. photos were added later). Called when the app opens.
  Future<void> reviewPendingCheckIn() async {
    final all = _ref.read(checkInsProvider);
    if (!available || all.isEmpty) return;
    final last = all.last;
    if (last.missingForReview.isEmpty && !hasReviewFor(last.id)) {
      try {
        await weeklyReview(forCheckIn: last, notify: true);
      } catch (_) {
        // Offline or the server is busy: tried again next time the app opens.
      }
    }
  }

  CoachContext buildContext() {
    final now = DateTime.now();
    final weekStart = dateOnly(now).subtract(const Duration(days: 6));
    final twoWeeks = dateOnly(now).subtract(const Duration(days: 13));
    final done = _ref.read(completedMealsProvider);
    var completed = 0;
    for (var d = 0; d < 7; d++) {
      final day = weekStart.add(Duration(days: d));
      completed += _ref
          .read(mealSlotsProvider)
          .where((m) => done.contains(CompletedMealsNotifier.keyOf(day, m.id)))
          .length;
    }
    return CoachContext(
      name: _ref.read(accountProvider).displayName ?? 'there',
      profile: _ref.read(profileProvider),
      goals: _ref.read(goalsProvider),
      checkIns: _ref.read(checkInsProvider),
      diary: _ref.read(diaryProvider).where((e) => !e.date.isBefore(weekStart)).toList(),
      foodHistory: _ref.read(diaryProvider).where((e) => !e.date.isBefore(twoWeeks)).toList(),
      previousAssessments: [
        for (final m in _ref.read(coachMessagesProvider))
          if (m.kind == CoachMessageKind.weeklyReview) m.text,
      ],
      mealsCompleted: completed,
      workouts: _ref.read(workoutLogsProvider),
      cardio: _ref.read(cardioProvider).where((s) => !s.date.isBefore(weekStart)).toList(),
      steps: [for (var d = 0; d < 7; d++) _ref.read(stepsProvider.notifier).of(weekStart.add(Duration(days: d)))],
      waterMl: [for (var d = 0; d < 7; d++) _ref.read(waterProvider.notifier).of(weekStart.add(Duration(days: d)))],
      activityGoals: _ref.read(activityGoalsProvider),
      now: now,
    );
  }

  Future<CoachMessage?> weeklyReview({CheckIn? forCheckIn, bool notify = false}) async {
    if (!available) return null;
    final review = await _ref.read(coachServiceProvider).weeklyReview(buildContext());
    final g = review.proposedGoals;
    final msg = CoachMessage(
      id: newId('coach'),
      at: DateTime.now(),
      fromUser: false,
      text: review.text,
      kind: CoachMessageKind.weeklyReview,
      checkInId: forCheckIn?.id,
      proposedGoals: g == null ? null : {'kcal': g.kcal, 'protein': g.protein, 'carbs': g.carbs, 'fat': g.fat},
    );
    _ref.read(coachMessagesProvider.notifier).upsert(msg);
    if (notify) {
      // In the app: a pop-up. In the background: a notification.
      final open = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      if (open) {
        _ref.read(assessmentReadyProvider.notifier).set(msg);
      } else {
        await NotificationService.instance.showCoachReply(assessmentReadyBody);
      }
    }
    return msg;
  }

  /// Sends a chat message; the AI's reply is added when it arrives. Throws
  /// (with a message for the user) if the coach can't be reached.
  Future<void> ask(String text) async {
    final messages = _ref.read(coachMessagesProvider.notifier);
    final history = _ref.read(coachMessagesProvider).where((m) => m.kind == CoachMessageKind.chat).toList();
    messages.upsert(CoachMessage(id: newId('coach'), at: DateTime.now(), fromUser: true, text: text));
    final reply = await _ref.read(coachServiceProvider).chat(buildContext(), history, text);
    messages.upsert(CoachMessage(id: newId('coach'), at: DateTime.now(), fromUser: false, text: reply));
  }

  void applyGoals(CoachMessage m) {
    final g = m.proposedGoals;
    if (g == null) return;
    var goals = MacroGoals(kcal: g['kcal']!, protein: g['protein']!, carbs: g['carbs']!, fat: g['fat']!);
    // Whatever the AI proposed, the hard safety floors apply.
    if (_ref.read(profileProvider) case final p?) goals = applySafety(goals, p);
    _ref.read(goalsProvider.notifier).set(goals);
    // Keep the message but mark the proposal as used.
    _ref
        .read(coachMessagesProvider.notifier)
        .upsert(
          CoachMessage(
            id: m.id,
            at: m.at,
            fromUser: m.fromUser,
            text: '${m.text}\n\n✅ New targets applied.',
            kind: m.kind,
            lifeCoach: m.lifeCoach,
            checkInId: m.checkInId,
          ),
        );
  }
}
