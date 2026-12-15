import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../backend/backend.dart';
import '../backend/sync_controller.dart' show backendProvider;
import '../data/providers.dart';
import 'label_parser.dart';

/// [maxSide] px on the long side, turned upright, as a JPEG data URL for the
/// AI. Null if [bytes] is not a picture.
String? _toDataUrl((Uint8List, int) job) {
  final (bytes, maxSide) = job;
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final image = img.bakeOrientation(decoded);
  final longest = image.width >= image.height ? image.width : image.height;
  final small = longest <= maxSide
      ? image
      : image.width >= image.height
      ? img.copyResize(image, width: maxSide)
      : img.copyResize(image, height: maxSide);
  return 'data:image/jpeg;base64,${base64Encode(img.encodeJpg(small, quality: 85))}';
}

Future<String> photoDataUrl(String path, {int maxSide = 1280}) async {
  final url = await compute(_toDataUrl, (await File(path).readAsBytes(), maxSide));
  if (url == null) throw const BackendException('This photo could not be opened. Please take another one.');
  return url;
}

/// The AI may look at photos on this phone: subscribed, with the AI consent.
final aiPhotosAvailableProvider = Provider<bool>((ref) {
  final a = ref.watch(accountProvider);
  return ref.watch(backendProvider).enabled && a.isRegistered && a.premium && ref.watch(aiConsentProvider);
});

/// Reads a nutrition label in any language with the AI (subscribers). Finds
/// the product name too. Null where the AI may not be used.
final aiLabelReaderProvider = Provider<Future<ParsedLabel> Function(String path)?>((ref) {
  if (!ref.watch(aiPhotosAvailableProvider)) return null;
  final backend = ref.watch(backendProvider);
  return (path) async => ParsedLabel.fromAi(
    await backend.callFunction('coach', {'mode': 'label', 'image': await photoDataUrl(path, maxSide: 1600)}),
  );
});
