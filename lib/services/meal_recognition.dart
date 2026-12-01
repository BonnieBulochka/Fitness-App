import '../models/food.dart';

/// One food the AI saw on the plate, matched to the food library.
class DetectedFood {
  final FoodItem food;
  final double grams;
  final double confidence; // 0–1
  const DetectedFood(this.food, this.grams, this.confidence);
}

/// Recognises the foods and portion sizes in a meal photo.
///
/// Production: the photo is uploaded to a Supabase Edge Function that asks a
/// vision model for {name, grams, confidence} per item and matches names to
/// the food database; the API key never ships in the app.
abstract class MealRecognizer {
  Future<List<DetectedFood>> recognise(String imagePath, List<FoodItem> library);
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
