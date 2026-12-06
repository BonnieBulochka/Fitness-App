import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/providers.dart';
import '../../services/data_export.dart';
import '../../services/report.dart';
import '../../services/report_pdf.dart';

enum ReportPeriod {
  thisWeek('This week'),
  lastWeek('Last week'),
  thisMonth('This month'),
  lastMonth('Last month'),
  custom('Custom');

  const ReportPeriod(this.label);
  final String label;
}

DateTimeRange periodRange(ReportPeriod p, DateTime now) {
  final today = dateOnly(now);
  final monday = today.subtract(Duration(days: today.weekday - 1));
  return switch (p) {
    ReportPeriod.thisWeek => DateTimeRange(start: monday, end: today),
    ReportPeriod.lastWeek => DateTimeRange(
      start: monday.subtract(const Duration(days: 7)),
      end: monday.subtract(const Duration(days: 1)),
    ),
    ReportPeriod.thisMonth => DateTimeRange(start: DateTime(today.year, today.month), end: today),
    ReportPeriod.lastMonth => DateTimeRange(
      start: DateTime(today.year, today.month - 1),
      end: DateTime(today.year, today.month).subtract(const Duration(days: 1)),
    ),
    ReportPeriod.custom => DateTimeRange(start: today.subtract(const Duration(days: 13)), end: today),
  };
}

ReportInput reportInput(WidgetRef ref) => ReportInput(
  name: ref.read(accountProvider).displayName ?? 'Me',
  profile: ref.read(profileProvider),
  goals: ref.read(goalsProvider),
  activityGoals: ref.read(activityGoalsProvider),
  checkIns: ref.read(checkInsProvider),
  diary: ref.read(diaryProvider),
  completedMeals: ref.read(completedMealsProvider),
  workouts: ref.read(workoutLogsProvider),
  cardio: ref.read(cardioProvider),
  steps: ref.read(stepsProvider),
  water: ref.read(waterProvider),
  coach: ref.read(coachMessagesProvider),
);

/// Weekly / monthly progress report: preview, PDF to share with a trainer,
/// and the raw data as CSV.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  ReportPeriod _period = ReportPeriod.thisWeek;
  late DateTimeRange _range = periodRange(_period, DateTime.now());
  bool _busy = false;

  ProgressReport get _report {
    final weekly = _range.duration.inDays <= 7;
    return ProgressReport(
      weekly ? 'Weekly progress report' : 'Progress report',
      dateOnly(_range.start),
      dateOnly(_range.end),
      reportInput(ref),
    );
  }

  Rect? _origin() {
    final box = context.findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _sharePdf() async {
    setState(() => _busy = true);
    try {
      final r = _report;
      final bytes = await buildReportPdf(r);
      final dir = await getTemporaryDirectory();
      final f = DateFormat('yyyy-MM-dd');
      final file = File('${dir.path}/progress_report_${f.format(r.from)}_${f.format(r.to)}.pdf');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          subject: r.title,
          sharePositionOrigin: _origin(),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareCsv() async {
    setState(() => _busy = true);
    try {
      final dir = await getTemporaryDirectory();
      final files = <XFile>[];
      for (final e in exportCsv(_report).entries) {
        final file = File('${dir.path}/${e.key}');
        await file.writeAsString(e.value);
        files.add(XFile(file.path, mimeType: 'text/csv'));
      }
      await SharePlus.instance.share(ShareParams(files: files, sharePositionOrigin: _origin()));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final r = _report;
    final f = DateFormat.MMMd();
    Widget rows(String title, IconData icon, List<(String, String)> items) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: t.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 6),
            for (final (k, v) in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(k)),
                    Text(v, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    String delta(double? a, double? b, String unit) {
      if (a == null || b == null) return '–';
      final d = b - a;
      return '${b.toStringAsFixed(1)} $unit (${d > 0 ? '+' : ''}${d.toStringAsFixed(1)})';
    }

    Widget stat(String v, String l) => Expanded(
      child: Column(
        children: [
          Text(v, style: t.textTheme.titleLarge),
          Text(l, style: t.textTheme.labelSmall, textAlign: TextAlign.center),
        ],
      ),
    );
    final dW = r.before?.weightKg != null && r.after?.weightKg != null
        ? r.after!.weightKg! - r.before!.weightKg!
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Reports & export')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in ReportPeriod.values)
                ChoiceChip(
                  label: Text(p.label),
                  selected: _period == p,
                  onSelected: (_) async {
                    if (p == ReportPeriod.custom) {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        initialDateRange: _range,
                      );
                      if (picked == null) return;
                      setState(() {
                        _period = p;
                        _range = picked;
                      });
                    } else {
                      setState(() {
                        _period = p;
                        _range = periodRange(p, DateTime.now());
                      });
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${f.format(r.from)} – ${f.format(r.to)}', style: t.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Row(
                children: [
                  stat(dW == null ? '–' : '${dW > 0 ? '+' : ''}${dW.toStringAsFixed(1)}', 'kg'),
                  stat('${r.avgKcal.round()}', 'avg kcal'),
                  stat(r.avgSteps == null ? '–' : NumberFormat.compact().format(r.avgSteps), 'avg steps'),
                  stat('${r.workouts.length}', 'workouts'),
                  stat('${r.cardioMinutes}', 'cardio min'),
                ],
              ),
            ),
          ),
          rows('Body', Icons.monitor_weight_outlined, [
            ('Weight', delta(r.before?.weightKg, r.after?.weightKg, 'kg')),
            ('Waist', delta(r.before?.waistCm, r.after?.waistCm, 'cm')),
            ('Hips', delta(r.before?.hipsCm, r.after?.hipsCm, 'cm')),
            ('Check-ins', '${r.checkIns.length}'),
          ]),
          rows('Nutrition', Icons.restaurant, [
            ('Days logged', '${r.loggedDays} of ${r.to.difference(r.from).inDays + 1}'),
            ('Average kcal', '${r.avgKcal.round()} (target ${r.input.goals.kcal.round()})'),
            ('Protein / carbs / fat', '${r.avgProtein.round()} / ${r.avgCarbs.round()} / ${r.avgFat.round()} g'),
            ('Days within ±10 % of kcal target', '${r.daysOnTarget}'),
            ('Meals ticked off', '${r.mealsCompleted}'),
          ]),
          rows('Activity & training', Icons.fitness_center, [
            ('Average steps', r.avgSteps == null ? '–' : '${r.avgSteps} (goal ${r.input.activityGoals.steps})'),
            ('Days at step goal', '${r.stepGoalDays}'),
            ('Average water', r.avgWater == null ? '–' : '${(r.avgWater! / 1000).toStringAsFixed(1)} L'),
            ('Workouts', '${r.workouts.length} · ${r.totalSets} sets'),
            ('Personal records', '${r.records.length}'),
            ('Cardio', '${r.cardioMinutes} min · ${r.cardioKcal.round()} kcal'),
          ]),
          Card(
            key: const Key('aiAssessment'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: t.colorScheme.secondary),
                      const SizedBox(width: 8),
                      Text('AI coach assessment', style: t.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Separate from the recorded data above: the AI coach\'s own reading of this period.',
                    style: t.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  if (r.coachAssessments.isEmpty)
                    const Text('No AI coach assessment in this period.')
                  else
                    for (final m in r.coachAssessments)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(DateFormat.yMMMd().format(m.at)),
                        subtitle: Text(m.text.split('\n').first, maxLines: 1, overflow: TextOverflow.ellipsis),
                        children: [Align(alignment: Alignment.centerLeft, child: Text(m.text))],
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('sharePdf'),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Share PDF report'),
            onPressed: _busy ? null : _sharePdf,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.table_chart_outlined),
            label: const Text('Export all data (CSV)'),
            onPressed: _busy ? null : _shareCsv,
          ),
          const SizedBox(height: 8),
          Text(
            'The PDF has charts, body changes, nutrition, activity, training (with top sets for your personal trainer), '
            'how you felt, and – in a separate section – the AI coach\'s assessment. The CSV files open in Excel, Numbers or Google Sheets.',
            style: t.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
