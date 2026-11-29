import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/food.dart';

/// Looks up a barcode in Open Food Facts (free, ODbL-licensed).
///
/// Production note: if you redistribute a database that combines OFF data
/// with your own, the ODbL share-alike terms apply. Keep OFF-derived rows
/// separate from user products and attribute OFF in the app.
class OpenFoodFactsClient {
  OpenFoodFactsClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<FoodItem?> lookup(String barcode) async {
    final uri = Uri.https('world.openfoodfacts.org', '/api/v2/product/$barcode.json', {
      'fields': 'product_name,brands,nutriments',
    });
    final res = await _client
        .get(uri, headers: {'User-Agent': 'FitnessAppPoC/0.1'})
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['status'] != 1) return null;
    return parseProduct(barcode, Map<String, dynamic>.from(body['product'] as Map));
  }

  static FoodItem? parseProduct(String barcode, Map<String, dynamic> p) {
    final n = Map<String, dynamic>.from(p['nutriments'] as Map? ?? {});
    double? v(String k) {
      final x = n[k];
      if (x is num) return x.toDouble();
      if (x is String) return double.tryParse(x.replaceAll(',', '.'));
      return null;
    }

    final kcal = v('energy-kcal_100g') ?? ((v('energy_100g') ?? 0) / 4.184);
    final name = (p['product_name'] as String?)?.trim();
    if (name == null || name.isEmpty) return null;
    return FoodItem(
      id: 'off_$barcode',
      name: name,
      brand: (p['brands'] as String?)?.split(',').first.trim(),
      barcode: barcode,
      source: FoodSource.scanned,
      per100g: Macros(
        kcal: kcal.roundToDouble(),
        protein: v('proteins_100g') ?? 0,
        fat: v('fat_100g') ?? 0,
        carbs: v('carbohydrates_100g') ?? 0,
        fiber: v('fiber_100g'),
        sugar: v('sugars_100g'),
      ),
    );
  }
}
