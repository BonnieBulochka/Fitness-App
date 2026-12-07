import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'consent.dart';
import 'legal_texts.dart';

/// First launch (and after the documents change, or after the data consent
/// was withdrawn): the Terms and Conditions and the Privacy Policy must be
/// read and accepted, and the processing of personal and health data
/// (photos included) agreed to, before the app can be used, with or without
/// an account. This is the only place these are asked; the AI coach asks
/// separately when subscribing. Each answer goes into the consent log with
/// the document version.
class TermsGateScreen extends ConsumerStatefulWidget {
  const TermsGateScreen({super.key});

  @override
  ConsumerState<TermsGateScreen> createState() => _TermsGateScreenState();
}

class _TermsGateScreenState extends ConsumerState<TermsGateScreen> {
  late bool _terms = ref.read(accountProvider).hasTermsAccepted;
  late bool _privacy = _terms;
  bool _data = false;

  Future<void> _read(String title, String text, void Function() accepted) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LegalDocumentScreen(title: title, text: text),
      ),
    );
    if (ok == true) setState(accepted);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final consent = ref.watch(accountProvider).consent;
    final title = consent == null
        ? 'Welcome!'
        : consent.termsCurrent
        ? 'Your consent is needed'
        : 'Our terms have changed';
    Widget doc(Key key, String title, bool done, VoidCallback onTap) => Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        key: key,
        onTap: onTap,
        leading: Icon(
          done ? Icons.check_circle : Icons.description_outlined,
          color: done ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant,
        ),
        title: Text(title),
        subtitle: Text(done ? 'Read and accepted' : 'Tap to read and accept'),
        trailing: done ? null : FilledButton.tonal(onPressed: onTap, child: const Text('Read')),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.asset('assets/icon/bonnie.png', width: 96, height: 96),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Before you start, please read and accept our Terms and Conditions and our Privacy Policy, '
              'and agree to the processing of your data. This applies whether or not you create an account.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            doc(
              const Key('gateTerms'),
              'Terms and Conditions',
              _terms,
              () => _read('Terms and Conditions', termsText, () => _terms = true),
            ),
            doc(
              const Key('gatePrivacy'),
              'Privacy Policy',
              _privacy,
              () => _read('Privacy Policy', privacyText, () => _privacy = true),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('acceptDataProcessing'),
              value: _data,
              onChanged: (v) => setState(() => _data = v!),
              title: const Text(
                'I consent to the processing of my personal and health data – body measurements, food, workouts, '
                'activity and the progress, meal and profile photos I add – to provide tracking in this app. '
                'Photos stay private and are never shared. Required',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            Text(
              'Your answers are recorded with the date, time and document version. You can see them in '
              'Settings → Consent log and withdraw your consent in Settings → Privacy. Sharing your data with '
              'our AI provider is asked separately, only if you subscribe to the AI coach.',
              style: t.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: FilledButton(
            key: const Key('acceptTermsGate'),
            onPressed: _terms && _privacy && _data ? () => ref.read(accountProvider.notifier).acceptTerms() : null,
            child: const Text('Accept and continue'),
          ),
        ),
      ),
    );
  }
}
