// Draws the original cartoon Bonnie icon and writes 1024 px PNGs. The app
// now ships an AI-generated picture instead; running this overwrites it.
// Run: flutter test test/tool/render_icon_test.dart --dart-define=OUT=assets/icon
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fitness_app/widgets/art/bonnie.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
