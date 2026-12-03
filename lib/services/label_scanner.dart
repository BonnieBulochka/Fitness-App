import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'label_parser.dart';

/// A piece of recognised text with its box (any consistent unit, y down).
class TextPiece {
  const TextPiece(this.text, this.x, this.y, this.w, this.h);
  final String text;
  final double x, y, w, h;
  double get cy => y + h / 2;
}

/// Rebuilds table rows from loose text pieces: label and value of a
/// nutrition table row are often recognised separately.
String rowsToText(List<TextPiece> pieces) {
  if (pieces.isEmpty) return '';
  final heights = pieces.map((p) => p.h).toList()..sort();
  final lineH = heights[heights.length ~/ 2];
  final sorted = [...pieces]..sort((a, b) => a.cy.compareTo(b.cy));
  final rows = <List<TextPiece>>[];
  final centres = <double>[];
  for (final p in sorted) {
    // Join the nearest row whose centre is within half a line height.
    var best = -1;
    var bestD = lineH * 0.55;
    for (var i = rows.length - 1; i >= 0 && i >= rows.length - 4; i--) {
      final d = (p.cy - centres[i]).abs();
      if (d < bestD) {
        best = i;
        bestD = d;
      }
    }
    if (best < 0) {
      rows.add([p]);
      centres.add(p.cy);
    } else {
      rows[best].add(p);
      centres[best] = rows[best].map((e) => e.cy).reduce((a, b) => a + b) / rows[best].length;
    }
  }
  return rows.map((r) => (r..sort((a, b) => a.x.compareTo(b.x))).map((p) => p.text).join(' ')).join('\n');
}

/// Reads nutrition labels on the device. iOS uses Apple Vision through a
/// small platform channel (ML Kit's models are not bundled when iOS plugins
/// are built with Swift Package Manager, and it aborted the app). Android
/// uses ML Kit.
class LabelScanner {
  static const _channel = MethodChannel('befit/text_recognition');

  bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  TextRecognizer? _mlkit;
  TextRecognizer get _recognizer => _mlkit ??= TextRecognizer(script: TextRecognitionScript.latin);

  Future<void> close() async => _mlkit?.close();

  static List<TextPiece> _fromChannel(List<Object?>? raw) => [
    for (final m in (raw ?? const []).cast<Map<Object?, Object?>>())
      TextPiece(
        m['text']! as String,
        (m['x']! as num).toDouble(),
        (m['y']! as num).toDouble(),
        (m['w']! as num).toDouble(),
        (m['h']! as num).toDouble(),
      ),
  ];

  static List<TextPiece> _fromMlKit(RecognizedText r) => [
    for (final b in r.blocks)
      for (final l in b.lines)
        TextPiece(l.text, l.boundingBox.left, l.boundingBox.top, l.boundingBox.width, l.boundingBox.height),
  ];

  Future<String> readImage(String path) async {
    if (_ios) {
      return rowsToText(_fromChannel(await _channel.invokeListMethod<Object?>('recognizeFile', {'path': path})));
    }
    return rowsToText(_fromMlKit(await _recognizer.processImage(InputImage.fromFilePath(path))));
  }

  Future<ParsedLabel> scanImage(String path) async => NutritionLabelParser.parse(await readImage(path));

  /// One live camera frame (BGRA on iOS, NV21 on Android).
  Future<ParsedLabel> scanFrame(CameraImage image, {int rotation = 90}) async {
    final List<TextPiece> pieces;
    if (_ios) {
      final plane = image.planes.first;
      pieces = _fromChannel(
        await _channel.invokeListMethod<Object?>('recognizeBgra', {
          'bytes': plane.bytes,
          'width': image.width,
          'height': image.height,
          'bytesPerRow': plane.bytesPerRow,
          'rotation': rotation,
        }),
      );
    } else {
      final plane = image.planes.first;
      final input = InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotationValue.fromRawValue(rotation) ?? InputImageRotation.rotation90deg,
          format: InputImageFormat.nv21,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
      pieces = _fromMlKit(await _recognizer.processImage(input));
    }
    return NutritionLabelParser.parse(rowsToText(pieces));
  }
}
