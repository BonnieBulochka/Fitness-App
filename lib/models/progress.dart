import '../services/app_files.dart';

/// The three standard progress-photo angles.
enum PhotoPose {
  front('Front'),
  side('Side'),
  back('Back');

  const PhotoPose(this.label);
  final String label;
}

/// A weekly check-in: body measurements, photos and how the user feels.
class CheckIn {
  final String id;
  final DateTime date;
  final double? weightKg;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;

  /// Local file path of each progress photo by pose.
  final Map<PhotoPose, String> photos;

  List<String> get photoPaths => [for (final p in PhotoPose.values) ?photos[p]];

  /// 1–5 self-ratings useful for a coach.
  final int? energy;
  final int? sleep;
  final int? hunger;
  final int? stress;
  final String notes;

  /// More self-ratings, 1–5 (higher is better, except soreness).
  final int? motivation;
  final int? digestion;
  final int? soreness;
  final int? dietAdherence;
  final int? trainingAdherence;

  /// Menstrual cycle phase this week, if the user tracks it (helps explain water retention).
  final String? cyclePhase;
  final String wins;
  final String challenges;

  /// Averages from the app's tracking for the week before the check-in.
  final int? avgSteps;
  final int? avgWaterMl;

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
    this.photos = const {},
    this.energy,
    this.sleep,
    this.hunger,
    this.stress,
    this.notes = '',
    this.avgActiveKcal,
    this.motivation,
    this.digestion,
    this.soreness,
    this.dietAdherence,
    this.trainingAdherence,
    this.cyclePhase,
    this.wins = '',
    this.challenges = '',
    this.avgSteps,
    this.avgWaterMl,
  });

  /// What the coach needs before reviewing: weight, waist and all three photos.
  List<String> get missingForReview => [
    if (weightKg == null) 'weight',
    if (waistCm == null) 'waist',
    for (final p in PhotoPose.values)
      if (!photos.containsKey(p)) '${p.label.toLowerCase()} photo',
  ];

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weightKg': weightKg,
    'waistCm': waistCm,
    'hipsCm': hipsCm,
    'armCm': armCm,
    'thighCm': thighCm,
    'photos': {for (final e in photos.entries) e.key.name: e.value},
    'energy': energy,
    'sleep': sleep,
    'hunger': hunger,
    'stress': stress,
    'notes': notes,
    'avgActiveKcal': avgActiveKcal,
    'motivation': motivation,
    'digestion': digestion,
    'soreness': soreness,
    'dietAdherence': dietAdherence,
    'trainingAdherence': trainingAdherence,
    'cyclePhase': cyclePhase,
    'wins': wins,
    'challenges': challenges,
    'avgSteps': avgSteps,
    'avgWaterMl': avgWaterMl,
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
      photos: _readPhotos(j),
      energy: j['energy'] as int?,
      sleep: j['sleep'] as int?,
      hunger: j['hunger'] as int?,
      stress: j['stress'] as int?,
      notes: j['notes'] as String? ?? '',
      avgActiveKcal: d('avgActiveKcal'),
      motivation: j['motivation'] as int?,
      digestion: j['digestion'] as int?,
      soreness: j['soreness'] as int?,
      dietAdherence: j['dietAdherence'] as int?,
      trainingAdherence: j['trainingAdherence'] as int?,
      cyclePhase: j['cyclePhase'] as String?,
      wins: j['wins'] as String? ?? '',
      challenges: j['challenges'] as String? ?? '',
      avgSteps: j['avgSteps'] as int?,
      avgWaterMl: j['avgWaterMl'] as int?,
    );
  }

  static Map<PhotoPose, String> _readPhotos(Map<String, dynamic> j) {
    final m = j['photos'] as Map?;
    if (m != null) {
      return {for (final e in m.entries) PhotoPose.values.byName(e.key as String): currentPath(e.value as String)};
    }
    // Older check-ins stored an unlabelled list: treat them as front/side/back.
    final legacy = (j['photoPaths'] as List? ?? []).cast<String>();
    return {for (var i = 0; i < legacy.length && i < 3; i++) PhotoPose.values[i]: currentPath(legacy[i])};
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

  /// Breakfast, Dessert, Baking, Savoury … (filters and the cover colour).
  final String category;

  /// Total time in minutes, if known.
  final int? minutes;

  /// Picture of the dish: an asset (`assets/recipes/…`), a file on this
  /// phone, or a web address for shared recipes.
  final String? image;

  /// A tip or a remark shown under the method.
  final String note;

  /// The account that shared it (community recipes from the server only),
  /// so the user can block its author.
  final String? authorId;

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
    this.category = 'Other',
    this.minutes,
    this.image,
    this.note = '',
    this.authorId,
  });

  Recipe copyWith({String? image, RecipeVisibility? visibility, String? author}) => Recipe(
    id: id,
    title: title,
    author: author ?? this.author,
    servings: servings,
    ingredients: ingredients,
    steps: steps,
    kcal: kcal,
    protein: protein,
    fat: fat,
    carbs: carbs,
    visibility: visibility ?? this.visibility,
    official: official,
    mine: mine,
    category: category,
    minutes: minutes,
    image: image ?? this.image,
    note: note,
    authorId: authorId,
  );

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
    'category': category,
    'minutes': minutes,
    'image': image,
    'note': note,
    if (authorId != null) 'authorId': authorId,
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
    category: j['category'] as String? ?? 'Other',
    minutes: j['minutes'] as int?,
    image: j['image'] as String?,
    note: j['note'] as String? ?? '',
    authorId: j['authorId'] as String?,
  );
}
