import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../backend/backend.dart';
import '../../data/providers.dart';
import '../../models/coach.dart';
import '../../services/coach_controller.dart';
import '../../services/subscription.dart';
import '../onboarding/consent.dart' show LegalDocumentScreen;
import '../onboarding/legal_texts.dart';
import '../../theme.dart';
import '../../widgets/requires_registration.dart';
import '../onboarding/questionnaire_screen.dart';

class CoachScreen extends ConsumerWidget {
  const CoachScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Coach'),
          actions: const [ProfileButton()],
          bottom: const TabBar(
            tabs: [
              Tab(key: Key('aiCoachTab'), icon: Icon(Icons.auto_awesome), text: 'AI coach'),
              Tab(key: Key('findCoachTab'), icon: Icon(Icons.groups_outlined), text: 'Live coach'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            RequiresRegistration(
              feature: 'the AI coach',
              highlight: 'AI coach',
              child: account.premium ? const _CoachBody() : const _Paywall(),
            ),
            // The coach marketplace (FindCoachView) opens later.
            const _LiveCoachComingSoon(),
          ],
        ),
      ),
    );
  }
}

class _LiveCoachComingSoon extends StatelessWidget {
  const _LiveCoachComingSoon();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      key: const Key('liveCoachSoon'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_outlined, size: 56, color: t.colorScheme.primary),
            const SizedBox(height: 12),
            Chip(label: const Text('Coming soon'), backgroundColor: t.colorScheme.primaryContainer),
            const SizedBox(height: 12),
            Text('Live coaching with real trainers', style: t.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Soon you\'ll be able to find a certified coach and train with them in the app. '
              'For now, the AI coach builds and adjusts your plan every week.',
              style: t.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Go to the AI coach'),
              onPressed: () => DefaultTabController.of(context).animateTo(0),
            ),
          ],
        ),
      ),
    );
  }
}

class _Paywall extends ConsumerWidget {
  const _Paywall();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.workspace_premium, size: 64, color: t.colorScheme.primary),
        const SizedBox(height: 12),
        Text('Your personal AI coach', textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text(
          'An AI coach that reviews your progress every week and adjusts your plan based on your own data.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        for (final f in const [
          'Starting plan from your goals and coach questionnaire: daily calories and macros, steps, water, '
              'cardio, a training split with focus exercises and matching programmes from the Library',
          'Weekly progress check: weight trend, body measurements, and your front, side and back photos '
              'compared with your last check-in',
          'Analysis of your logged food, workouts, cardio and steps (Apple Health / Health Connect), and '
              'the energy, sleep, stress and other ratings you give in your weekly check-in',
          'Explains what is driving your results, using your own data, and answers the notes you add to '
              'each check-in',
          'Adjusts your calorie and macro targets when your progress calls for it – apply them in one tap, '
              'always within safe limits',
          'A plan for next week: concrete changes to food, steps, cardio, sets, reps or weights',
          'Chat with your AI coach about your training, food or progress, answered from your data',
        ])
          ListTile(
            leading: Icon(Icons.check_circle, color: t.colorScheme.secondary),
            title: Text(f),
          ),
        const SizedBox(height: 16),
        const _SubscribeButtons(),
        const SizedBox(height: 8),
        Text(
          'BonniFit AI, auto-renewing monthly subscription. Payment is charged to your Apple ID or Google '
          'account. It renews every month at the same price unless you cancel at least 24 hours before the '
          'end of the period, in your App Store / Google Play account settings. '
          'AI feedback is not medical advice.',
          textAlign: TextAlign.center,
          style: t.textTheme.bodySmall,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LegalDocumentScreen(title: 'Terms and Conditions', text: termsText),
                ),
              ),
              child: const Text('Terms of Use'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LegalDocumentScreen(title: 'Privacy Policy', text: privacyText),
                ),
              ),
              child: const Text('Privacy Policy'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Shown once when the user subscribes: what the AI coach does with their
/// data each week. Returns false if they step back.
Future<bool> showAiCoachIntro(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const Key('aiCoachIntro'),
      icon: const Icon(Icons.auto_awesome, size: 40),
      title: const Text('How your AI coach works'),
      content: const SingleChildScrollView(
        child: Text(
          'Every week, after your check-in, the AI coach:\n\n'
          '• compares your new front, side and back photos with your previous ones\n'
          '• analyses the changes together with everything in the app: workouts, food log, '
          'steps and workouts from Apple Health, and your check-in answers and notes\n'
          '• explains what the changes mean and adjusts your plan for next week\n\n'
          'It is an AI, not a person, and not medical advice. Your photos and data are sent to our AI provider '
          'only for this, and are never used to train AI models. We\'ll notify you when your assessment is ready.',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
        FilledButton(
          key: const Key('aiCoachIntroOk'),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Got it – continue'),
        ),
      ],
    ),
  );
  return ok ?? false;
}

class _CoachBody extends ConsumerStatefulWidget {
  const _CoachBody();

  @override
  ConsumerState<_CoachBody> createState() => _CoachBodyState();
}

class _CoachBodyState extends ConsumerState<_CoachBody> {
  bool _busy = false;
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // First visit: give a review straight away instead of an empty screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Quietly: the tab is built in the background when the app opens, so
      // an error here (offline, not signed in) would pop up out of nowhere.
      if (ref.read(coachMessagesProvider).isEmpty && ref.read(checkInsProvider).isNotEmpty) {
        _run(() => ref.read(coachControllerProvider).weeklyReview(), quiet: true);
      }
    });
  }

  Future<void> _run(Future<void> Function() body, {bool quiet = false}) async {
    setState(() => _busy = true);
    try {
      await body();
    } catch (e) {
      if (mounted && !quiet) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 6),
            content: Text('Your coach couldn\'t answer: ${e is BackendException ? e.message : e}'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _review() => _run(() => ref.read(coachControllerProvider).weeklyReview());

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    await _run(() => ref.read(coachControllerProvider).ask(text));
  }

  @override
  Widget build(BuildContext context) {
    final aiConsent = ref.watch(accountProvider).consent?.aiProcessing ?? false;
    if (!aiConsent) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'The AI coach needs your consent to send your check-ins, photos and logs to our AI provider.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  final c = ref.read(accountProvider).consent!;
                  ref.read(accountProvider.notifier).updateConsent(c.copyWith(aiProcessing: true), source: 'AI coach');
                },
                child: const Text('I consent'),
              ),
            ],
          ),
        ),
      );
    }

    final all = ref.watch(coachMessagesProvider);
    final visible = all;
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              if (!(ref.watch(profileProvider)?.coachIntakeDone ?? false))
                Card(
                  child: ListTile(
                    key: const Key('coachIntake'),
                    leading: Icon(Icons.assignment_ind, color: Theme.of(context).colorScheme.primary),
                    title: const Text('Tell your coach about you'),
                    subtitle: const Text(
                      '5 minutes: focus areas, training, recovery and nutrition → your personal plan',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const QuestionnaireScreen(coach: true))),
                  ),
                ),
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Submit your weekly check-in and I\'ll reply with a full assessment. Or ask me anything below – '
                    'training, food, motivation, habits.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final m in visible)
                m.kind == CoachMessageKind.weeklyReview ? _ReviewCard(message: m) : _Bubble(message: m),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Align(alignment: Alignment.centerLeft, child: Text('Coach is typing…')),
                ),
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Get a review of my week now'),
                  onPressed: _busy ? null : _review,
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Ask your coach',
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                IconButton.filled(icon: const Icon(Icons.send), onPressed: _busy ? null : _send),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Renders the coach's light markup: "## " headings and "• " bullets.
class _RichCoachText extends StatelessWidget {
  const _RichCoachText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in text.split('\n'))
          if (line.startsWith('## '))
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: Text(line.substring(3), style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary)),
            )
          else if (line.isEmpty)
            const SizedBox(height: 4)
          else
            Text(line),
      ],
    );
  }
}

class _ReviewCard extends ConsumerWidget {
  const _ReviewCard({required this.message});
  final CoachMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.pink.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text('Weekly review', style: t.textTheme.titleMedium)),
                Text(DateFormat.MMMd().format(message.at), style: t.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 8),
            _RichCoachText(message.text),
            if (message.proposedGoals != null) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.check),
                label: Text('Apply new targets: ${message.proposedGoals!['kcal']!.round()} kcal'),
                onPressed: () => ref.read(coachControllerProvider).applyGoals(message),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final CoachMessage message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mine = message.fromUser;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine ? cs.primary : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Text(message.text, style: TextStyle(color: mine ? cs.onPrimary : null)),
      ),
    );
  }
}

/// Hides debug-only controls in debug builds used for store screenshots:
/// `flutter build ios --simulator --dart-define=SCREENSHOT_MODE=true`.
const _screenshotMode = bool.fromEnvironment('SCREENSHOT_MODE');

/// Subscribe and restore, with the store's price. After a successful
/// purchase the coach intake opens.
class _SubscribeButtons extends ConsumerStatefulWidget {
  const _SubscribeButtons();

  @override
  ConsumerState<_SubscribeButtons> createState() => _SubscribeButtonsState();
}

class _SubscribeButtonsState extends ConsumerState<_SubscribeButtons> {
  bool _askedForIntake = false;

  @override
  Widget build(BuildContext context) {
    final sub = ref.watch(subscriptionProvider);
    ref.listen(subscriptionProvider, (_, next) {
      final text = next.error ?? next.message;
      if (text != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    });
    ref.listen(accountProvider.select((a) => a.premium), (was, now) async {
      if (now && !_askedForIntake) {
        _askedForIntake = true;
        // Coach intake: focus areas, training, recovery, nutrition, check-in day.
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuestionnaireScreen(coach: true)));
      }
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          key: const Key('subscribeAi'),
          onPressed: sub.busy
              ? null
              : () async {
                  if (!await showAiCoachIntro(context)) return;
                  await ref.read(subscriptionProvider.notifier).buy();
                },
          child: sub.busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text('Subscribe – ${sub.displayPrice} / month'),
        ),
        TextButton(
          key: const Key('restoreAi'),
          onPressed: sub.busy ? null : () => ref.read(subscriptionProvider.notifier).restore(),
          child: const Text('Restore purchases'),
        ),
        if (kDebugMode && !_screenshotMode)
          TextButton(
            onPressed: () => ref.read(accountProvider.notifier).setPremium(true),
            child: const Text('Unlock on this phone (debug builds only)'),
          ),
      ],
    );
  }
}
