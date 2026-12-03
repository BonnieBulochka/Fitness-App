import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/backend.dart';
import '../../backend/sync_controller.dart';
import '../../data/providers.dart';
import 'email_code_screen.dart';

/// Signs in with a code sent by email (no passwords) and brings the
/// account's data to this phone. Anything already entered here is kept and
/// merged. A new email gets a new cloud account. Pops `true` on success.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: ref.read(accountProvider).email ?? '');
  bool _busy = false;

  static const _what = BackendConfig.emailCodes ? 'code' : 'sign-in link';

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_busy || !_form.currentState!.validate()) return;
    final email = _email.text.trim().toLowerCase();
    final sync = ref.read(syncProvider.notifier);
    final name = ref.read(accountProvider).displayName;
    setState(() => _busy = true);
    try {
      await sync.sendCode(email, name: name);
    } on BackendException catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EmailCodeScreen(
          email: email,
          resend: () => sync.sendCode(email, name: name),
          verify: (code) => sync.verifyCode(email, code),
        ),
      ),
    );
    if (ok == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final local = ref.watch(accountProvider).isRegistered;
    return Scaffold(
      appBar: AppBar(title: Text(local ? 'Turn on cloud sync' : 'Sign in')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              local
                  ? 'We\'ll email you a $_what. Then everything on this phone is backed up and you can use it on '
                        'other phones.'
                  : 'Enter your email and we\'ll send you a $_what: no password needed. Your diary, workouts and '
                        'progress come to this phone, and anything you already entered here is kept.',
              style: t.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('signInEmail'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) =>
                  v != null && RegExp(r'^\S+@\S+\.\S+$').hasMatch(v.trim()) ? null : 'Enter a valid email',
              onFieldSubmitted: (_) => _continue(),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('signInButton'),
              onPressed: _busy ? null : _continue,
              child: _busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(BackendConfig.emailCodes ? 'Email me a code' : 'Email me a sign-in link'),
            ),
          ],
        ),
      ),
    );
  }
}
