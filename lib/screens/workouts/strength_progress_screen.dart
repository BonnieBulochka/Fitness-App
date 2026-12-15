import 'dart:io';
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/providers.dart';
import '../../models/workout.dart';
import '../../services/records.dart';
import '../../theme.dart';

/// Working weight / reps progress for each exercise of a routine, with
/// personal records highlighted. Can be shared as an image or a CSV file.
class StrengthProgressScreen extends ConsumerStatefulWidget {
  const StrengthProgressScreen({super.key, required this.routine});

  final WorkoutRoutine routine;

  @override
  ConsumerState<StrengthProgressScreen> createState() => _StrengthProgressScreenState();
}

class _StrengthProgressScreenState extends ConsumerState<StrengthProgressScreen> {
  final _chartKey = GlobalKey();
  late String _exerciseId = widget.routine.exercises.first.exerciseId;
  late StrengthMetric _metric = _defaultMetric(_exerciseId);

  /// Machines and cables have one chart per gym.
  late String _gymId = ref.read(currentGymProvider).id;

  static StrengthMetric _defaultMetric(String id) =>
      exerciseById(id).timed ? StrengthMetric.longestHold : StrengthMetric.topWeight;

  List<WorkoutLog> get _logs => ref.watch(workoutLogsProvider).where((l) => l.routineId == widget.routine.id).toList();

  String _gymName(WorkoutLog l) =>
      ref.read(gymsProvider).where((g) => g.id == l.gymId).firstOrNull?.name ?? l.gymName ?? Gym.main.name;

  Rect? _shareOrigin() {
    final box = context.findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _shareImage() async {
    final boundary = _chartKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return;
    final dir = await getTemporaryDirectory();
    final name = '${widget.routine.name}_${exerciseById(_exerciseId).name}_${_metric.name}'.replaceAll(
      RegExp(r'[^A-Za-z0-9_]+'),
      '_',
    );
    final file = File('${dir.path}/$name.png');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: '${widget.routine.name} progress',
        sharePositionOrigin: _shareOrigin(),
      ),
    );
  }

  Future<void> _shareCsv() async {
    final rows = <String>['date,routine,exercise,set,weight_kg,reps,seconds,gym'];
    final fmt = DateFormat('yyyy-MM-dd');
    for (final log in _logs) {
      final counter = <String, int>{};
      for (final s in log.sets) {
        final n = counter[s.exerciseId] = (counter[s.exerciseId] ?? 0) + 1;
        final ex = exerciseById(s.exerciseId).name.replaceAll(',', ' ');
        rows.add(
          '${fmt.format(log.date)},${log.routineName.replaceAll(',', ' ')},$ex,$n,${s.weightKg ?? ''},${s.reps},${s.durationSeconds ?? ''},${_gymName(log).replaceAll(',', ' ')}',
        );
      }
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${widget.routine.name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')}_history.csv');
    await file.writeAsString(rows.join('\n'));
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        sharePositionOrigin: _shareOrigin(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final logs = _logs;
    // Exercises done instead of one of the routine's are listed after them.
    final planned = {for (final e in widget.routine.exercises) e.exerciseId};
    final exercises = {
      ...planned,
      for (final l in logs)
        for (final s in l.swaps.entries)
          if (planned.contains(s.value)) s.key,
    };
    final withIt = logs.where((l) => l.sets.any((s) => s.exerciseId == _exerciseId)).toList();
    final gyms = !gymSpecific(_exerciseId) ? const <String, String>{} : {for (final l in withIt) l.gymId: _gymName(l)};
    final gymId = gyms.isEmpty || gyms.containsKey(_gymId) ? _gymId : gyms.keys.last;
    final shown = comparableLogs(_exerciseId, withIt, routineId: widget.routine.id, gymId: gymId);
    final series = strengthSeries(_exerciseId, shown, _metric);
    final ex = exerciseById(_exerciseId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.ios_share),
            tooltip: 'Export',
            enabled: logs.isNotEmpty,
            onSelected: (v) => v == 'image' ? _shareImage() : _shareCsv(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'image', child: Text('Share chart as image')),
              PopupMenuItem(value: 'csv', child: Text('Export all sets (CSV)')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text(widget.routine.name, style: t.textTheme.headlineSmall),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final id in exercises)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(exerciseById(id).name),
                      selected: id == _exerciseId,
                      onSelected: (_) => setState(() {
                        _exerciseId = id;
                        _metric = _defaultMetric(_exerciseId);
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<StrengthMetric>(
              showSelectedIcon: false,
              segments: [
                for (final m in StrengthMetric.values)
                  if (ex.timed == (m == StrengthMetric.longestHold)) ButtonSegment(value: m, label: Text(m.label)),
              ],
              selected: {_metric},
              onSelectionChanged: (s) => setState(() => _metric = s.first),
            ),
          ),
          if (gyms.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final g in gyms.entries)
                    ChoiceChip(
                      avatar: const Icon(Icons.place_outlined, size: 16),
                      label: Text(g.value),
                      selected: g.key == gymId,
                      onSelected: (_) => setState(() => _gymId = g.key),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          RepaintBoundary(
            key: _chartKey,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
              decoration: BoxDecoration(color: t.cardTheme.color, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text('${ex.name} · ${_metric.label} (${_metric.unit})', style: t.textTheme.titleSmall),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 240,
                    child: series.isEmpty
                        ? const Center(child: Text('Finish a workout with this exercise to see progress'))
                        : _Chart(series: series, metric: _metric),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: AppColors.yellow),
                        const SizedBox(width: 4),
                        Text('Personal record', style: t.textTheme.labelSmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('History', style: t.textTheme.titleMedium),
          for (final log in shown.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(DateFormat.yMMMEd().format(log.date)),
              trailing: log.gymName == null ? null : Text(_gymName(log), style: t.textTheme.labelSmall),
              subtitle: Text(
                log.sets
                    .where((s) => s.exerciseId == _exerciseId)
                    .map(
                      (s) => s.durationSeconds != null
                          ? '${s.durationSeconds}s'
                          : '${s.weightKg == null ? '' : '${_kg(s.weightKg!)} × '}${s.reps}',
                    )
                    .join('  ·  '),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.series, required this.metric});

  final List<StrengthPoint> series;
  final StrengthMetric metric;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final color = t.colorScheme.primary;
    final spots = [for (var i = 0; i < series.length; i++) FlSpot(i.toDouble(), series[i].value)];
    final values = series.map((p) => p.value);
    final lo = values.reduce((a, b) => a < b ? a : b), hi = values.reduce((a, b) => a > b ? a : b);
    final pad = ((hi - lo) * 0.15).clamp(1, double.infinity).toDouble();
    final every = (series.length / 5).ceil().clamp(1, 1000);

    return LineChart(
      LineChartData(
        minY: (lo - pad).clamp(0, double.infinity).toDouble(),
        maxY: hi + pad,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: t.colorScheme.outlineVariant.withValues(alpha: 0.4), strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40, minIncluded: false, maxIncluded: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 26,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (v != i.toDouble() || i < 0 || i >= series.length) return const SizedBox.shrink();
                if (i % every != 0 && i != series.length - 1) return const SizedBox.shrink();
                return SideTitleWidget(
                  meta: meta,
                  child: Text(DateFormat.Md().format(series[i].date), style: const TextStyle(fontSize: 10)),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => t.colorScheme.inverseSurface,
            getTooltipItems: (touched) => [
              for (final s in touched)
                LineTooltipItem(
                  '${DateFormat.MMMd().format(series[s.x.toInt()].date)}\n'
                  '${s.y.toStringAsFixed(s.y == s.y.roundToDouble() ? 0 : 1)} ${metric.unit}'
                  '${series[s.x.toInt()].record ? '  🏆' : ''}',
                  TextStyle(color: t.colorScheme.onInverseSurface, fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: color,
            barWidth: 4,
            isCurved: true,
            preventCurveOverShooting: true,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)],
              ),
            ),
            dotData: FlDotData(
              getDotPainter: (spot, _, _, _) => series[spot.x.toInt()].record
                  ? FlDotCirclePainter(radius: 7, color: AppColors.yellow, strokeWidth: 2, strokeColor: color)
                  : FlDotCirclePainter(radius: 4, color: color, strokeWidth: 0),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 400),
    );
  }
}

String _kg(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
