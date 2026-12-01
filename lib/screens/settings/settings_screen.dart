import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app.dart';
import '../../data/demo_data.dart';
import '../../data/providers.dart';
import '../../models/food.dart';
import '../../services/health_service.dart';
import '../onboarding/legal_texts.dart';
import '../onboarding/questionnaire_screen.dart';
import '../onboarding/register_screen.dart';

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
            leading: const Icon(Icons.person_outline),
            title: Text(account.displayName ?? 'Guest'),
            subtitle: Text(account.email ?? 'Create an account to log food and track progress'),
            trailing: account.isRegistered
                ? null
                : FilledButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: const Text('Register'),
                  ),
          ),
          if (kDebugMode && !account.isRegistered)
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: const Text('Load demo account'),
              subtitle: const Text('Debug only: signs in a sample user with data'),
              onTap: () {
                loadDemoAccount(ref);
                Navigator.of(context).pop();
              },
            ),
          const Divider(),
          if (account.canTrack)
            ListTile(
              leading: const Icon(Icons.track_changes),
              title: const Text('My goal & questionnaire'),
              subtitle: Text(ref.watch(profileProvider)?.goal.label ?? 'Not filled in yet'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuestionnaireScreen())),
            ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Daily macro goals'),
            subtitle: Text(
              '${goals.kcal.round()} kcal · P ${goals.protein.round()} g · C ${goals.carbs.round()} g · F ${goals.fat.round()} g',
            ),
            onTap: () => _editGoals(context, ref, goals),
          ),
          ListTile(
            leading: const Icon(Icons.watch_outlined),
            title: const Text('Connect Apple Health / Health Connect'),
            subtitle: const Text('Active calories and steps from your watch'),
            enabled: account.canTrack,
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                final ok = await HealthService.instance.connect();
                messenger.showSnackBar(SnackBar(content: Text(ok ? 'Connected' : 'Not connected')));
              } catch (e) {
                messenger.showSnackBar(SnackBar(content: Text('Health data unavailable: $e')));
              }
            },
          ),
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
          ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: const Text('AI coach subscription'),
            subtitle: Text(account.premium ? 'Active (demo)' : 'Not subscribed'),
            trailing: account.premium
                ? TextButton(
                    onPressed: () => ref.read(accountProvider.notifier).setPremium(false),
                    child: const Text('Cancel (demo)'),
                  )
                : null,
          ),
          const Divider(),
          if (consent != null) ...[
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Consents'),
              subtitle: Text(
                'Terms v${consent.termsVersion}, Privacy v${consent.privacyVersion}, '
                'accepted ${DateFormat.yMMMd().add_Hm().format(consent.acceptedAt.toLocal())}',
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.auto_awesome_outlined),
              title: const Text('AI processing of my data and photos'),
              value: consent.aiProcessing,
              onChanged: (v) => ref.read(accountProvider.notifier).updateConsent(consent.copyWith(aiProcessing: v)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.mail_outline),
              title: const Text('Marketing emails'),
              value: consent.marketing,
              onChanged: (v) => ref.read(accountProvider.notifier).updateConsent(consent.copyWith(marketing: v)),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms and Conditions'),
            onTap: () => _showText(context, 'Terms and Conditions', termsText),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Notice'),
            onTap: () => _showText(context, 'Privacy Notice', privacyText),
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
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Text(text)),
      ),
    ),
  );

  Future<void> _editGoals(BuildContext context, WidgetRef ref, MacroGoals g) async {
    final kcal = TextEditingController(text: g.kcal.round().toString());
    final p = TextEditingController(text: g.protein.round().toString());
    final c = TextEditingController(text: g.carbs.round().toString());
    final f = TextEditingController(text: g.fat.round().toString());
    Widget field(TextEditingController ctl, String label) => TextField(
      controller: ctl,
      keyboardType: TextInputType.number,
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
    double v(TextEditingController t, double fallback) => double.tryParse(t.text) ?? fallback;
    ref
        .read(goalsProvider.notifier)
        .set(MacroGoals(kcal: v(kcal, g.kcal), protein: v(p, g.protein), carbs: v(c, g.carbs), fat: v(f, g.fat)));
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete everything?'),
        content: const Text('This permanently deletes your account, logs, check-ins and photos.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(accountProvider.notifier).deleteAccountAndData();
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
          title: const Text('Weekly check-in reminder'),
          subtitle: Text(r.enabled ? 'Every ${_days[r.weekday - 1]} at ${time.format(context)}' : 'Off'),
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
