import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../models/progress.dart';

List<FlSpot> _spots(List<CheckIn> c, double? Function(CheckIn) pick) => [
  for (var i = 0; i < c.length; i++)
    if (pick(c[i]) != null) FlSpot(i.toDouble(), pick(c[i])!),
];

FlTitlesData _titles(List<CheckIn> c) => FlTitlesData(
  topTitles: const AxisTitles(),
  rightTitles: const AxisTitles(),
  leftTitles: const AxisTitles(
    sideTitles: SideTitles(showTitles: true, reservedSize: 40, minIncluded: false, maxIncluded: false),
  ),
  bottomTitles: AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      interval: 1,
      reservedSize: 28,
      getTitlesWidget: (v, meta) {
        final i = v.toInt();
        if (i < 0 || i >= c.length || v != i.toDouble()) return const SizedBox.shrink();
        // Show at most ~6 labels.
        final every = (c.length / 6).ceil().clamp(1, 1000);
        if (i % every != 0 && i != c.length - 1) return const SizedBox.shrink();
        return SideTitleWidget(
          meta: meta,
          child: Text(DateFormat.Md().format(c[i].date), style: const TextStyle(fontSize: 10)),
        );
      },
    ),
  ),
);

LineChartBarData _line(List<FlSpot> spots, Color color) => LineChartBarData(
  spots: spots,
  color: color,
  barWidth: 3,
  isCurved: true,
  preventCurveOverShooting: true,
  dotData: const FlDotData(show: true),
);

class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.checkIns});
  final List<CheckIn> checkIns;

  @override
  Widget build(BuildContext context) {
    final spots = _spots(checkIns, (c) => c.weightKg);
    if (spots.isEmpty) return const Center(child: Text('No weight logged yet'));
    return Padding(
      padding: const EdgeInsets.only(top: 12, right: 12),
      child: LineChart(
        LineChartData(
          titlesData: _titles(checkIns),
          borderData: FlBorderData(show: false),
          lineBarsData: [_line(spots, Theme.of(context).colorScheme.primary)],
        ),
      ),
    );
  }
}

class MeasurementsChart extends StatelessWidget {
  const MeasurementsChart({super.key, required this.checkIns});
  final List<CheckIn> checkIns;

  static const _series = <(String, Color)>[
    ('Waist', Color(0xFF2E7D6B)),
    ('Hips', Color(0xFFB5527A)),
    ('Arm', Color(0xFF3F6CC4)),
    ('Thigh', Color(0xFFC98A1B)),
  ];

  @override
  Widget build(BuildContext context) {
    final pickers = <double? Function(CheckIn)>[
      (c) => c.waistCm,
      (c) => c.hipsCm,
      (c) => c.armCm,
      (c) => c.thighCm,
    ];
    final lines = <LineChartBarData>[];
    final legend = <Widget>[];
    for (var i = 0; i < _series.length; i++) {
      final s = _spots(checkIns, pickers[i]);
      if (s.isEmpty) continue;
      lines.add(_line(s, _series[i].$2));
      legend.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 10, height: 10, color: _series[i].$2),
            const SizedBox(width: 4),
            Text(_series[i].$1),
          ],
        ),
      );
    }
    if (lines.isEmpty) return const Center(child: Text('No measurements logged yet'));
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12, right: 12),
            child: LineChart(
              LineChartData(
                titlesData: _titles(checkIns),
                borderData: FlBorderData(show: false),
                lineBarsData: lines,
              ),
            ),
          ),
        ),
        Wrap(spacing: 12, children: legend),
      ],
    );
  }
}
