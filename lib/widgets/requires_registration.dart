import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../screens/onboarding/consent.dart';
import '../screens/onboarding/register_screen.dart';

/// Shows [child] only for registered users who accepted the current terms
/// and consented to health data processing.
class RequiresRegistration extends ConsumerWidget {
  const RequiresRegistration({super.key, required this.feature, required this.child});

  final String feature;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    if (account.canTrack) return child;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              'Create a free account to use $feature',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              account.isRegistered
                  ? 'Please accept the updated Terms, Privacy Notice and data and photo consents.'
                  : 'Your data is stored securely and you can delete it at any time.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => account.isRegistered
                  ? ensureDataConsent(context, ref, source: 'updated terms')
                  : Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: Text(account.isRegistered ? 'Review and accept' : 'Create account'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings entry point used in every tab's app bar.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Settings',
    icon: const Icon(Icons.account_circle_outlined),
    onPressed: () => Navigator.of(context).pushNamed('/settings'),
  );
}
