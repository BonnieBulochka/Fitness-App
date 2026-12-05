import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'consent.dart';
import 'legal_texts.dart';

/// First launch (and after the documents change): the Terms and Conditions
/// and the Privacy Policy must be read and accepted before the app can be
/// used, with or without an account. Each acceptance goes into the consent
/// log with the document version.
class TermsGateScreen extends ConsumerStatefulWidget {
  const TermsGateScreen({super.key});

  @override
  ConsumerState<TermsGateScreen> createState() => _TermsGateScreenState();
}

class _TermsGateScreenState extends ConsumerState<TermsGateScreen> {
  bool _terms = false;
  bool _privacy = false;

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
    final updated = ref.watch(accountProvider).consent != null;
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
            Text(
              updated ? 'Our terms have changed' : 'Welcome!',
              textAlign: TextAlign.center,
              style: t.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Before you start, please read and accept our Terms and Conditions and our Privacy Policy. '
              'They apply whether or not you create an account.',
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
            Text(
              'Your acceptance is recorded with the date, time and document version. You can see it in '
              'Settings → Consent log. We ask separately before storing any health data or photos.',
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
            onPressed: _terms && _privacy ? () => ref.read(accountProvider.notifier).acceptTerms() : null,
            child: const Text('Accept and continue'),
          ),
        ),
      ),
    );
  }
}
