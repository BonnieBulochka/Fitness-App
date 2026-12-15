import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../backend/backend.dart';
import '../backend/sync_controller.dart' show backendProvider;
import '../data/providers.dart' show newId;
import '../models/food.dart';
import 'ai_photo.dart';

/// One food the AI saw on the plate.
class DetectedFood {
  final FoodItem food;
  final double grams;
  final double confidence; // 0–1
  const DetectedFood(this.food, this.grams, this.confidence);
}

/// Recognises the foods and portion sizes in a meal photo. Throws a
/// [BackendException] with a message for the user if it can't.
abstract class MealRecognizer {
  Future<List<DetectedFood>> recognise(String imagePath, List<FoodItem> library);
}

/// The real one when the app has a server; the stand-in only in builds
/// without one (development, tests).
final mealRecognizerProvider = Provider<MealRecognizer>((ref) {
  final backend = ref.watch(backendProvider);
  return backend.enabled ? RemoteMealRecognizer(backend) : MockMealRecognizer();
});

/// Sends the photo to the `coach` server function, which asks the AI.
class RemoteMealRecognizer implements MealRecognizer {
  RemoteMealRecognizer(this._backend);
  final Backend _backend;

  @override
  Future<List<DetectedFood>> recognise(String imagePath, List<FoodItem> library) async =>
      parse(await _backend.callFunction('coach', {'mode': 'meal', 'image': await photoDataUrl(imagePath)}), library);

  /// The AI's answer as foods: one from the library when its name matches,
  /// otherwise a new one with the nutrition the AI estimated.
  static List<DetectedFood> parse(Map<String, dynamic> answer, List<FoodItem> library) {
    final out = <DetectedFood>[];
    for (final raw in (answer['items'] as List? ?? const []).whereType<Map>()) {
      final name = raw['name'];
      final grams = raw['grams'];
      if (name is! String || name.trim().isEmpty || grams is! num || grams <= 0) continue;
      double? n(String k) {
        final v = (raw['per100g'] as Map?)?[k];
        return v is num && v >= 0 ? v.toDouble() : null;
      }

      final known = _match(name, library);
      final kcal = n('kcal');
      if (known == null && kcal == null) continue;
      out.add(
        DetectedFood(
          known ??
              FoodItem(
                id: newId('ai'),
                name: name.trim(),
                per100g: Macros(kcal: kcal!, protein: n('protein') ?? 0, fat: n('fat') ?? 0, carbs: n('carbs') ?? 0),
              ),
          grams.toDouble(),
          (raw['confidence'] as num?)?.toDouble().clamp(0, 1).toDouble() ?? 0.5,
        ),
      );
    }
    return out;
  }

  static Set<String> _words(String s) => {
    for (final w in s.toLowerCase().split(RegExp(r'[^\p{L}]+', unicode: true)))
      if (w.isNotEmpty) w,
  };

  /// Only the same words count as the same food: "rice" is not "rice cake".
  static FoodItem? _match(String name, List<FoodItem> library) {
    final words = _words(name);
    if (words.isEmpty) return null;
    for (final f in library) {
      if (f.macrosFor(100, FoodUnit.g) == null) continue;
      final w = _words(f.name);
      if (w.length == words.length && w.containsAll(words)) return f;
    }
    return null;
  }
}

/// Offline stand-in: always "sees" a typical balanced plate so the whole flow
/// (review, correct, log) can be tried without the backend.
class MockMealRecognizer implements MealRecognizer {
  @override
  Future<List<DetectedFood>> recognise(String imagePath, List<FoodItem> library) async {
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    FoodItem? find(String id) => library.where((f) => f.id == id).firstOrNull;
    return [
      for (final (id, grams, conf) in const [
        ('std_chicken_breast', 140.0, 0.92),
        ('std_rice_white', 160.0, 0.86),
        ('std_broccoli', 90.0, 0.81),
        ('std_olive_oil', 5.0, 0.42),
      ])
        if (find(id) case final f?) DetectedFood(f, grams, conf),
    ];
  }
}
