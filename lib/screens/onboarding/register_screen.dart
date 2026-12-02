import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/account.dart';
import '../../services/social_auth.dart';
import 'legal_texts.dart';
import 'questionnaire_screen.dart';

/// Registration with mandatory, scroll-to-accept Terms and Privacy Notice and
/// separate, granular consents. Pops `true` on success.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  SocialIdentity? _social;
  final SocialAuth _auth = MockSocialAuth();

  Future<void> _signInWith(SocialProvider p) async {
    final id = await _auth.signIn(context, p);
    if (id == null || !mounted) return;
    setState(() {
      _social = id;
      _name.text = id.name;
      _email.text = id.email;
    });
  }

  bool _termsRead = false;
  bool _privacyRead = false;
  bool _acceptTerms = false;
  bool _acceptHealth = false;
  bool _acceptAi = false;
  bool _acceptMarketing = false;

  bool get _canSubmit => _acceptTerms && _acceptHealth;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate() || !_canSubmit) return;
    ref
        .read(accountProvider.notifier)
        .register(
          email: _email.text.trim(),
          name: _name.text.trim(),
          consent: ConsentRecord(
            termsVersion: termsVersion,
            privacyVersion: privacyVersion,
            acceptedAt: DateTime.now().toUtc(),
            healthData: _acceptHealth,
            aiProcessing: _acceptAi,
            marketing: _acceptMarketing,
          ),
        );
    // Straight into the questionnaire; the caller already sees success.
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const QuestionnaireScreen()), result: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_social == null) ...[
              FilledButton.icon(
                key: const Key('signInApple'),
                style: FilledButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                icon: const Icon(Icons.apple),
                label: const Text('Continue with Apple'),
                onPressed: () => _signInWith(SocialProvider.apple),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('signInGoogle'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Text(
                  'G',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF4285F4)),
                ),
                label: const Text('Continue with Google'),
                onPressed: () => _signInWith(SocialProvider.google),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or with email', style: Theme.of(context).textTheme.labelMedium),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
            ] else
              Card(
                child: ListTile(
                  leading: Icon(_social!.provider == SocialProvider.apple ? Icons.apple : Icons.account_circle),
                  title: Text('Signed in with ${_social!.provider == SocialProvider.apple ? 'Apple' : 'Google'}'),
                  subtitle: Text('${_social!.email}\nAccept the terms below to finish.'),
                  isThreeLine: true,
                  trailing: TextButton(onPressed: () => setState(() => _social = null), child: const Text('Change')),
                ),
              ),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Enter your name' : null,
            ),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) =>
                  v != null && RegExp(r'^\S+@\S+\.\S+$').hasMatch(v.trim()) ? null : 'Enter a valid email',
            ),
            if (_social == null)
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => v != null && v.length >= 8 ? null : 'At least 8 characters',
              ),
            const SizedBox(height: 24),
            Text('Terms and Conditions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ScrollToEndBox(
              key: const Key('termsBox'),
              text: termsText,
              onReachedEnd: () => setState(() => _termsRead = true),
            ),
            const SizedBox(height: 16),
            Text('Privacy Notice', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ScrollToEndBox(
              key: const Key('privacyBox'),
              text: privacyText,
              onReachedEnd: () => setState(() => _privacyRead = true),
            ),
            if (!(_termsRead && _privacyRead))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Scroll to the end of both documents to accept.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            CheckboxListTile(
              key: const Key('acceptTerms'),
              value: _acceptTerms,
              onChanged: _termsRead && _privacyRead ? (v) => setState(() => _acceptTerms = v!) : null,
              title: const Text('I accept the Terms and Conditions and have read the Privacy Notice (required)'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              key: const Key('acceptHealth'),
              value: _acceptHealth,
              onChanged: (v) => setState(() => _acceptHealth = v!),
              title: const Text(
                'I explicitly consent to the processing of my health data (measurements, photos, food and activity) to provide tracking (required)',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _acceptAi,
              onChanged: (v) => setState(() => _acceptAi = v!),
              title: const Text('Send my data and photos to the AI provider for coaching feedback (optional)'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _acceptMarketing,
              onChanged: (v) => setState(() => _acceptMarketing = v!),
              title: const Text('Send me tips and offers by email (optional)'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('registerButton'),
              onPressed: _canSubmit ? _submit : null,
              child: const Text('Create account'),
            ),
          ],
        ),
      ),
    );
  }
}

/// A fixed-height scrollable text box that reports when the user has
/// scrolled to the bottom.
class ScrollToEndBox extends StatefulWidget {
  const ScrollToEndBox({super.key, required this.text, required this.onReachedEnd});

  final String text;
  final VoidCallback onReachedEnd;

  @override
  State<ScrollToEndBox> createState() => _ScrollToEndBoxState();
}

class _ScrollToEndBoxState extends State<ScrollToEndBox> {
  final _controller = ScrollController();
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_check);
    // Short text that fits without scrolling counts as read.
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_reported || !_controller.hasClients) return;
    final p = _controller.position;
    if (p.pixels >= p.maxScrollExtent - 8) {
      _reported = true;
      widget.onReachedEnd();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _controller,
          padding: const EdgeInsets.all(12),
          child: Text(widget.text),
        ),
      ),
    );
  }
}
