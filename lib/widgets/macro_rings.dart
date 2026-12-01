import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class RingValue {
  final String label;
  final double value;
  final double goal;
  final String unit;
  final Color color;
  const RingValue(this.label, this.value, this.goal, this.unit, this.color);

  double get ratio => goal <= 0 ? 0 : value / goal;
}

/// Concentric 270° activity-style rings: one ring per macro, rounded caps,
/// a dim track behind each, calories left in the middle. Animates on change.
class MacroRings extends StatelessWidget {
  const MacroRings({super.key, required this.rings, this.size = 190});

  final List<RingValue> rings;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final kcal = rings.first;
    final left = kcal.goal - kcal.value;
    return Row(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, p, _) => CustomPaint(
              painter: _RingsPainter(rings, p, t.colorScheme.surface),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${left.abs().round()}',
                      style: t.textTheme.headlineMedium?.copyWith(color: left < 0 ? t.colorScheme.error : null),
                    ),
                    Text(left < 0 ? 'kcal over' : 'kcal left', style: t.textTheme.labelSmall),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final r in rings)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: r.color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.label, style: t.textTheme.labelMedium),
                            Text(
                              '${r.value.round()} / ${r.goal.round()} ${r.unit}',
                              style: t.textTheme.titleSmall?.copyWith(
                                color: r.ratio > 1.05 ? t.colorScheme.error : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.rings, this.progress, this.gap);

  final List<RingValue> rings;
  final double progress;
  final Color gap;

  static const _start = 135 * pi / 180; // bottom-left
  static const _sweep = 270 * pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.shortestSide / 2;
    final n = rings.length;
    final stroke = maxR / (n * 1.75 + 1.2);
    final step = stroke * 1.35;
    for (var i = 0; i < n; i++) {
      final r = rings[i];
      final radius = maxR - stroke / 2 - i * step;
      if (radius <= stroke) break;
      final rect = Rect.fromCircle(center: center, radius: radius);
      final track = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = r.color.withValues(alpha: 0.18);
      canvas.drawArc(rect, _start, _sweep, false, track);

      final ratio = r.ratio.clamp(0.0, 1.0) * progress;
      if (ratio <= 0) continue;
      final fill = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: _start,
          endAngle: _start + _sweep,
          tileMode: TileMode.clamp,
          colors: [Color.lerp(r.color, Colors.white, 0.15)!, r.color],
          transform: const GradientRotation(0),
        ).createShader(rect);
      canvas.drawArc(rect, _start, _sweep * ratio, false, fill);

      // Over goal: a small marker at the end so it reads as "more than full".
      if (r.ratio > 1.05 && progress == 1) {
        final end = _start + _sweep;
        final dot = Offset(center.dx + radius * cos(end), center.dy + radius * sin(end));
        canvas.drawCircle(dot, stroke * 0.28, Paint()..color = gap);
      }
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.progress != progress || old.rings != rings;
}

/// Small coloured macro summary used under meal headers.
class MacroChips extends StatelessWidget {
  const MacroChips({super.key, required this.kcal, required this.protein, required this.carbs, required this.fat});

  final double kcal, protein, carbs, fat;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    final light = Theme.of(context).brightness == Brightness.light;
    Widget chip(String text, Color base) {
      final c = light ? Color.lerp(base, Colors.black, 0.4)! : base;
      return Container(
        margin: const EdgeInsets.only(right: 6, top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
        child: Text(
          text,
          style: style?.copyWith(color: c, fontWeight: FontWeight.w800),
        ),
      );
    }

    return Wrap(
      children: [
        chip('${kcal.round()} kcal', AppColors.kcal),
        chip('P ${protein.round()}', AppColors.protein),
        chip('C ${carbs.round()}', AppColors.carbs),
        chip('F ${fat.round()}', AppColors.fat),
      ],
    );
  }
}
