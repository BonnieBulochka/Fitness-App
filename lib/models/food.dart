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

  /// kcal from macros (4/4/9), used when a label has no energy value.
  double get kcalFromMacros => protein * 4 + carbs * 4 + fat * 9;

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

enum UnitKind { mass, volume, count }

/// Units a food can be measured in, metric and US.
/// Volume is converted to weight at 1 g/ml (exact for water, close for most drinks).
enum FoodUnit {
  g('g', UnitKind.mass, 1),
  oz('oz', UnitKind.mass, 28.3495),
  lb('lb', UnitKind.mass, 453.592),
  ml('ml', UnitKind.volume, 1),
  flOz('fl oz', UnitKind.volume, 29.5735),
  cup('cup', UnitKind.volume, 240),
  tbsp('tbsp', UnitKind.volume, 14.787),
  tsp('tsp', UnitKind.volume, 4.929),
  piece('piece', UnitKind.count, 1),
  serving('serving', UnitKind.count, 1);

  const FoodUnit(this.label, this.kind, this.factor);
  final String label;
  final UnitKind kind;

  /// Grams (mass) or millilitres (volume) in one unit.
  final double factor;

  String format(double amount) {
    final n = amount == amount.roundToDouble() ? '${amount.round()}' : amount.toStringAsFixed(1);
    final plural = kind == UnitKind.count && amount != 1 ? 's' : '';
    return '$n $label$plural';
  }
}

/// A product or ingredient in the food library.
class FoodItem {
  final String id;
  final String name;
  final String? brand;
  final String? barcode;

  /// Per 100 g / 100 ml. Zero for products only known per piece.
  final Macros per100g;

  /// Nutrition per piece/serving when the label gives it per piece.
  final Macros? perPiece;

  /// Weight of one piece/serving, when known (e.g. an apple ≈ 180 g).
  final double? pieceGrams;

  /// True for drinks: shown per 100 ml and logged in ml by default.
  final bool liquid;

  /// The basis the nutrition was entered in, e.g. 1 piece or 30 g, for editing.
  final double basisAmount;
  final FoodUnit basisUnit;

  /// Optional vitamins/minerals, e.g. {'Vitamin C (mg)': 53}.
  final Map<String, double> micros;
  final FoodSource source;

  /// User products marked as shared go to the community library (after review).
  final bool shared;

  const FoodItem({
    required this.id,
    required this.name,
    required this.per100g,
    this.perPiece,
    this.pieceGrams,
    this.liquid = false,
    this.basisAmount = 100,
    this.basisUnit = FoodUnit.g,
    this.brand,
    this.barcode,
    this.micros = const {},
    this.source = FoodSource.user,
    this.shared = false,
  });

  String get displayName => brand == null || brand!.isEmpty ? name : '$name · $brand';

  bool get _pieceOnly => perPiece != null && pieceGrams == null;

  /// Units this food can be logged in.
  List<FoodUnit> get units => [
    if (!_pieceOnly) ...[
      ...FoodUnit.values.where((u) => u.kind == (liquid ? UnitKind.volume : UnitKind.mass)),
      ...FoodUnit.values.where((u) => u.kind == (liquid ? UnitKind.mass : UnitKind.volume)),
    ],
    if (perPiece != null || pieceGrams != null) FoodUnit.piece,
  ];

  /// Unit and amount offered first when logging.
  (double, FoodUnit) get defaultPortion => _pieceOnly || (pieceGrams != null && basisUnit.kind == UnitKind.count)
      ? (1, FoodUnit.piece)
      : (100, liquid ? FoodUnit.ml : FoodUnit.g);

  /// Weight in grams of [amount] [unit], when it can be worked out.
  double? gramsFor(double amount, FoodUnit unit) => switch (unit.kind) {
    UnitKind.count => pieceGrams == null ? null : amount * pieceGrams!,
    _ => amount * unit.factor,
  };

  /// Nutrition of [amount] [unit], or null if this food can't be measured that way.
  Macros? macrosFor(double amount, FoodUnit unit) {
    if (unit.kind == UnitKind.count) {
      if (perPiece != null) return perPiece!.scale(amount);
      if (pieceGrams != null) return per100g.scale(amount * pieceGrams! / 100);
      return null;
    }
    if (_pieceOnly) return null;
    return per100g.scale(amount * unit.factor / 100);
  }

  /// Short description of the nutrition basis for lists, e.g. "per 100 g".
  String get basisLabel => _pieceOnly ? 'per piece' : (liquid ? 'per 100 ml' : 'per 100 g');
  Macros get listMacros => _pieceOnly ? perPiece! : per100g;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'barcode': barcode,
    'per100g': per100g.toJson(),
    if (perPiece != null) 'perPiece': perPiece!.toJson(),
    'pieceGrams': pieceGrams,
    'liquid': liquid,
    'basisAmount': basisAmount,
    'basisUnit': basisUnit.name,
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
    perPiece: j['perPiece'] == null ? null : Macros.fromJson(Map<String, dynamic>.from(j['perPiece'] as Map)),
    pieceGrams: (j['pieceGrams'] as num?)?.toDouble(),
    liquid: j['liquid'] as bool? ?? false,
    basisAmount: (j['basisAmount'] as num?)?.toDouble() ?? 100,
    basisUnit: FoodUnit.values.byName(j['basisUnit'] as String? ?? 'g'),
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

  /// What the user entered, e.g. "2 pieces" or "1 cup". Empty means grams.
  final String quantity;

  /// Macros of this portion, frozen at log time.
  final Macros macros;

  /// Amount and unit as entered, so the portion can be edited later.
  final double? amount;
  final FoodUnit? unit;

  const DiaryEntry({
    required this.id,
    required this.date,
    required this.mealId,
    required this.foodId,
    required this.foodName,
    required this.grams,
    required this.macros,
    this.quantity = '',
    this.amount,
    this.unit,
  });

  /// The portion as entered (older entries: grams).
  (double, FoodUnit) get portion => (amount ?? grams, unit ?? FoodUnit.g);

  String get quantityLabel => quantity.isNotEmpty ? quantity : '${grams.round()} g';

  DiaryEntry copyTo({required String id, required DateTime date, String? mealId}) => DiaryEntry(
    id: id,
    date: date,
    mealId: mealId ?? this.mealId,
    foodId: foodId,
    foodName: foodName,
    grams: grams,
    macros: macros,
    quantity: quantity,
    amount: amount,
    unit: unit,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'amount': amount,
    'unit': unit?.name,
    'mealId': mealId,
    'foodId': foodId,
    'foodName': foodName,
    'grams': grams,
    'macros': macros.toJson(),
    'quantity': quantity,
  };

  factory DiaryEntry.fromJson(Map<String, dynamic> j) => DiaryEntry(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    mealId: j['mealId'] as String,
    foodId: j['foodId'] as String,
    foodName: j['foodName'] as String,
    grams: (j['grams'] as num).toDouble(),
    macros: Macros.fromJson(Map<String, dynamic>.from(j['macros'] as Map)),
    quantity: j['quantity'] as String? ?? '',
    amount: (j['amount'] as num?)?.toDouble(),
    unit: j['unit'] == null ? null : FoodUnit.values.byName(j['unit'] as String),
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
