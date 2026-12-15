import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../screens/onboarding/register_screen.dart';
import '../services/profile_photo.dart';

/// What a free account adds to the guest app.
const accountFeatures = <(IconData, String, String)>[
  (Icons.insights_outlined, 'Progress reports', 'PDF reports and a weekly check-in reminder'),
  (Icons.psychology_outlined, 'AI coach', 'Personal feedback on every check-in'),
  (Icons.auto_awesome, 'AI food scanning', 'With the AI coach subscription: snap your plate and get the calories'),
  (
    Icons.cloud_done_outlined,
    'Backup and sync',
    'With the AI coach subscription: your data safe in the cloud and on every phone',
  ),
];

/// The list of account features, used on locked screens and in the
/// sign-up prompt.
class AccountFeatureList extends StatelessWidget {
  const AccountFeatureList({super.key, this.highlight});

  /// Title of the feature the user just tried, shown first.
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final items = [...accountFeatures]..sort((a, b) => (b.$2 == highlight ? 1 : 0) - (a.$2 == highlight ? 1 : 0));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (icon, title, text) in items)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: t.colorScheme.primary),
            title: Text(title, style: t.textTheme.titleSmall),
            subtitle: Text(text),
          ),
      ],
    );
  }
}

Future<void> openRegistration(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen()));

/// Shows [child] only for registered users. Guests see what an account unlocks.
class RequiresRegistration extends ConsumerWidget {
  const RequiresRegistration({super.key, required this.feature, required this.child, this.highlight});

  final String feature;
  final Widget child;

  /// Which entry of [accountFeatures] this screen is.
  final String? highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Registered users accepted every mandatory consent on first launch.
    if (ref.watch(accountProvider).isRegistered) return child;
    final t = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.lock_outline, size: 44),
        const SizedBox(height: 12),
        Text('Create a free account to use $feature', textAlign: TextAlign.center, style: t.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Everything else works without an account. With one you also get:',
          textAlign: TextAlign.center,
          style: t.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        AccountFeatureList(highlight: highlight),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => openRegistration(context), child: const Text('Create free account')),
      ],
    );
  }
}

/// "Enjoy everything: create an account". Shown to guests now and then.
Future<void> showSignUpPrompt(BuildContext context) => showDialog<void>(
  context: context,
  builder: (ctx) => AlertDialog(
    key: const Key('signUpPrompt'),
    title: const Text('Get the full app – free'),
    content: const SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You can use the app as a guest, but everything you log is stored only on this phone: if it is '
            'lost, broken or reset, your data may be gone for good.',
          ),
          SizedBox(height: 8),
          Text('Create a free account to also get:'),
          SizedBox(height: 8),
          AccountFeatureList(),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Not now')),
      FilledButton(
        key: const Key('signUpFromPrompt'),
        onPressed: () {
          Navigator.pop(ctx);
          openRegistration(context);
        },
        child: const Text('Create free account'),
      ),
    ],
  ),
);

/// Settings entry point used in every tab's app bar: the profile picture
/// when there is one.
class ProfileButton extends ConsumerWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(profilePhotoFileProvider).value;
    return IconButton(
      tooltip: 'Settings',
      icon: photo == null
          ? const Icon(Icons.account_circle_outlined)
          : CircleAvatar(radius: 14, backgroundImage: FileImage(File(photo))),
      onPressed: () => Navigator.of(context).pushNamed('/settings'),
    );
  }
}

/// For actions (not screens) that need an account, e.g. AI food scanning.
/// Returns true when the user may go ahead.
Future<bool> requireAccount(BuildContext context, WidgetRef ref, {required String highlight}) async {
  if (ref.read(accountProvider).isRegistered) return true;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$highlight needs a free account',
              key: const Key('accountNeeded'),
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            AccountFeatureList(highlight: highlight),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                openRegistration(context);
              },
              child: const Text('Create free account'),
            ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Not now')),
          ],
        ),
      ),
    ),
  );
  return false;
}
