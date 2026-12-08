import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/backend.dart';
import '../../backend/sync_controller.dart';

/// "Check your email". Two kinds of email, see [BackendConfig.emailCodes]:
/// * link (Supabase's built-in email): the user taps "Sign in" in the email
///   on this phone, the app opens, signs in, and this screen closes itself;
/// * code: the user types the code, [verify] checks it.
/// Pops `true` once signed in. [resend] asks for a new email.
class EmailCodeScreen extends ConsumerStatefulWidget {
  const EmailCodeScreen({
    super.key,
    required this.email,
    required this.verify,
    required this.resend,
    this.codes = BackendConfig.emailCodes,
  });

  final String email;
  final bool codes;
  final Future<void> Function(String code) verify;
  final Future<void> Function() resend;

  @override
  ConsumerState<EmailCodeScreen> createState() => _EmailCodeScreenState();
}

class _EmailCodeScreenState extends ConsumerState<EmailCodeScreen> {
  bool _done = false;

  void _close() {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pop(true);
  }

  static const cooldown = 60;
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;
  int _wait = cooldown;
  Timer? _timer;
  StreamSubscription<BackendUser?>? _auth;

  /// The link signed in. When the phone already had this account's cloud
  /// session, that changes nothing for the sync, so the sync status alone
  /// would never tell this screen to close.
  bool _linkSignedIn = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
    // Supabase replays earlier auth events to a new listener: only the
    // latest one counts, and only for the email the link went to.
    _auth = ref.read(backendProvider).userChanges.listen((u) {
      _linkSignedIn = u?.email?.toLowerCase() == widget.email.toLowerCase();
      _closeWhenSynced();
    });
  }

  void _closeWhenSynced() {
    final s = ref.read(syncProvider);
    if (!_linkSignedIn || _busy || s.busy || s.user?.email?.toLowerCase() != widget.email.toLowerCase()) return;
    if (s.lastSynced != null || s.error != null) _close();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _wait = cooldown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _wait--);
      if (_wait <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _auth?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();
    if (_busy) return;
    if (code.length < 6) {
      setState(() => _error = 'Enter the whole code from the email.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.verify(code);
      _close();
    } on BackendException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  Future<void> _resend() async {
    try {
      await widget.resend();
      _startCooldown();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('New ${widget.codes ? 'code' : 'link'} sent to ${widget.email}.')));
      }
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    ref.listen(syncProvider.select((s) => s.signedIn && (s.lastSynced != null || s.error != null)), (_, ready) {
      if (ready && !_busy) _close();
    });
    ref.listen(syncProvider.select((s) => s.busy), (_, _) => _closeWhenSynced());
    if (!widget.codes) return _linkBody(t);
    return Scaffold(
      appBar: AppBar(title: const Text('Check your email')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(Icons.mark_email_unread_outlined, size: 56, color: t.colorScheme.primary),
          const SizedBox(height: 12),
          Text('We sent a code to\n${widget.email}', textAlign: TextAlign.center, style: t.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Type it here. It works once and expires after a while. Check spam if it isn\'t there.',
            textAlign: TextAlign.center,
            style: t.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          TextField(
            key: const Key('otpCode'),
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
            textAlign: TextAlign.center,
            style: t.textTheme.headlineMedium?.copyWith(letterSpacing: 8),
            decoration: InputDecoration(hintText: '••••••', errorText: _error),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('verifyCode'),
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Continue'),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('resendCode'),
            onPressed: _wait > 0 || _busy ? null : _resend,
            child: Text(_wait > 0 ? 'Send a new code in $_wait s' : 'Send a new code'),
          ),
        ],
      ),
    );
  }

  Widget _linkBody(ThemeData t) {
    final signingIn = ref.watch(syncProvider.select((s) => s.signedIn));
    return Scaffold(
      appBar: AppBar(title: const Text('Check your email')),
      body: ListView(
        key: const Key('linkSent'),
        padding: const EdgeInsets.all(16),
        children: [
          Icon(Icons.mark_email_unread_outlined, size: 56, color: t.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            'We sent a sign-in link to\n${widget.email}',
            textAlign: TextAlign.center,
            style: t.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, step) in [
                    'Open the email "Your sign-in link" on this iPhone (check spam too).',
                    'Tap "Sign in" in the email.',
                    'The app opens and signs you in. This screen closes by itself.',
                  ].indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(radius: 11, child: Text('${i + 1}', style: t.textTheme.labelSmall)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(step, style: t.textTheme.bodyMedium)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The link works once, only on this iPhone, and expires after an hour. '
            'Opened it on a computer? Ask for a new one and open it here.',
            textAlign: TextAlign.center,
            style: t.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 10),
              Flexible(child: Text(signingIn ? 'Signed in, bringing your data…' : 'Waiting for you to tap the link…')),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          TextButton(
            key: const Key('resendCode'),
            onPressed: _wait > 0 ? null : _resend,
            child: Text(_wait > 0 ? 'Send a new link in $_wait s' : 'Send a new link'),
          ),
        ],
      ),
    );
  }
}
