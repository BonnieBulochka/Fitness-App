// Renders contact sheets of every technique move from four camera angles.
// Run: flutter test test/tool/render_moves_test.dart --dart-define=OUT=/path/prefix
// Writes <prefix>_1.png, <prefix>_2.png (mannequin) and <prefix>_bonnie.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fitness_app/data/seed_data.dart';
import 'package:fitness_app/theme.dart';
import 'package:fitness_app/widgets/technique/dummy.dart';
import 'package:fitness_app/widgets/technique/moves.dart';
import 'package:fitness_app/widgets/technique/muscles.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _sheet(WidgetTester tester, String path, List<String> ids, {bool bonnie = false}) async {
  const cell = 1.0 * int.fromEnvironment('CELL', defaultValue: 170);
  const yaws = [0.0, 35.0, 90.0, 270.0];
  final colors = DummyColors.of(buildTheme(Brightness.dark), bonnie: bonnie);
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  canvas.drawRect(Rect.fromLTWH(0, 0, cell * 4, cell * ids.length), Paint()..color = AppColors.navy);
  for (var i = 0; i < ids.length; i++) {
    final m = moveFor(ids[i]) ?? idle;
    final b = DummyPainter.boundsOf(m);
    for (var k = 0; k < 4; k++) {
      canvas.save();
      canvas.translate(k * cell, i * cell);
      canvas.clipRect(const Rect.fromLTWH(0, 0, cell, cell));
      final t = k == 0 ? 0.0 : 0.5 / m.reps;
      DummyPainter(
        m,
        t,
        colors,
        b,
        yaw: yaws[k],
        bonnie: bonnie,
        muscles: musclesFor(ids[i]),
      ).paint(canvas, const Size(cell, cell));
      canvas.restore();
    }
  }
  final img = await tester.runAsync(() => rec.endRecording().toImage((cell * 4).toInt(), (cell * ids.length).toInt()));
  final bytes = await tester.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render sheets', (tester) async {
    const out = String.fromEnvironment('OUT');
    if (out.isEmpty) return;
    const only = String.fromEnvironment('IDS');
    if (only.isNotEmpty) {
      final ids = only.split(',');
      for (var i = 0; i < ids.length; i += 8) {
        await _sheet(
          tester,
          '${out}_ids${i ~/ 8}.png',
          ids.sublist(i, (i + 8).clamp(0, ids.length)),
          bonnie: const bool.fromEnvironment('BONNIE'),
        );
      }
      return;
    }
    final ids = exerciseLibrary.map((e) => e.demoId).toSet().toList();
    await _sheet(tester, '${out}_1.png', ids.sublist(0, 16));
    await _sheet(tester, '${out}_2.png', ids.sublist(16, ids.length));
    await _sheet(tester, '${out}_bonnie.png', [
      'ex_squat',
      'ex_hip_thrust',
      'ex_lateral_raise',
      'ex_pushup',
    ], bonnie: true);
  });
}
