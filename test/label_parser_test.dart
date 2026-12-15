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

    void check(String text, double kcal, double protein, double fat, double carbs) {
      final r = NutritionLabelParser.parse(text);
      expect((r.kcal, r.protein, r.fat, r.carbs), (kcal, protein, fat, carbs), reason: text);
    }

    test('plain Russian text on the package, wrapped over lines', () {
      check(
        'Пищевая ценность в 100 г продукта: белки - 12,5 г, жиры - 3,2 г,\n'
        'углеводы - 60 г.\nЭнергетическая ценность 1330 кДж/318 ккал',
        318,
        12.5,
        3.2,
        60, //
      );
      check(
        'Состав: мука пшеничная, сахар, жир растительный, белок яичный 3%, соль.\n'
        'Пищевая ценность на 100 г: белков 7,0 г; жиров 10,0 г, в том числе насыщенные жирные кислоты 4,1 г; '
        'углеводов 65 г, в т.ч. сахара 20 г. Калорийность: 380 ккал',
        380,
        7,
        10,
        65,
      );
      check('Белки/жиры/углеводы: 12/5/60 г. 333 ккал', 333, 12, 5, 60);
      check(
        'В 100 г: белок 18, жир 9, углеводы 3,3. Энергетическая ценность (калорийность) – 169 ккал / 706 кДж',
        169,
        18,
        9,
        3.3,
      );
    });

    test('Russian table', () {
      final r = NutritionLabelParser.parse('''
Пищевая ценность 100 г
Энергетическая ценность 1046 кДж / 250 ккал
Жиры 9,5 г
из них насыщенные 3,1 г
Углеводы 30 г
из них сахара 12 г
Пищевые волокна 4,2 г
Белки 8,О г
Соль 0,5 г
''');
      expect((r.kcal, r.fat, r.carbs, r.sugar, r.fiber, r.protein), (250, 9.5, 30, 12, 4.2, 8));
    });

    test('plain text in English and German, amount before or after', () {
      check('Per 100 g: 12 g protein, 5 g fat, 60 g carbohydrate, 333 kcal', 333, 12, 5, 60);
      check(
        'Nährwerte pro 100 g: Fett 12,5 g, Kohlenhydrate 55 g, Eiweiß 9,2 g, Energie\n370 kcal',
        370,
        9.2,
        12.5,
        55,
      );
    });

    test('Polish, Turkish, Ukrainian, Chinese, Arabic, Japanese and Korean', () {
      check(
        'Wartość energetyczna 1046 kJ / 250 kcal\nTłuszcz 9,5 g\nw tym kwasy tłuszczowe nasycone 3 g\n'
        'Węglowodany 30 g\nw tym cukry 12 g\nBiałko 8 g',
        250,
        8,
        9.5,
        30,
      );
      check(
        'Enerji 250 kcal\nYağ 9,5 g\nDoymuş yağ 3 g\nKarbonhidrat 30 g\nŞekerler 12 g\nProtein 8 g',
        250,
        8,
        9.5,
        30,
      );
      check('Поживна цінність на 100 г: білки 8 г, жири 9,5 г, вуглеводи 30 г, 250 ккал', 250, 8, 9.5, 30);
      check('营养成分表 每100克\n能量1500千焦\n蛋白质6.5克\n脂肪10.2克\n碳水化合物70.1克', 359, 6.5, 10.2, 70.1);
      check('القيمة الغذائية لكل 100 غ\nبروتين 12 غ\nدهون 5 غ\nكربوهيدرات 60 غ\nسعرات حرارية 340', 340, 12, 5, 60);
      check('エネルギー 250kcal\nたんぱく質 8.0g\n脂質 9.5g\n炭水化物 30g\n食塩相当量 0.5g', 250, 8, 9.5, 30);
      check('열량 250 kcal\n탄수화물 30 g\n당류 12 g\n단백질 8 g\n지방 9.5 g\n포화지방 3 g\n나트륨 500 mg', 250, 8, 9.5, 30);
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
