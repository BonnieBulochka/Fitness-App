/// A weekly check-in: body measurements, photo and how the user feels.
class CheckIn {
  final String id;
  final DateTime date;
  final double? weightKg;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;

  /// Local file paths of progress photos (front/side/back).
  final List<String> photoPaths;

  /// 1–5 self-ratings useful for a coach.
  final int? energy;
  final int? sleep;
  final int? hunger;
  final int? stress;
  final String notes;

  /// Average daily active kcal from Apple Health / Health Connect for the week.
  final double? avgActiveKcal;

  const CheckIn({
    required this.id,
    required this.date,
    this.weightKg,
    this.waistCm,
    this.hipsCm,
    this.armCm,
    this.thighCm,
    this.photoPaths = const [],
    this.energy,
    this.sleep,
    this.hunger,
    this.stress,
    this.notes = '',
    this.avgActiveKcal,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weightKg': weightKg,
    'waistCm': waistCm,
    'hipsCm': hipsCm,
    'armCm': armCm,
    'thighCm': thighCm,
    'photoPaths': photoPaths,
    'energy': energy,
    'sleep': sleep,
    'hunger': hunger,
    'stress': stress,
    'notes': notes,
    'avgActiveKcal': avgActiveKcal,
  };

  factory CheckIn.fromJson(Map<String, dynamic> j) {
    double? d(String k) => (j[k] as num?)?.toDouble();
    return CheckIn(
      id: j['id'] as String,
      date: DateTime.parse(j['date'] as String),
      weightKg: d('weightKg'),
      waistCm: d('waistCm'),
      hipsCm: d('hipsCm'),
      armCm: d('armCm'),
      thighCm: d('thighCm'),
      photoPaths: (j['photoPaths'] as List? ?? []).cast<String>(),
      energy: j['energy'] as int?,
      sleep: j['sleep'] as int?,
      hunger: j['hunger'] as int?,
      stress: j['stress'] as int?,
      notes: j['notes'] as String? ?? '',
      avgActiveKcal: d('avgActiveKcal'),
    );
  }
}

enum RecipeVisibility { private, community }

class Recipe {
  final String id;
  final String title;
  final String author;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;

  /// Per serving.
  final double kcal;
  final double protein;
  final double fat;
  final double carbs;
  final RecipeVisibility visibility;

  /// Recipes published by the app owner (featured).
  final bool official;
  final bool mine;

  const Recipe({
    required this.id,
    required this.title,
    required this.author,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.kcal,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.visibility = RecipeVisibility.private,
    this.official = false,
    this.mine = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'servings': servings,
    'ingredients': ingredients,
    'steps': steps,
    'kcal': kcal,
    'protein': protein,
    'fat': fat,
    'carbs': carbs,
    'visibility': visibility.name,
    'official': official,
    'mine': mine,
  };

  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
    id: j['id'] as String,
    title: j['title'] as String,
    author: j['author'] as String,
    servings: j['servings'] as int,
    ingredients: (j['ingredients'] as List).cast<String>(),
    steps: (j['steps'] as List).cast<String>(),
    kcal: (j['kcal'] as num).toDouble(),
    protein: (j['protein'] as num).toDouble(),
    fat: (j['fat'] as num).toDouble(),
    carbs: (j['carbs'] as num).toDouble(),
    visibility: RecipeVisibility.values.byName(j['visibility'] as String),
    official: j['official'] as bool? ?? false,
    mine: j['mine'] as bool? ?? false,
  );
}
