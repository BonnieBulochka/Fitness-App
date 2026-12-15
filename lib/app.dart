import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'backend/sync_controller.dart';
import 'data/providers.dart';
import 'services/community_recipes.dart';
import 'services/subscription.dart';
import 'services/coach_controller.dart';
import 'services/health_sync.dart';
import 'services/notification_service.dart';
import 'theme.dart';
import 'widgets/keyboard_done_bar.dart';
import 'screens/coach/coach_screen.dart';
import 'screens/diary/diary_screen.dart';
import 'screens/onboarding/terms_gate.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'widgets/requires_registration.dart';
import 'screens/progress/progress_screen.dart';
import 'screens/library/library_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/workouts/workouts_screen.dart';

class OnboardedNotifier extends Notifier<bool> {
  static const _key = 'onboarded';
  @override
  bool build() => ref.read(localStoreProvider).readObject(_key) != null;
  void done() {
    ref.read(localStoreProvider).writeObject(_key, {'at': DateTime.now().toIso8601String()});
    state = true;
  }
}

final onboardedProvider = NotifierProvider<OnboardedNotifier, bool>(OnboardedNotifier.new);

/// Light / dark / follow the phone. Dark by default: it suits the neon style.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';
  @override
  ThemeMode build() {
    final j = ref.read(localStoreProvider).readObject(_key);
    return j == null ? ThemeMode.dark : ThemeMode.values.byName(j['mode'] as String);
  }

  void set(ThemeMode m) {
    state = m;
    ref.read(localStoreProvider).writeObject(_key, {'mode': m.name});
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class FitnessApp extends ConsumerWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarded = ref.watch(onboardedProvider);
    // Terms, privacy and the data consent, all asked on first launch.
    final consented = ref.watch(accountProvider.select((a) => a.hasMandatoryConsents));
    // Starts cloud sync (does nothing when the cloud isn't configured).
    ref.watch(syncProvider.select((s) => s.enabled));
    return MaterialApp(
      title: 'BonniFit',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      builder: (context, child) => KeyboardDoneBar(child: child!),
      home: !consented
          ? const TermsGateScreen()
          : onboarded
          ? const HomeShell()
          : const WelcomeScreen(),
      routes: {'/settings': (_) => const SettingsScreen()},
    );
  }
}

/// Applies the weekly check-in reminder setting (registered users only).
Future<void> syncCheckInReminder(WidgetRef ref) async {
  final r = ref.read(checkInReminderProvider);
  final n = NotificationService.instance;
  if (ref.read(accountProvider).canTrack && r.enabled) {
    await n.requestPermission();
    await n.scheduleWeeklyCheckIn(weekday: r.weekday, hour: r.hour, minute: r.minute);
  } else {
    await n.cancelWeeklyCheckIn();
  }
}

/// Guests who log data get a weekly reminder that it lives only on this
/// phone; it stops once they register.
Future<void> syncSignUpReminder(WidgetRef ref) async {
  final a = ref.read(accountProvider);
  final n = NotificationService.instance;
  final store = ref.read(localStoreProvider);
  if (a.isRegistered || !a.hasDataConsent) {
    if (store.readObject(signUpReminderKey) != null) {
      store.writeObject(signUpReminderKey, null);
      await n.cancelSignUpReminder();
    }
    return;
  }
  // Scheduled once (two days later at 19:00, then weekly), not pushed back
  // every time the app opens.
  if (store.readObject(signUpReminderKey) != null) return;
  final now = DateTime.now();
  final first = DateTime(now.year, now.month, now.day + 2, 19);
  store.writeObject(signUpReminderKey, {'first': first.toIso8601String()});
  await n.requestPermission();
  await n.scheduleSignUpReminder(first);
}

const signUpReminderKey = 'signup_reminder';

const signUpPromptKey = 'signup_nudge';
const signUpPromptEvery = Duration(days: 3);

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // iOS stops a request when the app is left: pick the assessment up again.
    _life = AppLifecycleListener(onResume: () => ref.read(coachControllerProvider).reviewPendingCheckIn());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      syncCheckInReminder(ref);
      ref.read(coachControllerProvider).reviewPendingCheckIn();
      ref.read(healthSyncProvider.notifier).run();
      // Listen for store purchases (renewals, interrupted purchases) and
      // re-check the AI subscription with the server.
      ref.read(subscriptionProvider.notifier).refresh();
      _maybePromptSignUp();
      syncSignUpReminder(ref);
      // Recipes shared while offline are published now.
      ref.read(communityRecipesProvider.notifier).publishPending();
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  /// Guests are reminded of what an account adds: once at the start, then
  /// at most every 3 days.
  Future<void> _maybePromptSignUp() async {
    if (ref.read(accountProvider).isRegistered) return;
    final store = ref.read(localStoreProvider);
    final last = store.readObject(signUpPromptKey)?['at'] as String?;
    if (last != null && DateTime.now().difference(DateTime.parse(last)) < signUpPromptEvery) return;
    store.writeObject(signUpPromptKey, {'at': DateTime.now().toIso8601String()});
    if (mounted) await showSignUpPrompt(context);
  }

  static const _pages = [DiaryScreen(), WorkoutsScreen(), ProgressScreen(), LibraryScreen(), CoachScreen()];

  @override
  Widget build(BuildContext context) {
    // Signed in to an account (on this phone or after changing phones): ask
    // the server for its subscription, which may have been bought elsewhere.
    ref.listen(syncProvider.select((s) => s.user?.id), (was, now) {
      if (now != null && now != was) ref.read(subscriptionProvider.notifier).refresh();
    });
    // Registering (or giving the data consent) starts or stops the reminder.
    ref.listen(accountProvider.select((a) => (a.isRegistered, a.hasDataConsent)), (_, _) => syncSignUpReminder(ref));
    // A new AI coach assessment: a pop-up that takes the user to it.
    ref.listen(assessmentReadyProvider, (_, m) async {
      if (m == null) return;
      ref.read(assessmentReadyProvider.notifier).set(null);
      final see = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          key: const Key('assessmentReady'),
          icon: const Icon(Icons.auto_awesome, size: 40),
          title: const Text(assessmentReadyTitle),
          content: const Text(assessmentReadyBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Later')),
            FilledButton(
              key: const Key('seeAssessment'),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('See my progress'),
            ),
          ],
        ),
      );
      if (see == true && mounted) setState(() => _index = 4);
    });
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant),
            label: 'Food',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.psychology_outlined),
            selectedIcon: Icon(Icons.psychology),
            label: 'Coach',
          ),
        ],
      ),
    );
  }
}
