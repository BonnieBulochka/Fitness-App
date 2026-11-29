import 'package:fitness_app/services/label_parser.dart';
import 'package:fitness_app/services/open_food_facts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NutritionLabelParser', () {
    test('EU label, values on the same line', () {
      const text = '''
Nutrition information per 100g
Energy 1046kJ / 250kcal
Fat 9.5g
of which saturates 3.1g
Carbohydrate 30g
of which sugars 12g
Fibre 4.2g
Protein 8.0g
Salt 0.5g
''';
      final r = NutritionLabelParser.parse(text);
      expect(r.kcal, 250);
      expect(r.fat, 9.5);
      expect(r.carbs, 30);
      expect(r.sugar, 12);
      expect(r.fiber, 4.2);
      expect(r.protein, 8.0);
    });

    test('German label with comma decimals and values on the next line', () {
      const text = '''
Nährwerte pro 100 g
Energie
1550 kJ / 370 kcal
Fett
12,5 g
davon gesättigte Fettsäuren
2,0 g
Kohlenhydrate
55,3 g
davon Zucker
20,1 g
Ballaststoffe
6,0 g
Eiweiß
9,2 g
''';
      final r = NutritionLabelParser.parse(text);
      expect(r.kcal, 370);
      expect(r.fat, 12.5);
      expect(r.carbs, 55.3);
      expect(r.sugar, 20.1);
      expect(r.fiber, 6.0);
      expect(r.protein, 9.2);
    });

    test('US label', () {
      const text = '''
Nutrition Facts
Calories 230
Total Fat 8g
Saturated Fat 1g
Total Carbohydrate 37g
Dietary Fiber 4g
Total Sugars 12g
Protein 3g
''';
      final r = NutritionLabelParser.parse(text);
      expect(r.kcal, 230);
      expect(r.fat, 8);
      expect(r.carbs, 37);
      expect(r.fiber, 4);
      expect(r.sugar, 12);
      expect(r.protein, 3);
    });

    test('kJ only is converted to kcal', () {
      final r = NutritionLabelParser.parse('Energy 418 kJ\nProtein 5 g');
      expect(r.kcal, 100);
      expect(r.protein, 5);
    });

    test('unreadable text gives empty result', () {
      expect(NutritionLabelParser.parse('hello world').isEmpty, isTrue);
    });
  });

  test('Open Food Facts product is mapped to a scanned food', () {
    final f = OpenFoodFactsClient.parseProduct('5000159407236', {
      'product_name': 'Peanut Bar',
      'brands': 'Brand A, Brand B',
      'nutriments': {
        'energy-kcal_100g': 510,
        'proteins_100g': 9.1,
        'fat_100g': '27,5',
        'carbohydrates_100g': 58,
        'fiber_100g': 2.4,
      },
    })!;
    expect(f.name, 'Peanut Bar');
    expect(f.brand, 'Brand A');
    expect(f.barcode, '5000159407236');
    expect(f.per100g.kcal, 510);
    expect(f.per100g.fat, 27.5);
    expect(f.per100g.fiber, 2.4);
  });
}
