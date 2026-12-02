import 'package:material_ui/material_ui.dart';

enum SocialProvider { apple, google }

class SocialIdentity {
  final SocialProvider provider;
  final String name;
  final String email;
  const SocialIdentity(this.provider, this.name, this.email);
}

/// Sign in with Apple / Google.
///
/// Production (Supabase Auth):
/// * Apple: `sign_in_with_apple` → `supabase.auth.signInWithIdToken(provider: OAuthProvider.apple, idToken: …)`;
///   needs the "Sign in with Apple" capability on the App ID and a Services ID for Android/web.
/// * Google: `google_sign_in` → `signInWithIdToken(provider: OAuthProvider.google, …)`;
///   needs iOS + Android OAuth client IDs and the reversed client ID URL scheme in Info.plist.
/// Apple requires Sign in with Apple whenever another social login is offered.
/// Even with a social login the user must still accept the Terms and give
/// health-data consent in the app.
abstract class SocialAuth {
  Future<SocialIdentity?> signIn(BuildContext context, SocialProvider provider);
}

/// Stand-in until the developer accounts are set up: simulates the system
/// sheet and returns the account the user confirms.
class MockSocialAuth implements SocialAuth {
  @override
  Future<SocialIdentity?> signIn(BuildContext context, SocialProvider provider) async {
    final apple = provider == SocialProvider.apple;
    final name = TextEditingController(text: '');
    final email = TextEditingController(text: apple ? 'xyz123@privaterelay.appleid.com' : '');
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(apple ? Icons.apple : Icons.g_mobiledata, size: 48),
            Text(
              apple ? 'Sign in with Apple' : 'Sign in with Google',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Demo: the real ${apple ? 'Apple' : 'Google'} sheet appears here once the developer account is connected.',
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: apple ? 'Email (can be hidden by Apple)' : 'Google account'),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue')),
          ],
        ),
      ),
    );
    if (ok != true || email.text.trim().isEmpty) return null;
    return SocialIdentity(provider, name.text.trim().isEmpty ? 'Me' : name.text.trim(), email.text.trim());
  }
}
