import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../services/social_auth.dart';
import 'consent.dart';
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

  late final _choices = ConsentChoices(ref.read(accountProvider).consent);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _choices.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate() || !_choices.complete) return;
    ref
        .read(accountProvider.notifier)
        .register(email: _email.text.trim(), name: _name.text.trim(), consent: _choices.toRecord());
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
            ConsentSection(choices: _choices),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: _choices,
              builder: (context, _) => FilledButton(
                key: const Key('registerButton'),
                onPressed: _choices.complete ? _submit : null,
                child: const Text('Create account'),
              ),
            ),
            ListenableBuilder(
              listenable: _choices,
              builder: (context, _) => _choices.complete
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Read and accept both documents and tick the two required consents to continue.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
