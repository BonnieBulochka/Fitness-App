import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../models/workout.dart';
import '../../services/achievements.dart';
import '../../services/health_service.dart';
import '../../services/health_sync.dart';
import '../../theme.dart';

IconData cardioIcon(CardioType t) => switch (t) {
  CardioType.treadmillWalk || CardioType.walking => Icons.directions_walk,
  CardioType.treadmillRun || CardioType.running => Icons.directions_run,
  CardioType.stairmaster => Icons.stairs,
  CardioType.cycling => Icons.directions_bike,
  CardioType.elliptical => Icons.fitness_center,
  CardioType.rowing => Icons.rowing,
  CardioType.swimming => Icons.pool,
  CardioType.hiit => Icons.local_fire_department,
  CardioType.other => Icons.favorite,
};

/// Body weight for kcal estimates: latest check-in, else questionnaire, else 70.
double bodyWeight(WidgetRef ref) {
  final withWeight = ref.read(checkInsProvider).where((c) => c.weightKg != null);
  return withWeight.isNotEmpty ? withWeight.last.weightKg! : (ref.read(profileProvider)?.weightKg ?? 70);
}

enum CardioRange { today, week }

/// Today or the last 7 days, remembered while the app runs.
class CardioRangeNotifier extends Notifier<CardioRange> {
  @override
  CardioRange build() => CardioRange.today;
  void set(CardioRange r) => state = r;
}

final cardioRangeProvider = NotifierProvider<CardioRangeNotifier, CardioRange>(CardioRangeNotifier.new);

class CardioList extends ConsumerWidget {
  const CardioList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final range = ref.watch(cardioRangeProvider);
    final all = ref.watch(cardioProvider);
    final today = dateOnly(DateTime.now());
    final weekAgo = today.subtract(const Duration(days: 6));
    final week = all.where((s) => !s.date.isBefore(weekAgo)).toList();
    final todays = week.where((s) => dateOnly(s.date) == today).toList();
    final shown = range == CardioRange.today ? todays : week;
    final sessions = [...shown]..sort((a, b) => b.date.compareTo(a.date));

    int minutesOf(Iterable<CardioSession> l) => l.fold(0, (a, s) => a + s.minutes);
    double kcalOf(Iterable<CardioSession> l) => l.fold<double>(0, (a, s) => a + s.kcal);
    double kmOf(Iterable<CardioSession> l) => l.fold<double>(0, (a, s) => a + (s.distanceKm ?? 0));
    final minutes = minutesOf(shown), kcal = kcalOf(shown), km = kmOf(shown);
    // Daily average over the last 7 days (rest days count as zero).
    final avgMin = minutesOf(week) / 7, avgKcal = kcalOf(week) / 7, avgKm = kmOf(week) / 7;

    Widget stat(String v, String l, Color c, {String? avg}) => Expanded(
      child: Column(
        children: [
          Text(v, style: t.textTheme.headlineSmall?.copyWith(color: c)),
          Text(l, style: t.textTheme.labelMedium),
          if (avg != null) Text(avg, style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SegmentedButton<CardioRange>(
                  key: const Key('cardioRange'),
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: CardioRange.today, label: Text('Today')),
                    ButtonSegment(value: CardioRange.week, label: Text('Last 7 days')),
                  ],
                  selected: {range},
                  onSelectionChanged: (s) => ref.read(cardioRangeProvider.notifier).set(s.first),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    stat('$minutes', 'minutes', AppColors.blue, avg: 'avg ${avgMin.round()}/day'),
                    stat('${kcal.round()}', 'kcal', AppColors.pink, avg: 'avg ${avgKcal.round()}/day'),
                    stat(km.toStringAsFixed(1), 'km', AppColors.lime, avg: 'avg ${avgKm.toStringAsFixed(1)}/day'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${shown.length} session${shown.length == 1 ? '' : 's'}'
                  '${range == CardioRange.today ? ' today' : ' in 7 days'} · averages are per day over the last 7 days',
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const Key('importWatch'),
            icon: const Icon(Icons.watch),
            label: const Text('Import from watch / Health'),
            onPressed: () => _importFromWatch(context, ref),
          ),
        ),
        if (sessions.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              all.isEmpty
                  ? 'Log treadmill, walks, stairs, bike and more. Cardio counts towards your weekly coach review.'
                  : range == CardioRange.today
                  ? 'No cardio logged today yet.'
                  : 'No cardio in the last 7 days.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final s in sessions)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: t.colorScheme.primary.withValues(alpha: 0.18),
                foregroundColor: t.colorScheme.primary,
                child: Icon(cardioIcon(s.type)),
              ),
              title: Text(s.type.label),
              subtitle: Text(
                [
                  DateFormat.MMMEd().format(s.date),
                  '${s.minutes} min',
                  if (s.distanceKm != null) '${s.distanceKm} km',
                  if (s.inclinePercent != null) '${_n(s.inclinePercent)}% incline',
                  if (s.avgHeartRate != null) '${s.avgHeartRate} bpm',
                ].join(' · '),
              ),
              trailing: Text('${s.kcal.round()} kcal', style: t.textTheme.labelLarge),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CardioFormScreen(existing: s))),
            ),
          ),
      ],
    );
  }
}

String _n(double? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : '$v');

class CardioFormScreen extends ConsumerStatefulWidget {
  const CardioFormScreen({super.key, this.existing});

  final CardioSession? existing;

  @override
  ConsumerState<CardioFormScreen> createState() => _CardioFormScreenState();
}

class _CardioFormScreenState extends ConsumerState<CardioFormScreen> {
  late CardioType _type;
  late DateTime _date;
  late final TextEditingController _minutes, _distance, _speed, _incline, _hr, _kcal, _notes;
  bool _kcalEdited = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? CardioType.treadmillWalk;
    _date = e?.date ?? DateTime.now();
    _minutes = TextEditingController(text: '${e?.minutes ?? 30}');
    _distance = TextEditingController(text: _n(e?.distanceKm));
    _speed = TextEditingController(text: _n(e?.speedKmh));
    _incline = TextEditingController(text: _n(e?.inclinePercent));
    _hr = TextEditingController(text: e?.avgHeartRate?.toString() ?? '');
    _kcal = TextEditingController(text: e == null ? '' : '${e.kcal.round()}');
    _notes = TextEditingController(text: e?.notes ?? '');
    _kcalEdited = e != null;
    if (e == null) WidgetsBinding.instance.addPostFrameCallback((_) => _estimate());
  }

  double? _d(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _estimate() {
    if (_kcalEdited) return;
    final min = int.tryParse(_minutes.text) ?? 0;
    final kcal = CardioSession.estimateKcal(_type, min, bodyWeight(ref), incline: _d(_incline));
    _kcal.text = '${kcal.round()}';
  }

  void _save() {
    final minutes = int.tryParse(_minutes.text) ?? 0;
    if (minutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter the duration')));
      return;
    }
    ref
        .read(cardioProvider.notifier)
        .upsert(
          CardioSession(
            id: widget.existing?.id ?? newId('cardio'),
            date: _date,
            type: _type,
            minutes: minutes,
            distanceKm: _d(_distance),
            speedKmh: _d(_speed),
            inclinePercent: _d(_incline),
            avgHeartRate: int.tryParse(_hr.text),
            kcal: _d(_kcal) ?? 0,
            notes: _notes.text.trim(),
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final machine = _type == CardioType.treadmillWalk || _type == CardioType.treadmillRun;
    Widget field(TextEditingController c, String label, String unit, {bool estimate = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: unit),
        onChanged: (_) => estimate ? setState(_estimate) : null,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Log cardio' : 'Edit cardio'),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                ref.read(cardioProvider.notifier).remove(widget.existing!.id);
                Navigator.of(context).pop();
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ct in CardioType.values)
                ChoiceChip(
                  avatar: Icon(cardioIcon(ct), size: 18),
                  label: Text(ct.label),
                  selected: _type == ct,
                  onSelected: (_) => setState(() {
                    _type = ct;
                    _estimate();
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(DateFormat.yMMMEd().add_Hm().format(_date)),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute));
            },
          ),
          field(_minutes, 'Duration', 'min', estimate: true),
          field(_distance, 'Distance (optional)', 'km'),
          if (machine) ...[
            field(_speed, 'Speed (optional)', 'km/h'),
            field(_incline, 'Incline (optional)', '%', estimate: true),
          ],
          field(_hr, 'Average heart rate (optional)', 'bpm'),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _kcal,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calories burned',
                suffixText: 'kcal',
                helperText: 'Estimated from duration and body weight – overwrite with your watch value',
              ),
              onChanged: (_) => _kcalEdited = true,
            ),
          ),
          TextField(
            controller: _notes,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
        ],
      ),
    );
  }
}

/// Reads cardio workouts from Apple Health / Health Connect (last 30 days)
/// and lets the user pick which ones to add.
Future<void> _importFromWatch(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  List<CardioSession> found;
  try {
    if (!await ref.read(healthSyncProvider.notifier).connect()) throw Exception('access not granted');
    found = await HealthService.instance.cardioSince(DateTime.now().subtract(const Duration(days: 30)));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Could not read workouts: $e')));
    return;
  }
  final known = ref.read(cardioProvider).map((c) => c.id).toSet();
  final fresh = found.where((c) => !known.contains(c.id)).toList();
  if (fresh.isEmpty) {
    messenger.showSnackBar(const SnackBar(content: Text('No new cardio workouts from the last 30 days')));
    return;
  }
  if (!context.mounted) return;
  final chosen = await showDialog<List<CardioSession>>(
    context: context,
    builder: (_) => _ImportDialog(sessions: fresh),
  );
  if (chosen == null || chosen.isEmpty) return;
  final n = ref.read(cardioProvider.notifier);
  for (final c in chosen) {
    n.upsert(c);
  }
  messenger.showSnackBar(SnackBar(content: Text('${chosen.length} workout(s) imported')));
  if (context.mounted) await celebrateGoals(context, ref);
}

class _ImportDialog extends StatefulWidget {
  const _ImportDialog({required this.sessions});
  final List<CardioSession> sessions;

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  late final _selected = {...widget.sessions};

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Workouts from your watch'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in widget.sessions)
            CheckboxListTile(
              dense: true,
              value: _selected.contains(s),
              secondary: Icon(cardioIcon(s.type)),
              title: Text(s.type.label),
              subtitle: Text('${DateFormat.MMMEd().format(s.date)} · ${s.minutes} min · ${s.kcal.round()} kcal'),
              onChanged: (v) => setState(() => v! ? _selected.add(s) : _selected.remove(s)),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, _selected.toList()), child: const Text('Import')),
    ],
  );
}
