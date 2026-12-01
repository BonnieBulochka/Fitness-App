import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/coach.dart';

const _faq = <(String, String)>[
  (
    'How is my starting calorie target calculated?',
    'From your age, height, weight, sex and activity (Mifflin–St Jeor), adjusted for your goal. Your coach fine-tunes it every week.',
  ),
  (
    'My steps or workouts from the watch don\'t show up',
    'Open Settings → Connect Apple Health / Health Connect and allow steps, active energy and workouts. Then tap the sync icon on the steps card.',
  ),
  (
    'How do I cancel the AI coach subscription?',
    'Subscriptions are managed by Apple / Google: iPhone Settings → your name → Subscriptions, or Google Play → Payments & subscriptions.',
  ),
  (
    'When does my coach review my check-in?',
    'On your check-in day, as soon as your weight, waist and front/side/back photos are in. You get a notification when the review is ready.',
  ),
  ('Can I export my data?', 'Yes – Progress → share icon → choose a week or month → PDF report or CSV files.'),
  ('How do I delete my account?', 'Settings → Delete account and all data. This erases everything permanently.'),
];

/// FAQ first (answers most questions instantly), then a chat with a human.
///
/// Production: the chat is a support platform with a Flutter SDK, e.g. Crisp
/// (EU-hosted, GDPR-friendly, shared inbox, email fallback, chatbot/FAQ,
/// free tier) – the user's id and plan are passed so agents see context.
/// This PoC keeps the conversation on the device with an automatic reply.
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _input = TextEditingController();

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    final n = ref.read(supportMessagesProvider.notifier);
    final first = ref.read(supportMessagesProvider).where((m) => m.fromUser).isEmpty;
    n.upsert(CoachMessage(id: newId('support'), at: DateTime.now(), fromUser: true, text: text));
    if (first) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      n.upsert(
        CoachMessage(
          id: newId('support'),
          at: DateTime.now(),
          fromUser: false,
          text:
              'Thanks for reaching out! 💬 A member of our team will reply here, usually within a few hours '
              '(Mon–Fri 9:00–18:00 CET). You\'ll get a notification when we answer.',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final messages = ref.watch(supportMessagesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Quick answers', style: t.textTheme.titleMedium),
                Card(
                  child: Column(
                    children: [
                      for (final (q, a) in _faq)
                        ExpansionTile(
                          title: Text(q),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          children: [Align(alignment: Alignment.centerLeft, child: Text(a))],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Chat with us', style: t.textTheme.titleMedium),
                if (messages.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Didn\'t find your answer? Write to us below – a real person replies.'),
                  ),
                for (final m in messages)
                  Align(
                    alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 300),
                      decoration: BoxDecoration(
                        color: m.fromUser ? t.colorScheme.primary : t.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(m.text, style: TextStyle(color: m.fromUser ? t.colorScheme.onPrimary : null)),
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
                      key: const Key('supportInput'),
                      controller: _input,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a message',
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton.filled(icon: const Icon(Icons.send), onPressed: _send),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
