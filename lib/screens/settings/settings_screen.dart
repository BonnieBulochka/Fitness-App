import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../app.dart';
import '../../backend/backend.dart';
import '../../backend/sync_controller.dart';
import '../../data/demo_data.dart';
import '../../data/providers.dart';
import '../../models/food.dart';
import '../../services/health_sync.dart';
import '../../services/nutrition_safety.dart';
import '../../services/profile_photo.dart';
import '../../services/community_recipes.dart';
import '../../services/subscription.dart';
import '../coach/ai_consent.dart';
import '../onboarding/consent.dart';
import '../onboarding/legal_texts.dart';
import '../onboarding/questionnaire_screen.dart';
import '../onboarding/register_screen.dart';
import '../onboarding/sign_in_screen.dart';
import 'consent_log_screen.dart';
import 'support_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    final goals = ref.watch(goalsProvider);
    final consent = account.consent;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            key: const Key('meTile'),
            leading: const _Avatar(),
            title: Text(account.displayName ?? (account.isRegistered ? account.email!.split('@').first : 'Guest')),
            subtitle: Text(account.email ?? 'Create a free account for check-ins, reports and the AI coach'),
            trailing: account.isRegistered
                ? null
                : FilledButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: const Text('Register'),
                  ),
          ),
          if (kDebugMode && !const bool.fromEnvironment('SCREENSHOT_MODE') && !account.isRegistered)
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: const Text('Load demo account'),
              subtitle: const Text('Debug only: signs in a sample user with data'),
              onTap: () {
                loadDemoAccount(ref);
                Navigator.of(context).pop();
              },
            ),
          const _CloudTile(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.track_changes),
            title: const Text('My goal, body & activity'),
            subtitle: Text(ref.watch(profileProvider)?.goal.label ?? 'Not filled in yet'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuestionnaireScreen())),
          ),
          if (account.canTrack && account.premium)
            ListTile(
              leading: const Icon(Icons.assignment_ind_outlined),
              title: const Text('AI coach questionnaire'),
              subtitle: Text(
                ref.watch(profileProvider)?.coachIntakeDone ?? false
                    ? 'Focus areas, training, workouts, recovery, nutrition, meals'
                    : 'Not filled in yet – your coach needs it',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuestionnaireScreen(coach: true))),
            ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Daily calories & macros'),
            subtitle: Text(
              '${goals.kcal.round()} kcal · P ${goals.protein.round()} g · C ${goals.carbs.round()} g · F ${goals.fat.round()} g',
            ),
            onTap: () => _editGoals(context, ref, goals),
          ),
          ListTile(
            key: const Key('activityGoals'),
            leading: const Icon(Icons.emoji_events_outlined),
            title: const Text('My activity goals'),
            subtitle: () {
              final a = ref.watch(activityGoalsProvider);
              return Text(
                '${a.steps} steps · ${(a.waterMl / 1000).toStringAsFixed(1)} L water · '
                '${a.workoutsPerWeek} workouts & ${a.cardioMinutesPerWeek} min cardio a week',
              );
            }(),
            onTap: () => _editActivityGoals(context, ref),
          ),
          const _HealthTile(),
          if (account.canTrack) const _ReminderTile(),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Appearance'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                ],
                selected: {ref.watch(themeModeProvider)},
                onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
              ),
            ),
          ),
          const SubscriptionTile(),
          const Divider(),
          Padding(
            key: const Key('privacySection'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text('Privacy', style: Theme.of(context).textTheme.titleSmall),
          ),
          if (consent != null) ...[
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Consents'),
              subtitle: Text(
                'Terms v${consent.termsVersion}, Privacy v${consent.privacyVersion}, '
                'accepted ${DateFormat.yMMMd().add_Hm().format(consent.acceptedAt.toLocal())}',
              ),
            ),
            const _HealthConsentTile(),
            if (consent.healthData)
              ListTile(
                key: const Key('withdrawHealthData'),
                leading: const Icon(Icons.health_and_safety_outlined),
                title: const Text('Processing of my health data'),
                subtitle: const Text('Given · tap to withdraw'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _withdrawHealthData(context, ref),
              ),
            SwitchListTile(
              secondary: const Icon(Icons.auto_awesome_outlined),
              title: const Text('AI processing of my data and photos'),
              value: ref.watch(aiConsentProvider),
              onChanged: (v) => v
                  ? askAiConsent(context, ref, source: 'settings – privacy')
                  : ref.read(accountProvider.notifier).updateConsent(consent.copyWith(aiProcessing: false)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.mail_outline),
              title: const Text('Marketing emails'),
              value: consent.marketing,
              onChanged: (v) => ref.read(accountProvider.notifier).updateConsent(consent.copyWith(marketing: v)),
            ),
          ],
          const _BlockedAuthorsTile(),
          ListTile(
            key: const Key('consentLog'),
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Consent log'),
            subtitle: Text('${ref.watch(consentLogProvider).length} recorded events'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ConsentLogScreen())),
          ),
          ListTile(
            key: const Key('support'),
            leading: const Icon(Icons.support_agent),
            title: const Text('Help & support'),
            subtitle: const Text('FAQ and chat with our team'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms and Conditions'),
            onTap: () => _showText(context, 'Terms and Conditions', termsText),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            onTap: () => _showText(context, 'Privacy Policy', privacyText),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
            title: Text(
              account.isRegistered ? 'Delete account and all data' : 'Delete all data on this device',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            subtitle: const Text('Withdraws all consents and erases your data permanently'),
            onTap: () => _confirmDelete(context, ref),
          ),
        ],
      ),
    );
  }

  void _showText(BuildContext context, String title, String text) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: LegalText(text)),
      ),
    ),
  );

  Future<void> _editActivityGoals(BuildContext context, WidgetRef ref) async {
    final a = ref.read(activityGoalsProvider);
    final steps = TextEditingController(text: '${a.steps}');
    final water = TextEditingController(text: (a.waterMl / 1000).toStringAsFixed(1));
    final workouts = TextEditingController(text: '${a.workoutsPerWeek}');
    final cardio = TextEditingController(text: '${a.cardioMinutesPerWeek}');
    Widget field(TextEditingController c, String label, String suffix) => TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, suffixText: suffix),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('My activity goals'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            field(steps, 'Steps per day', 'steps'),
            field(water, 'Water per day', 'L'),
            field(workouts, 'Workouts per week', ''),
            field(cardio, 'Cardio per week', 'min'),
            const SizedBox(height: 8),
            const Text('You get a congratulation every time you reach one.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    int i(TextEditingController c, int fallback) => int.tryParse(c.text.trim()) ?? fallback;
    final litres = double.tryParse(water.text.trim().replaceAll(',', '.'));
    ref
        .read(activityGoalsProvider.notifier)
        .set(
          ActivityGoals(
            steps: i(steps, a.steps),
            waterMl: litres == null ? a.waterMl : (litres * 1000).round(),
            workoutsPerWeek: i(workouts, a.workoutsPerWeek),
            cardioMinutesPerWeek: i(cardio, a.cardioMinutesPerWeek),
          ),
        );
  }

  Future<void> _editGoals(BuildContext context, WidgetRef ref, MacroGoals g) async {
    String n(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
    final kcal = TextEditingController(text: n(g.kcal));
    final p = TextEditingController(text: n(g.protein));
    final c = TextEditingController(text: n(g.carbs));
    final f = TextEditingController(text: n(g.fat));
    Widget field(TextEditingController ctl, String label) => TextField(
      controller: ctl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Daily goals'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            field(kcal, 'Calories (kcal)'),
            field(p, 'Protein (g)'),
            field(c, 'Carbs (g)'),
            field(f, 'Fat (g)'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    double v(TextEditingController t, double fallback) =>
        double.tryParse(t.text.trim().replaceAll(',', '.')) ?? fallback;
    var goals = MacroGoals(kcal: v(kcal, g.kcal), protein: v(p, g.protein), carbs: v(c, g.carbs), fat: v(f, g.fat));
    final profile = ref.read(profileProvider);
    final min = profile == null ? minKcalFemale : safeMinimumKcal(profile);
    if (goals.kcal < min && context.mounted) {
      final useSafe = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.health_and_safety_outlined),
          title: const Text('That\'s below a safe minimum'),
          content: Text(
            '${goals.kcal.round()} kcal is below the safe minimum of ${min.round()} kcal for you. Eating this little '
            'without medical supervision can harm your health and slow your progress.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep mine')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Use ${min.round()} kcal')),
          ],
        ),
      );
      if (useSafe == null) return;
      if (useSafe) {
        goals = MacroGoals(
          kcal: min,
          protein: goals.protein,
          fat: goals.fat,
          carbs: ((min - goals.protein * 4 - goals.fat * 9) / 4).clamp(0.0, double.infinity).roundToDouble(),
        );
      }
    }
    ref.read(goalsProvider.notifier).set(goals);
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete everything?'),
        content: Text(
          ref.read(syncProvider).signedIn
              ? 'This permanently deletes your account in the cloud and on this phone: logs, check-ins and photos. '
                    'Only the record of your consents is kept, as the law requires.'
              : 'This permanently deletes your account, logs, check-ins and photos.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(syncProvider.notifier).deleteAccount();
    } on BackendException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Nothing was deleted: ${e.message}')));
      }
      return;
    }
    // The picture file goes too.
    await ref.read(profilePhotoProvider.notifier).clear();
    ref.invalidate(onboardedProvider);
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }
}

class _ReminderTile extends ConsumerWidget {
  const _ReminderTile();

  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(checkInReminderProvider);
    final time = TimeOfDay(hour: r.hour, minute: r.minute);
    void save(CheckInReminder next) {
      ref.read(checkInReminderProvider.notifier).set(next);
      syncCheckInReminder(ref);
    }

    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: const Text('Weekly check-in day'),
          subtitle: Text(
            r.enabled
                ? 'Every ${_days[r.weekday - 1]} at ${time.format(context)} – reminder, and your coach reviews as soon as your photos and measurements are in'
                : 'Reminder off',
          ),
          value: r.enabled,
          onChanged: (v) => save(CheckInReminder(enabled: v, weekday: r.weekday, hour: r.hour, minute: r.minute)),
        ),
        if (r.enabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
            child: Row(
              children: [
                DropdownButton<int>(
                  value: r.weekday,
                  items: [for (var d = 1; d <= 7; d++) DropdownMenuItem(value: d, child: Text(_days[d - 1]))],
                  onChanged: (d) => save(CheckInReminder(enabled: true, weekday: d!, hour: r.hour, minute: r.minute)),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () async {
                    final picked = await showTimePicker(context: context, initialTime: time);
                    if (picked != null) {
                      save(
                        CheckInReminder(enabled: true, weekday: r.weekday, hour: picked.hour, minute: picked.minute),
                      );
                    }
                  },
                  child: Text(time.format(context)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Cloud backup: status, sync now, sign in / out. Hidden when the app is
/// built without a cloud project.
class _CloudTile extends ConsumerWidget {
  const _CloudTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncProvider);
    if (!sync.enabled) return const SizedBox.shrink();
    final t = Theme.of(context);
    if (!sync.signedIn) {
      final registered = ref.watch(accountProvider.select((a) => a.isRegistered));
      final signIn = ListTile(
        key: const Key('cloudSignIn'),
        leading: const Icon(Icons.cloud_off_outlined),
        title: const Text('Stored on this phone only'),
        subtitle: Text(
          ref.watch(accountProvider).premium
              ? 'Sign in to back up your data and use it on other phones'
              : 'Your data stays on this phone. Cloud backup comes with the AI coach subscription – sign in to use it',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignInScreen())),
      );
      if (!registered) return signIn;
      // An account on this phone without a cloud session can still sign out.
      return Column(
        children: [
          signIn,
          ListTile(
            key: const Key('signOut'),
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            subtitle: const Text('Your data stays on this phone'),
            onTap: () => _signOut(context, ref),
          ),
        ],
      );
    }
    final last = sync.lastSynced;
    final backup = ref.watch(accountProvider.select((a) => a.premium));
    final status = sync.busy
        ? 'Syncing…'
        : sync.error ??
              (!backup
                  ? 'Signed in as ${sync.user?.email ?? ''}. Your data is stored only on this phone – cloud backup '
                        'comes with the AI coach subscription.'
                  : last == null
                  ? 'Waiting to sync'
                  : 'Synced ${DateFormat.Hm().format(last)} · ${sync.user?.email ?? ''}');
    return Column(
      children: [
        ListTile(
          key: const Key('cloudStatus'),
          leading: Icon(
            !backup
                ? Icons.phone_iphone
                : sync.error == null
                ? Icons.cloud_done_outlined
                : Icons.cloud_sync_outlined,
            color: sync.error == null ? t.colorScheme.primary : t.colorScheme.error,
          ),
          title: Text(backup ? 'Cloud backup' : 'Stored on this phone'),
          subtitle: Text(status),
          trailing: !backup
              ? null
              : IconButton(
                  key: const Key('syncNow'),
                  tooltip: 'Sync now',
                  icon: const Icon(Icons.sync),
                  onPressed: sync.busy ? null : () => ref.read(syncProvider.notifier).syncNow(),
                ),
        ),
        ListTile(
          key: const Key('signOut'),
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          subtitle: Text(
            backup ? 'Your data stays in the cloud and is removed from this phone' : 'Your data stays on this phone',
          ),
          onTap: () => _signOut(context, ref),
        ),
      ],
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    // Without a cloud session the data stays on this phone either way.
    final backup = ref.read(accountProvider).premium && ref.read(syncProvider).signedIn;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: Text(
          backup
              ? 'Your data stays safe in the cloud. Sign in again to get it back on this phone.'
              : 'Your data is stored only on this phone, so it stays here.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final bool wiped;
    try {
      wiped = await ref.read(syncProvider.notifier).signOut();
    } on BackendException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (wiped) {
      // The picture file goes too.
      await ref.read(profilePhotoProvider.notifier).clear();
      ref.invalidate(onboardedProvider);
    }
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    messenger.showSnackBar(
      SnackBar(content: Text(wiped ? 'Signed out.' : 'Signed out. Your data stays on this phone.')),
    );
  }
}

/// Asks, then disconnects Apple Health / Apple Watch import and withdraws
/// that consent (logged). On iPhone the permission itself can only be
/// switched off in the Health app, so the user is told how.
Future<void> withdrawHealthConnection(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Disconnect Apple Health?'),
      content: const Text(
        'The app stops reading steps and Apple Watch workouts, and your withdrawal is saved in the consent log. '
        'What was already imported stays in your diary until you delete it.\n\n'
        'To remove the permission from iOS as well: Health app → your profile picture → Apps → BonniFit → '
        'Turn Off All.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(
          key: const Key('confirmWithdrawHealth'),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Disconnect'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await ref.read(healthSyncProvider.notifier).disconnect(withdraw: true);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Disconnected. Consent withdrawn and logged.')));
  }
}

Future<void> _withdrawHealthData(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Withdraw consent to process health data?'),
      content: const Text(
        'From now on the app stops processing your health data and Apple Health is disconnected. The app can\'t '
        'be used until you give your consent again on the start screen. Your withdrawal is saved in the consent '
        'log.\n\nData you already entered is not deleted by this. To erase it, use "Delete all data" in Settings.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(
          key: const Key('confirmWithdrawHealthData'),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Withdraw'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await ref.read(healthSyncProvider.notifier).disconnect();
  ref.read(accountProvider.notifier).withdrawHealthData();
}

/// Settings → Privacy: the Apple Health / Apple Watch consent, with a way
/// to withdraw it at any time.
class _HealthConsentTile extends ConsumerWidget {
  const _HealthConsentTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connected = ref.watch(healthSyncProvider).connected;
    return ListTile(
      key: const Key('healthConsentTile'),
      leading: const Icon(Icons.watch_outlined),
      title: const Text('Apple Health & Apple Watch'),
      subtitle: Text(connected ? 'Connected · steps and watch workouts are read' : 'Not connected · nothing is read'),
      trailing: connected
          ? TextButton(
              key: const Key('withdrawHealthLink'),
              onPressed: () => withdrawHealthConnection(context, ref),
              child: const Text('Withdraw'),
            )
          : null,
    );
  }
}

/// Apple Health / Health Connect: once allowed, steps and watch workouts
/// come in by themselves.
class _HealthTile extends ConsumerWidget {
  const _HealthTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = ref.watch(healthSyncProvider);
    final sync = ref.read(healthSyncProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    if (!link.connected) {
      return ListTile(
        key: const Key('healthTile'),
        leading: const Icon(Icons.watch_outlined),
        title: const Text('Connect Apple Health / Health Connect'),
        subtitle: const Text('Steps and watch workouts are then imported automatically'),
        onTap: () async {
          try {
            final ok = await sync.connect();
            messenger.showSnackBar(
              SnackBar(content: Text(ok ? 'Connected. Steps and workouts now import by themselves.' : 'Not connected')),
            );
          } catch (e) {
            messenger.showSnackBar(SnackBar(content: Text('Health data unavailable: $e')));
          }
        },
      );
    }
    final last = link.lastRun;
    return ListTile(
      key: const Key('healthTile'),
      leading: const Icon(Icons.watch),
      title: const Text('Apple Health / Health Connect'),
      subtitle: Text(
        'Imports automatically every ${HealthSyncNotifier.every.inMinutes} min'
        '${last == null ? '' : ' · last ${DateFormat.Hm().format(last)}'}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (v) async {
          if (v == 'now') {
            final n = await sync.run();
            messenger.showSnackBar(
              SnackBar(content: Text(n == 0 ? 'Up to date' : '$n new workout${n == 1 ? '' : 's'} imported')),
            );
          } else if (context.mounted) {
            await withdrawHealthConnection(context, ref);
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'now', child: Text('Import now')),
          PopupMenuItem(value: 'off', child: Text('Disconnect and withdraw consent')),
        ],
      ),
    );
  }
}

/// The profile picture: tap to take or choose one. Storing a photo needs
/// the photo consent.
class _Avatar extends ConsumerWidget {
  const _Avatar();

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final has = ref.read(profilePhotoProvider) != null;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from library'),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            if (has)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remove photo'),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final notifier = ref.read(profilePhotoProvider.notifier);
    if (choice == 'remove') return notifier.clear();
    final picked = await ImagePicker().pickImage(
      source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 600,
      imageQuality: 85,
    );
    if (picked != null) await notifier.set(picked.path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(profilePhotoFileProvider).value;
    return GestureDetector(
      key: const Key('profilePhoto'),
      onTap: () => _change(context, ref),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: path == null ? null : FileImage(File(path)),
            child: path == null ? const Icon(Icons.person_outline) : null,
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: CircleAvatar(
              radius: 10,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Icon(Icons.camera_alt, size: 12, color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// The AI subscription's status and where to manage it. Apple and Google
/// handle cancelling and changes, each only for its own purchases, so a
/// subscription bought on another kind of phone is managed there.
class SubscriptionTile extends ConsumerWidget {
  const SubscriptionTile({super.key});

  static const _playUrl =
      'https://play.google.com/store/account/subscriptions?sku=$aiSubscriptionId&package=com.fitnessapp.fitness_app';
  static const _appStoreUrl = 'https://apps.apple.com/account/subscriptions';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premium = ref.watch(accountProvider.select((a) => a.premium));
    final here = Platform.isIOS ? 'apple' : 'google';
    final store = ref.watch(subscriptionProvider.select((s) => s.store)) ?? here;
    final elsewhere = premium && store != here;
    return ListTile(
      key: const Key('subscriptionTile'),
      leading: const Icon(Icons.workspace_premium_outlined),
      title: const Text('AI coach subscription'),
      subtitle: Text(
        !premium
            ? 'Not subscribed – $aiSubscriptionFallbackPrice / month'
            : elsewhere
            ? (store == 'apple' ? 'Active · bought in the App Store' : 'Active · bought on Google Play')
            : 'Active',
      ),
      trailing: TextButton(
        key: const Key('manageSubscription'),
        onPressed: () {
          if (store == 'apple' && here != 'apple') {
            // The App Store's subscription page only works on Apple devices.
            showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Bought in the App Store'),
                content: const Text(
                  'Your subscription was bought with your Apple Account. To change or cancel it, open '
                  'Settings on an iPhone or iPad, tap your name, then Subscriptions.',
                ),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
              ),
            );
            return;
          }
          launchUrl(Uri.parse(store == 'google' ? _playUrl : _appStoreUrl), mode: LaunchMode.externalApplication);
        },
        child: const Text('Manage'),
      ),
    );
  }
}

/// Settings → Privacy: authors of shared recipes the user blocked, with a
/// way to unblock them. Hidden until someone is blocked.
class _BlockedAuthorsTile extends ConsumerWidget {
  const _BlockedAuthorsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocked = ref.watch(blockedAuthorsProvider);
    if (blocked.isEmpty) return const SizedBox.shrink();
    return ListTile(
      key: const Key('blockedAuthors'),
      leading: const Icon(Icons.block),
      title: const Text('Blocked authors'),
      subtitle: Text('${blocked.length} blocked'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => Consumer(
          builder: (ctx, ref, _) {
            final list = ref.watch(blockedAuthorsProvider);
            return AlertDialog(
              title: const Text('Blocked authors'),
              content: list.isEmpty
                  ? const Text('No one is blocked.')
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final e in list.entries)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(e.value),
                            trailing: TextButton(
                              onPressed: () => ref.read(blockedAuthorsProvider.notifier).unblock(e.key),
                              child: const Text('Unblock'),
                            ),
                          ),
                      ],
                    ),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
            );
          },
        ),
      ),
    );
  }
}
