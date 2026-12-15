import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

/// The one consent asked after first launch: sending data to the AI
/// provider. Shown when subscribing to the AI coach (and when the consent is
/// given again after a withdrawal), with what the AI coach does with the
/// data. Records the consent and returns true if the user agrees.
Future<bool> askAiConsent(BuildContext context, WidgetRef ref, {required String source}) async {
  final consent = ref.read(accountProvider).consent;
  if (consent == null) return false;
  if (ref.read(aiConsentProvider)) return true;
  final ok = await showDialog<bool>(context: context, builder: (_) => const _AiConsentDialog());
  if (ok != true) return false;
  ref.read(accountProvider.notifier).grantAiProcessing(source: source);
  return true;
}

class _AiConsentDialog extends StatefulWidget {
  const _AiConsentDialog();

  @override
  State<_AiConsentDialog> createState() => _AiConsentDialogState();
}

class _AiConsentDialogState extends State<_AiConsentDialog> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('aiCoachIntro'),
      icon: const Icon(Icons.auto_awesome, size: 40),
      title: const Text('How your AI coach works'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Every week, after your check-in, the AI coach:\n\n'
              '• compares your new front, side and back photos with your previous ones\n'
              '• analyses the changes together with everything in the app: workouts, food log, '
              'steps and workouts from Apple Health, and your check-in answers and notes\n'
              '• explains what the changes mean and adjusts your plan for next week\n\n'
              'It also reads the photos of meals and food labels you choose to scan.\n\n'
              'To do this, your photos and data are sent to our AI provider, OpenAI (United States). They are used '
              'only for your coaching and never to train AI models. It is an AI, not a person, and not medical '
              'advice. We\'ll notify you when your assessment is ready.',
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('acceptAiProcessing'),
              value: _agreed,
              onChanged: (v) => setState(() => _agreed = v!),
              title: const Text(
                'I consent to my check-ins, photos, measurements, food log, workouts and activity data being sent '
                'to the AI provider for my coaching. I can withdraw this any time in Settings → Privacy.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Not now')),
        FilledButton(
          key: const Key('aiCoachIntroOk'),
          onPressed: _agreed ? () => Navigator.pop(context, true) : null,
          child: const Text('Agree and continue'),
        ),
      ],
    );
  }
}
