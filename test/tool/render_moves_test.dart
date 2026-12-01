// Renders a contact sheet of every technique move (start / peak) to a PNG.
// Run: flutter test test/tool/render_moves_test.dart --dart-define=OUT=/path/sheet.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fitness_app/data/seed_data.dart';
import 'package:fitness_app/theme.dart';
import 'package:fitness_app/widgets/technique/dummy.dart';
import 'package:fitness_app/widgets/technique/moves.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('render sheet', (tester) async {
    const out = String.fromEnvironment('OUT');
    if (out.isEmpty) return;
    final colors = DummyColors.of(buildTheme(Brightness.dark));
    const cell = 220.0;
    final ids = exerciseLibrary.map((e) => e.id).toList();
    const cols = 6; // 3 exercises per row × (start, peak)
    final rows = (ids.length / 3).ceil();
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    canvas.drawRect(const Rect.fromLTWH(0, 0, cols * cell, 9999), Paint()..color = AppColors.navy);
    for (var i = 0; i < ids.length; i++) {
      final m = moveFor(ids[i]) ?? idle;
      final b = DummyPainter.boundsOf(m);
      for (var k = 0; k < 2; k++) {
        final x = ((i % 3) * 2 + k) * cell, y = (i ~/ 3) * cell;
        canvas.save();
        canvas.translate(x, y);
        canvas.clipRect(const Rect.fromLTWH(0, 0, cell, cell));
        // t = 0 is the first key; t at 1/(2*reps) of a rep is the far key.
        final t = k == 0 ? 0.0 : 0.5 / m.reps;
        DummyPainter(m, t, colors, b).paint(canvas, const Size(cell, cell - 18));
        final tp = TextPainter(
          text: TextSpan(
            text: ids[i].substring(3),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, const Offset(4, cell - 16));
        canvas.restore();
      }
    }
    final img = await tester.runAsync(() => rec.endRecording().toImage((cols * cell).toInt(), (rows * cell).toInt()));
    final bytes = await tester.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
    File(out).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
