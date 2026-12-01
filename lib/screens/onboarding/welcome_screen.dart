import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../data/demo_data.dart';
import 'register_screen.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: Image.asset('assets/icon/bonnie.png', width: 140, height: 140),
                ),
              ),
              const SizedBox(height: 16),
              Text('Fitness App', textAlign: TextAlign.center, style: t.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Food, workouts, progress and coaching in one place.',
                textAlign: TextAlign.center,
                style: t.textTheme.bodyLarge,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () async {
                  final ok = await Navigator.of(context)
                      .push<bool>(MaterialPageRoute(builder: (_) => const RegisterScreen()));
                  if (ok == true) ref.read(onboardedProvider.notifier).done();
                },
                child: const Text('Create account'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ref.read(onboardedProvider.notifier).done(),
                child: const Text('Continue as guest'),
              ),
              if (kDebugMode)
                TextButton(onPressed: () => loadDemoAccount(ref), child: const Text('Try demo account (debug only)')),
              const SizedBox(height: 8),
              Text(
                'As a guest you can browse foods, recipes and exercises and build workouts. '
                'Food logging, check-ins and tracking need an account.',
                textAlign: TextAlign.center,
                style: t.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
