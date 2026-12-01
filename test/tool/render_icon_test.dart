// Draws the app icon (Bonnie the maltipoo) and writes 1024 px PNGs.
// Run: flutter test test/tool/render_icon_test.dart --dart-define=OUT=assets/icon
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _cream = Color(0xFFF4DEC0);
const _apricot = Color(0xFFE2B184);
const _apricotDark = Color(0xFFC98E5E);
const _muzzle = Color(0xFFFBF0DF);

/// Fluffy blob: a filled ellipse with a ring of bumps around it.
void _fluff(
  Canvas c,
  Offset center,
  double rx,
  double ry,
  Color color, {
  int bumps = 18,
  double bump = 0.24,
  double seed = 0,
}) {
  final p = Paint()..color = color;
  c.drawOval(Rect.fromCenter(center: center, width: rx * 2, height: ry * 2), p);
  for (var i = 0; i < bumps; i++) {
    final a = i / bumps * 2 * math.pi + seed;
    final r = math.min(rx, ry) * (bump + 0.05 * math.sin(i * 2.3 + seed));
    c.drawCircle(center + Offset(math.cos(a) * rx * 0.92, math.sin(a) * ry * 0.92), r, p);
  }
}

void _curls(Canvas c, Offset center, double rx, double ry, Color color, int n, double seed) {
  final p = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = rx * 0.035
    ..strokeCap = StrokeCap.round;
  final rnd = math.Random(seed.toInt());
  for (var i = 0; i < n; i++) {
    final a = rnd.nextDouble() * 2 * math.pi, d = 0.35 + rnd.nextDouble() * 0.55;
    final o = center + Offset(math.cos(a) * rx * d, math.sin(a) * ry * d);
    c.drawArc(Rect.fromCircle(center: o, radius: rx * 0.09), rnd.nextDouble() * 6, 2.2, false, p);
  }
}

void paintBonnie(Canvas c, double s, {bool background = true}) {
  if (background) {
    c.drawRect(
      Rect.fromLTWH(0, 0, s, s),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(s, s), const [Color(0xFFFF4FAE), Color(0xFFC8156F)]),
    );
  }
  final k = s / 1024;
  Offset o(double x, double y) => Offset(x * k, y * k);
  // Ears (behind the head), long and fluffy.
  for (final side in [-1.0, 1.0]) {
    for (var i = 0; i < 6; i++) {
      final y = 430.0 + i * 70, x = 512 + side * (260 + i * 6 + (i.isOdd ? 12 : 0));
      _fluff(
        c,
        o(x, y),
        95 * k,
        85 * k,
        i < 2 ? _apricot : _apricotDark.withValues(alpha: 1),
        bumps: 10,
        seed: i * 1.0,
      );
    }
    _curls(c, o(512 + side * 280, 600), 120 * k, 220 * k, const Color(0xFFB27B4E), 9, 7 + side);
  }
  // Head + top tuft.
  _fluff(c, o(512, 520), 255 * k, 245 * k, _cream, bumps: 22, seed: 0.3);
  _fluff(c, o(512, 300), 140 * k, 90 * k, _cream, bumps: 12, seed: 1.1);
  _curls(c, o(512, 430), 230 * k, 200 * k, const Color(0xFFE5C49C), 16, 3);
  // Muzzle.
  _fluff(c, o(512, 670), 175 * k, 130 * k, _muzzle, bumps: 16, bump: 0.2, seed: 0.7);
  // Eyes.
  for (final x in [415.0, 609.0]) {
    c.drawCircle(o(x, 540), 40 * k, Paint()..color = const Color(0xFF2A1A12));
    c.drawCircle(o(x + 12, 527), 12 * k, Paint()..color = Colors.white);
  }
  // Nose.
  final nose = Path()
    ..moveTo(o(462, 628).dx, o(462, 628).dy)
    ..quadraticBezierTo(o(512, 606).dx, o(512, 606).dy, o(562, 628).dx, o(562, 628).dy)
    ..quadraticBezierTo(o(566, 668).dx, o(566, 668).dy, o(512, 690).dx, o(512, 690).dy)
    ..quadraticBezierTo(o(458, 668).dx, o(458, 668).dy, o(462, 628).dx, o(462, 628).dy);
  c.drawPath(nose, Paint()..color = const Color(0xFF1B1210));
  c.drawOval(Rect.fromCenter(center: o(495, 628), width: 30 * k, height: 14 * k), Paint()..color = Colors.white24);
  // Mouth + little tongue.
  final mouth = Paint()
    ..color = const Color(0xFF6B4632)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 9 * k
    ..strokeCap = StrokeCap.round;
  c.drawLine(o(512, 690), o(512, 722), mouth);
  c.drawArc(Rect.fromCenter(center: o(482, 722), width: 60 * k, height: 40 * k), 0, math.pi * 0.85, false, mouth);
  c.drawArc(
    Rect.fromCenter(center: o(542, 722), width: 60 * k, height: 40 * k),
    math.pi * 0.15,
    math.pi * 0.85,
    false,
    mouth,
  );
  c.drawOval(
    Rect.fromCenter(center: o(512, 752), width: 44 * k, height: 40 * k),
    Paint()..color = const Color(0xFFFF7AA8),
  );
}

Future<void> _write(WidgetTester tester, String path, double size, void Function(Canvas) draw) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec));
  final img = await tester.runAsync(() => rec.endRecording().toImage(size.toInt(), size.toInt()));
  final bytes = await tester.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render icon', (tester) async {
    const out = String.fromEnvironment('OUT');
    if (out.isEmpty) return;
    Directory(out).createSync(recursive: true);
    await _write(tester, '$out/bonnie.png', 1024, (c) => paintBonnie(c, 1024));
    // Android adaptive foreground: dog only, scaled into the 66 % safe zone.
    await _write(tester, '$out/bonnie_foreground.png', 1024, (c) {
      c.translate(512 * 0.3, 512 * 0.3 + 20);
      c.scale(0.7);
      paintBonnie(c, 1024, background: false);
    });
  });
}
