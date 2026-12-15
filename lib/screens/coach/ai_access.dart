import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/sync_controller.dart' show backendProvider;
import '../../data/providers.dart';
import '../../widgets/requires_registration.dart';
import 'ai_consent.dart';
import 'coach_screen.dart' show AiPaywallScreen;

/// For AI features outside the Coach tab (scanning a plate): they need an
/// account, the AI subscription and the AI consent, which the server checks
/// too. Asks for whatever is missing; true when the user may go ahead.
Future<bool> requireAi(BuildContext context, WidgetRef ref, {required String highlight}) async {
  if (!await requireAccount(context, ref, highlight: highlight)) return false;
  if (!ref.read(backendProvider).enabled) return true; // development builds
  if (!ref.read(accountProvider).premium) {
    if (!context.mounted) return false;
    final see = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('aiSubscriptionNeeded'),
        icon: const Icon(Icons.auto_awesome, size: 40),
        title: Text(highlight),
        content: const Text('This is part of the AI coach subscription.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('See the AI coach')),
        ],
      ),
    );
    if (see != true || !context.mounted) return false;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AiPaywallScreen()));
    if (!ref.read(accountProvider).premium) return false;
  }
  if (!context.mounted) return false;
  return askAiConsent(context, ref, source: highlight);
}
