import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../services/coach_service.dart';
import '../../widgets/requires_registration.dart';

final coachServiceProvider = Provider<CoachService>((ref) => MockCoachService());

class CoachScreen extends ConsumerWidget {
  const CoachScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('AI coach'), actions: const [ProfileButton()]),
      body: RequiresRegistration(
        feature: 'the AI coach',
        child: account.premium ? const _CoachBody() : const _Paywall(),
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
        Text('AI coach', textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
        const SizedBox(height: 16),
        for (final f in const [
          'Weekly review of your check-ins, photos, food and activity',
          'Clear advice on what to change in your plan',
          'Chat with your AI fitness coach any time',
          'Optional life-coach conversations',
        ])
          ListTile(leading: const Icon(Icons.check_circle_outline), title: Text(f)),
        const SizedBox(height: 16),
        FilledButton(
          // PoC: toggles premium locally. Production: RevenueCat
          // Purchases.purchasePackage(...) and entitlement check.
          onPressed: () => ref.read(accountProvider.notifier).setPremium(true),
          child: const Text('Subscribe – €9.99 / month (demo)'),
        ),
        TextButton(onPressed: () {}, child: const Text('Restore purchases')),
        Text(
          'Subscription renews monthly until cancelled in your App Store / Google Play account. '
          'AI feedback is not medical advice.',
          textAlign: TextAlign.center,
          style: t.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _CoachBody extends ConsumerStatefulWidget {
  const _CoachBody();

  @override
  ConsumerState<_CoachBody> createState() => _CoachBodyState();
}

class _CoachBodyState extends ConsumerState<_CoachBody> {
  WeeklyReview? _review;
  bool _lifeCoach = false;
  final _input = TextEditingController();
  final _messages = <(bool fromUser, String text)>[];

  @override
  void initState() {
    super.initState();
    _loadReview();
  }

  Future<void> _loadReview() async {
    final weekAgo = dateOnly(DateTime.now()).subtract(const Duration(days: 7));
    final review = await ref
        .read(coachServiceProvider)
        .weeklyReview(
          CoachInput(
            checkIns: ref.read(checkInsProvider),
            lastWeekDiary: ref.read(diaryProvider).where((e) => !e.date.isBefore(weekAgo)).toList(),
            goals: ref.read(goalsProvider),
          ),
        );
    if (mounted) setState(() => _review = review);
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    setState(() => _messages.add((true, text)));
    final reply = await ref.read(coachServiceProvider).chat(text, lifeCoach: _lifeCoach);
    if (mounted) setState(() => _messages.add((false, reply)));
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
                  ref.read(accountProvider.notifier).updateConsent(c.copyWith(aiProcessing: true));
                },
                child: const Text('I consent'),
              ),
            ],
          ),
        ),
      );
    }
    final r = _review;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (r == null)
                const Center(child: CircularProgressIndicator())
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(r.headline, style: Theme.of(context).textTheme.titleMedium),
                            const Spacer(),
                            IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReview),
                          ],
                        ),
                        for (final o in r.observations) Text('• $o'),
                        const SizedBox(height: 8),
                        Text('Suggestions', style: Theme.of(context).textTheme.titleSmall),
                        for (final s in r.suggestions) Text('→ $s'),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Fitness coach')),
                  ButtonSegment(value: true, label: Text('Life coach')),
                ],
                selected: {_lifeCoach},
                onSelectionChanged: (s) => setState(() => _lifeCoach = s.first),
              ),
              for (final (fromUser, text) in _messages)
                Align(
                  alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: fromUser
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(text),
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
                    decoration: InputDecoration(
                      hintText: _lifeCoach ? 'Talk to your life coach' : 'Ask your coach',
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send), onPressed: _send),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
