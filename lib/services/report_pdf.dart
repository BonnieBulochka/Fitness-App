import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/providers.dart' show exerciseById;
import '../models/workout.dart';
import 'report.dart';

/// The built-in PDF fonts only cover Latin-1: map typographic characters and
/// drop emoji.
String _t(String s) => s
    .replaceAll('–', '-')
    .replaceAll('—', '-')
    .replaceAll('…', '...')
    .replaceAll('“', '"')
    .replaceAll('”', '"')
    .replaceAll('’', "'")
    .replaceAll('≈', '~')
    .replaceAll('→', '->')
    .replaceAll('•', '-')
    .replaceAll('✅', '')
    .replaceAll(RegExp(r'[^\x00-\xFF]'), '')
    .replaceAll(RegExp(r' {2,}'), ' ');

String _n(double v, [int d = 1]) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(d);

const _pink = PdfColor.fromInt(0xFFD81B7A);
const _lime = PdfColor.fromInt(0xFF3F9E1F);
const _blue = PdfColor.fromInt(0xFF2F7FD8);
const _grey = PdfColor.fromInt(0xFF6B7280);

Future<Uint8List> buildReportPdf(ProgressReport r) async {
  final doc = pw.Document(title: r.title, author: 'Fitness App');
  final f = DateFormat.yMMMd();
  final input = r.input;

  pw.Widget h(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
    child: pw.Text(
      _t(text),
      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: _pink),
    ),
  );
  pw.Widget kv(String k, String v) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
    child: pw.Row(
      children: [
        pw.SizedBox(
          width: 170,
          child: pw.Text(_t(k), style: const pw.TextStyle(color: _grey)),
        ),
        pw.Expanded(child: pw.Text(_t(v))),
      ],
    ),
  );
  pw.Widget bullets(List<String> items, PdfColor c) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final i in items)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(width: 5, height: 5, margin: const pw.EdgeInsets.only(top: 4, right: 6), color: c),
              pw.Expanded(child: pw.Text(_t(i))),
            ],
          ),
        ),
    ],
  );

  pw.Widget barChart(String title, List<double> values, double? target, PdfColor color, String unit) {
    final maxV = [...values, target ?? 0].fold(0.0, (a, b) => a > b ? a : b);
    if (maxV <= 0) return pw.SizedBox();
    final step = (maxV / 4).ceilToDouble();
    final labels = [for (final d in r.days) DateFormat(r.days.length > 10 ? 'd' : 'E d').format(d.day)];
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          _t('$title${target == null ? '' : ' (target ${_n(target, 0)} $unit)'}'),
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.SizedBox(
          height: 120,
          child: pw.Chart(
            grid: pw.CartesianGrid(
              xAxis: pw.FixedAxis.fromStrings(
                labels,
                marginStart: 10,
                marginEnd: 10,
                textStyle: const pw.TextStyle(fontSize: 6),
              ),
              yAxis: pw.FixedAxis(
                [for (var i = 0; i <= 4; i++) step * i],
                format: (v) => _n(v.toDouble(), 0),
                divisions: true,
                textStyle: const pw.TextStyle(fontSize: 7),
              ),
            ),
            datasets: [
              pw.BarDataSet(
                color: color,
                width: r.days.length > 10 ? 6 : 14,
                data: [for (var i = 0; i < values.length; i++) pw.PointChartValue(i.toDouble(), values[i])],
              ),
            ],
          ),
        ),
      ],
    );
  }

  final weights = input.checkIns.where((c) => c.weightKg != null).toList();
  pw.Widget weightChart() {
    if (weights.length < 2) return pw.SizedBox();
    final vals = weights.map((c) => c.weightKg!).toList();
    final lo = vals.reduce((a, b) => a < b ? a : b).floorToDouble() - 1;
    final hi = vals.reduce((a, b) => a > b ? a : b).ceilToDouble() + 1;
    final step = ((hi - lo) / 4).ceilToDouble().clamp(1, 100);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Weight trend (all check-ins, kg)', style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(
          height: 120,
          child: pw.Chart(
            grid: pw.CartesianGrid(
              xAxis: pw.FixedAxis.fromStrings(
                [for (final c in weights) DateFormat('d/M').format(c.date)],
                marginStart: 10,
                marginEnd: 10,
                textStyle: const pw.TextStyle(fontSize: 6),
              ),
              yAxis: pw.FixedAxis(
                [for (var v = lo; v <= hi + 0.01; v += step) v],
                format: (v) => _n(v.toDouble(), 0),
                divisions: true,
                textStyle: const pw.TextStyle(fontSize: 7),
              ),
            ),
            datasets: [
              pw.LineDataSet(
                color: _pink,
                drawPoints: true,
                pointSize: 3,
                lineWidth: 2,
                data: [for (var i = 0; i < vals.length; i++) pw.PointChartValue(i.toDouble(), vals[i])],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String delta(double? a, double? b, String unit) =>
      a == null || b == null ? '-' : '${_n(a)} -> ${_n(b)} $unit (${b - a >= 0 ? '+' : ''}${_n(b - a)})';

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (ctx) => pw.Row(
        children: [
          pw.Text(_t(r.title), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Spacer(),
          pw.Text(_t('${f.format(r.from)} - ${f.format(r.to)}'), style: const pw.TextStyle(color: _grey)),
        ],
      ),
      footer: (ctx) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Page ${ctx.pageNumber}/${ctx.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: _grey),
        ),
      ),
      build: (ctx) => [
        pw.SizedBox(height: 6),
        pw.Text(
          _t(
            '${input.name}${input.profile == null ? '' : ' | goal: ${input.profile!.goal.label} | ${input.profile!.trainingDaysPerWeek} training days/week'}',
          ),
        ),
        h('Highlights'),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Achievements',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: _lime),
                  ),
                  bullets(
                    r.achievements.isEmpty ? ['Keep going - wins show up with consistency'] : r.achievements,
                    _lime,
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 16),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Needs attention',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: _pink),
                  ),
                  bullets(r.shortcomings.isEmpty ? ['Nothing - great period'] : r.shortcomings, _pink),
                ],
              ),
            ),
          ],
        ),
        if (r.improvements.isNotEmpty) ...[h('What to improve next'), bullets(r.improvements, _blue)],
        h('Body'),
        kv('Weight', delta(r.before?.weightKg, r.after?.weightKg, 'kg')),
        kv('Waist', delta(r.before?.waistCm, r.after?.waistCm, 'cm')),
        kv('Hips', delta(r.before?.hipsCm, r.after?.hipsCm, 'cm')),
        kv('Arm', delta(r.before?.armCm, r.after?.armCm, 'cm')),
        kv('Thigh', delta(r.before?.thighCm, r.after?.thighCm, 'cm')),
        kv('Check-ins', '${r.checkIns.length} (photos: ${r.checkIns.fold(0, (a, c) => a + c.photos.length)})'),
        pw.SizedBox(height: 8),
        weightChart(),
        h('Nutrition'),
        kv('Days logged', '${r.loggedDays} of ${r.days.length}'),
        kv(
          'Average per logged day',
          '${r.avgKcal.round()} kcal | P ${r.avgProtein.round()} g | C ${r.avgCarbs.round()} g | F ${r.avgFat.round()} g',
        ),
        kv(
          'Targets',
          '${input.goals.kcal.round()} kcal | P ${input.goals.protein.round()} g | C ${input.goals.carbs.round()} g | F ${input.goals.fat.round()} g',
        ),
        kv('Calories on target (+/-10 %)', '${r.daysOnTarget} days'),
        kv('Meals ticked off', '${r.mealsCompleted}'),
        kv(
          'Water',
          r.avgWater == null
              ? '-'
              : '${(r.avgWater! / 1000).toStringAsFixed(1)} L/day (goal ${(input.activityGoals.waterMl / 1000).toStringAsFixed(1)} L)',
        ),
        pw.SizedBox(height: 8),
        barChart('Calories per day', [for (final d in r.days) d.kcal], input.goals.kcal, _pink, 'kcal'),
        h('Activity'),
        kv(
          'Steps',
          r.avgSteps == null
              ? '-'
              : '${r.avgSteps}/day (goal ${input.activityGoals.steps}, reached ${r.stepGoalDays} days)',
        ),
        kv('Cardio', '${r.cardio.length} sessions | ${r.cardioMinutes} min | ~${r.cardioKcal.round()} kcal'),
        for (final c in r.cardio)
          kv(
            '  ${DateFormat.MMMd().format(c.date)}',
            '${c.type.label}, ${c.minutes} min${c.distanceKm == null ? '' : ', ${_n(c.distanceKm!)} km'}',
          ),
        pw.SizedBox(height: 8),
        barChart(
          'Steps per day',
          [for (final d in r.days) d.steps.toDouble()],
          input.activityGoals.steps.toDouble(),
          _lime,
          'steps',
        ),
        h('Training'),
        kv('Workouts', '${r.workouts.length} (goal ${input.activityGoals.workoutsPerWeek}/week)'),
        kv('Total sets / volume', '${r.totalSets} sets | ${r.totalVolume.round()} kg'),
        kv(
          'Personal records',
          r.records.isEmpty
              ? 'none this period'
              : r.records.map((x) => '${exerciseById(x.exerciseId).name}: ${x.message}').join('; '),
        ),
        if (r.exercises.isNotEmpty) ...[
          pw.SizedBox(height: 6),
          pw.Text(
            'For your trainer: top set per exercise (first -> last session)',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 4),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF3E1EB)),
            headers: ['Exercise', 'Sessions', 'First', 'Last'],
            data: [
              for (final e in r.exercises)
                [_t(exerciseById(e.exerciseId).name), '${e.sessions}', _set(e.first), _set(e.last)],
            ],
          ),
        ],
        if (r.ratings.isNotEmpty) ...[
          h('How the client felt (check-in averages, 1-5)'),
          for (final e in r.ratings.entries) kv(e.key, e.value.toStringAsFixed(1)),
          for (final c in r.checkIns)
            if (c.wins.isNotEmpty || c.challenges.isNotEmpty || c.notes.isNotEmpty)
              kv(
                DateFormat.MMMd().format(c.date),
                [
                  if (c.wins.isNotEmpty) 'Win: ${c.wins}',
                  if (c.challenges.isNotEmpty) 'Challenge: ${c.challenges}',
                  if (c.notes.isNotEmpty) 'Note: ${c.notes}',
                ].join(' | '),
              ),
        ],
        if (r.coachSummary != null) ...[
          h("Coach's weekly digest"),
          for (final line in r.coachSummary!.split('\n'))
            if (line.startsWith('## '))
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 6),
                child: pw.Text(_t(line.substring(3)), style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              )
            else if (line.trim().isNotEmpty)
              pw.Text(_t(line)),
        ],
      ],
    ),
  );
  return doc.save();
}

String _set(SetLog s) => s.durationSeconds != null
    ? '${s.durationSeconds}s'
    : '${s.weightKg == null ? 'BW' : '${_n(s.weightKg!)} kg'} x ${s.reps}';
