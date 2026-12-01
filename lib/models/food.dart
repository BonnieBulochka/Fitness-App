/// Nutrition values per 100 g (or 100 ml).
class Macros {
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
  final double? fiber;
  final double? sugar;

  const Macros({
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.fiber,
    this.sugar,
  });

  static const zero = Macros(kcal: 0, protein: 0, fat: 0, carbs: 0);

  Macros operator +(Macros o) => Macros(
    kcal: kcal + o.kcal,
    protein: protein + o.protein,
    fat: fat + o.fat,
    carbs: carbs + o.carbs,
    fiber: (fiber ?? 0) + (o.fiber ?? 0),
    sugar: (sugar ?? 0) + (o.sugar ?? 0),
  );

  Macros scale(double factor) => Macros(
    kcal: kcal * factor,
    protein: protein * factor,
    fat: fat * factor,
    carbs: carbs * factor,
    fiber: fiber == null ? null : fiber! * factor,
    sugar: sugar == null ? null : sugar! * factor,
  );

  Map<String, dynamic> toJson() => {
    'kcal': kcal,
    'protein': protein,
    'fat': fat,
    'carbs': carbs,
    if (fiber != null) 'fiber': fiber,
    if (sugar != null) 'sugar': sugar,
  };

  factory Macros.fromJson(Map<String, dynamic> j) => Macros(
    kcal: (j['kcal'] as num).toDouble(),
    protein: (j['protein'] as num).toDouble(),
    fat: (j['fat'] as num).toDouble(),
    carbs: (j['carbs'] as num).toDouble(),
    fiber: (j['fiber'] as num?)?.toDouble(),
    sugar: (j['sugar'] as num?)?.toDouble(),
  );
}

enum FoodSource { standard, user, scanned }

/// A product or ingredient in the food library.
class FoodItem {
  final String id;
  final String name;
  final String? brand;
  final String? barcode;

  /// Per 100 g / 100 ml.
  final Macros per100g;

  /// Optional vitamins/minerals, e.g. {'Vitamin C (mg)': 53}.
  final Map<String, double> micros;
  final FoodSource source;

  /// User products marked as shared go to the community library (after review).
  final bool shared;

  const FoodItem({
    required this.id,
    required this.name,
    required this.per100g,
    this.brand,
    this.barcode,
    this.micros = const {},
    this.source = FoodSource.user,
    this.shared = false,
  });

  String get displayName => brand == null || brand!.isEmpty ? name : '$name · $brand';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'barcode': barcode,
    'per100g': per100g.toJson(),
    'micros': micros,
    'source': source.name,
    'shared': shared,
  };

  factory FoodItem.fromJson(Map<String, dynamic> j) => FoodItem(
    id: j['id'] as String,
    name: j['name'] as String,
    brand: j['brand'] as String?,
    barcode: j['barcode'] as String?,
    per100g: Macros.fromJson(Map<String, dynamic>.from(j['per100g'] as Map)),
    micros: (j['micros'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toDouble())),
    source: FoodSource.values.byName(j['source'] as String? ?? 'user'),
    shared: j['shared'] as bool? ?? false,
  );
}

/// A meal slot in the diary. Breakfast, lunch and dinner exist by default.
class MealSlot {
  final String id;
  final String name;
  final bool isDefault;

  const MealSlot({required this.id, required this.name, this.isDefault = false});

  MealSlot rename(String newName) => MealSlot(id: id, name: newName, isDefault: isDefault);

  static const defaults = [
    MealSlot(id: 'breakfast', name: 'Breakfast', isDefault: true),
    MealSlot(id: 'lunch', name: 'Lunch', isDefault: true),
    MealSlot(id: 'dinner', name: 'Dinner', isDefault: true),
  ];

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'isDefault': isDefault};

  factory MealSlot.fromJson(Map<String, dynamic> j) =>
      MealSlot(id: j['id'] as String, name: j['name'] as String, isDefault: j['isDefault'] as bool? ?? false);
}

/// One logged portion of a food in a meal on a given day.
class DiaryEntry {
  final String id;
  final DateTime date; // date only (local midnight)
  final String mealId;
  final String foodId;
  final String foodName;
  final double grams;

  /// Macros of this portion, frozen at log time.
  final Macros macros;

  const DiaryEntry({
    required this.id,
    required this.date,
    required this.mealId,
    required this.foodId,
    required this.foodName,
    required this.grams,
    required this.macros,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'mealId': mealId,
    'foodId': foodId,
    'foodName': foodName,
    'grams': grams,
    'macros': macros.toJson(),
  };

  factory DiaryEntry.fromJson(Map<String, dynamic> j) => DiaryEntry(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    mealId: j['mealId'] as String,
    foodId: j['foodId'] as String,
    foodName: j['foodName'] as String,
    grams: (j['grams'] as num).toDouble(),
    macros: Macros.fromJson(Map<String, dynamic>.from(j['macros'] as Map)),
  );
}

class MacroGoals {
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;

  const MacroGoals({this.kcal = 2000, this.protein = 130, this.fat = 65, this.carbs = 220});

  Map<String, dynamic> toJson() => {'kcal': kcal, 'protein': protein, 'fat': fat, 'carbs': carbs};

  factory MacroGoals.fromJson(Map<String, dynamic> j) => MacroGoals(
    kcal: (j['kcal'] as num).toDouble(),
    protein: (j['protein'] as num).toDouble(),
    fat: (j['fat'] as num).toDouble(),
    carbs: (j['carbs'] as num).toDouble(),
  );
}
