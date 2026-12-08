import 'food.dart';

enum FitnessGoal {
  loseFat('Lose fat', 'Drop body fat while keeping muscle'),
  recomposition('Body recomposition', 'Lose fat and build muscle at the same time'),
  leanGain('Lean muscle gain', 'Build muscle with minimal fat gain'),
  bulk('Bulk', 'Maximise muscle and strength gain'),
  maintain('Maintain & tone', 'Keep your weight, improve shape and fitness'),
  competitionPrep('Competition prep', 'Stage-ready conditioning (bikini / fitness)');

  const FitnessGoal(this.label, this.description);
  final String label;
  final String description;
}

enum Sex { female, male, other }

enum ActivityLevel {
  sedentary('Mostly sitting', 'Desk job, < 5,000 steps', 1.2),
  light('Lightly active', '5,000–7,500 steps', 1.375),
  moderate('Moderately active', '7,500–10,000 steps', 1.55),
  active('Very active', '10,000–15,000 steps or physical job', 1.725),
  athlete('Athlete', '15,000+ steps, training twice a day', 1.9);

  const ActivityLevel(this.label, this.description, this.factor);
  final String label;
  final String description;
  final double factor;
}

enum Experience {
  beginner('Beginner', 'Less than 1 year of consistent training'),
  intermediate('Intermediate', '1–3 years'),
  advanced('Advanced', '3+ years, follows a structured programme');

  const Experience(this.label, this.description);
  final String label;
  final String description;
}

enum TrainingPlace { gym, home, both, other }

/// Areas the user wants to focus on.
const targetAreaOptions = [
  'Rounder, bigger glutes',
  'Tiny waist',
  'Defined back / V-taper',
  'Toned arms',
  'Flat, defined abs',
  'Lean, toned legs',
  'Rounder shoulders',
  'Better posture',
  'Overall strength',
];

enum DietStyle { omnivore, pescatarian, vegetarian, vegan, other }

// Coach-intake choices (asked after subscribing). Stored as their labels, so
// the AI coach reads them as written.
const trainingTypeOptions = [
  'Strength / weights',
  'Cardio machines',
  'Running or walking',
  'HIIT / circuits',
  'Pilates',
  'Yoga / mobility',
  'Group classes',
  'Cycling / spinning',
  'Swimming',
  'Team or racket sports',
];

const trainingGoalOptions = [
  'Get stronger',
  'Build muscle',
  'Lose fat',
  'Better endurance and fitness',
  'Mobility and flexibility',
  'Better posture, less back pain',
  'Sport performance',
  'More energy, feel healthier',
  'Get ready for an event',
];

const workoutTimeOptions = ['Early morning', 'Morning', 'Midday', 'Afternoon', 'Evening', 'It varies'];

const equipmentOptions = [
  'Dumbbells',
  'Resistance bands',
  'Kettlebell',
  'Barbell and plates',
  'Pull-up bar',
  'Bench',
  'Cardio machine',
  'Bodyweight only',
];

const hungriestOptions = ['Morning', 'Midday', 'Afternoon', 'Evening', 'Late at night', 'About the same all day'];

const cookingTimeOptions = ['Under 15 min', '15–30 min', '30–60 min', 'I enjoy longer cooking', 'I prep meals ahead'];

/// Answers from the onboarding questionnaire. Everything the AI coach needs
/// to build a programme and set macros.
/// Screening before a nutrition plan.
enum Pregnancy {
  no('No'),
  pregnant('Pregnant'),
  breastfeeding('Breastfeeding'),
  trying('Trying to conceive');

  const Pregnancy(this.label);
  final String label;
}

/// Medical conditions that change what a safe plan looks like.
enum Condition {
  diabetes('Diabetes (type 1 or 2)'),
  kidney('Kidney disease'),
  heart('Heart disease'),
  bloodPressure('High blood pressure'),
  thyroid('Thyroid condition'),
  gi('Digestive condition (e.g. IBD, coeliac)'),
  medication('Medication that affects appetite or weight'),
  other('Other');

  const Condition(this.label);
  final String label;
}

class UserProfile {
  final FitnessGoal goal;
  final Sex sex;
  final int age;
  final double heightCm;
  final double weightKg;
  final double? targetWeightKg;
  final ActivityLevel activity;
  final Experience experience;
  final int trainingDaysPerWeek;
  final TrainingPlace place;
  final String placeOther;
  final List<String> targetAreas;

  /// Free text when sex is "other".
  final String sexOther;

  /// True once the AI-coach questionnaire (focus areas, training, recovery,
  /// nutrition) has been answered. Registration only asks the basics.
  final bool coachIntakeDone;
  final double sleepHours;
  final int stress; // 1–5
  final DietStyle diet;
  final int mealsPerDay;
  final String allergies;
  final String injuries;
  final String notes;

  /// Safety screening. [screened] is false for profiles made before it
  /// existed: the plan then stays at a cautious default until it's answered.
  final bool screened;
  final Pregnancy pregnancy;
  final bool eatingDisorderHistory;
  final List<Condition> conditions;
  final String conditionsOther;

  // Coach intake, workouts: what they like doing, what they want from it,
  // when and how long they train, and what equipment they have.
  final List<String> trainingTypes;
  final List<String> trainingGoals;
  final String workoutTime;
  final int sessionMinutes;
  final List<String> equipment;
  final String exercisesToAvoid;

  // Coach intake, meals: when they eat, when they are hungriest, foods to
  // build the meal plan around, and how much time they have to cook.
  final String firstMealTime; // 'HH:mm', '' if not answered
  final String lastMealTime;
  final String hungriestTime;
  final String favouriteFoods;
  final String cookingTime;

  const UserProfile({
    required this.goal,
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    this.targetWeightKg,
    this.activity = ActivityLevel.light,
    this.experience = Experience.beginner,
    this.trainingDaysPerWeek = 3,
    this.place = TrainingPlace.gym,
    this.placeOther = '',
    this.targetAreas = const [],
    this.sexOther = '',
    this.coachIntakeDone = false,
    this.sleepHours = 7,
    this.stress = 3,
    this.diet = DietStyle.omnivore,
    this.mealsPerDay = 3,
    this.allergies = '',
    this.injuries = '',
    this.notes = '',
    this.screened = false,
    this.pregnancy = Pregnancy.no,
    this.eatingDisorderHistory = false,
    this.conditions = const [],
    this.conditionsOther = '',
    this.trainingTypes = const [],
    this.trainingGoals = const [],
    this.workoutTime = '',
    this.sessionMinutes = 60,
    this.equipment = const [],
    this.exercisesToAvoid = '',
    this.firstMealTime = '',
    this.lastMealTime = '',
    this.hungriestTime = '',
    this.favouriteFoods = '',
    this.cookingTime = '',
  });

  /// Minutes a week they can give to training.
  int get weeklyTrainingMinutes => trainingDaysPerWeek * sessionMinutes;

  /// Body mass index.
  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  /// Mifflin–St Jeor.
  double get bmr =>
      10 * weightKg +
      6.25 * heightCm -
      5 * age +
      switch (sex) {
        Sex.male => 5,
        Sex.female => -161,
        Sex.other => -78, // midpoint of the two formulas
      };

  double get tdee => bmr * activity.factor;

  String get placeLabel => switch (place) {
    TrainingPlace.gym => 'gym',
    TrainingPlace.home => 'home',
    TrainingPlace.both => 'gym and home',
    TrainingPlace.other => placeOther.isEmpty ? 'other' : placeOther,
  };

  /// Starting macro targets. The coach adjusts them weekly from real results.
  MacroGoals recommendedGoals() {
    final (kcalFactor, proteinPerKg) = switch (goal) {
      FitnessGoal.loseFat => (0.80, 2.2),
      FitnessGoal.recomposition => (0.93, 2.2),
      FitnessGoal.leanGain => (1.08, 2.0),
      FitnessGoal.bulk => (1.15, 1.8),
      FitnessGoal.maintain => (1.0, 1.8),
      FitnessGoal.competitionPrep => (0.75, 2.5),
    };
    final kcal = (tdee * kcalFactor / 10).round() * 10.0;
    final protein = (weightKg * proteinPerKg).roundToDouble();
    final minFat = weightKg * (goal == FitnessGoal.competitionPrep ? 0.6 : 0.8);
    final fat = (kcal * 0.25 / 9).clamp(minFat, double.infinity).roundToDouble();
    final carbs = ((kcal - protein * 4 - fat * 9) / 4).clamp(50.0, double.infinity).roundToDouble();
    return MacroGoals(kcal: kcal, protein: protein, fat: fat, carbs: carbs);
  }

  Map<String, dynamic> toJson() => {
    'goal': goal.name,
    'sex': sex.name,
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'targetWeightKg': targetWeightKg,
    'activity': activity.name,
    'experience': experience.name,
    'trainingDaysPerWeek': trainingDaysPerWeek,
    'place': place.name,
    'placeOther': placeOther,
    'targetAreas': targetAreas,
    'sexOther': sexOther,
    'coachIntakeDone': coachIntakeDone,
    'sleepHours': sleepHours,
    'stress': stress,
    'diet': diet.name,
    'mealsPerDay': mealsPerDay,
    'allergies': allergies,
    'injuries': injuries,
    'notes': notes,
    'screened': screened,
    'pregnancy': pregnancy.name,
    'eatingDisorderHistory': eatingDisorderHistory,
    'conditions': conditions.map((c) => c.name).toList(),
    'conditionsOther': conditionsOther,
    'trainingTypes': trainingTypes,
    'trainingGoals': trainingGoals,
    'workoutTime': workoutTime,
    'sessionMinutes': sessionMinutes,
    'weeklyTrainingMinutes': weeklyTrainingMinutes,
    'equipment': equipment,
    'exercisesToAvoid': exercisesToAvoid,
    'firstMealTime': firstMealTime,
    'lastMealTime': lastMealTime,
    'hungriestTime': hungriestTime,
    'favouriteFoods': favouriteFoods,
    'cookingTime': cookingTime,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    goal: FitnessGoal.values.byName(j['goal'] as String),
    sex: Sex.values.byName(j['sex'] as String),
    age: j['age'] as int,
    heightCm: (j['heightCm'] as num).toDouble(),
    weightKg: (j['weightKg'] as num).toDouble(),
    targetWeightKg: (j['targetWeightKg'] as num?)?.toDouble(),
    activity: ActivityLevel.values.byName(j['activity'] as String),
    experience: Experience.values.byName(j['experience'] as String),
    trainingDaysPerWeek: j['trainingDaysPerWeek'] as int,
    place: TrainingPlace.values.byName(j['place'] as String),
    placeOther: j['placeOther'] as String? ?? '',
    targetAreas: (j['targetAreas'] as List? ?? []).cast<String>(),
    sexOther: j['sexOther'] as String? ?? '',
    coachIntakeDone: j['coachIntakeDone'] as bool? ?? false,
    sleepHours: (j['sleepHours'] as num).toDouble(),
    stress: j['stress'] as int,
    diet: DietStyle.values.byName(j['diet'] as String),
    mealsPerDay: j['mealsPerDay'] as int,
    allergies: j['allergies'] as String? ?? '',
    injuries: j['injuries'] as String? ?? '',
    notes: j['notes'] as String? ?? '',
    screened: j['screened'] as bool? ?? false,
    pregnancy: Pregnancy.values.asNameMap()[j['pregnancy']] ?? Pregnancy.no,
    eatingDisorderHistory: j['eatingDisorderHistory'] as bool? ?? false,
    conditions: [for (final c in (j['conditions'] as List? ?? const [])) ?Condition.values.asNameMap()[c]],
    conditionsOther: j['conditionsOther'] as String? ?? '',
    trainingTypes: (j['trainingTypes'] as List? ?? []).cast<String>(),
    trainingGoals: (j['trainingGoals'] as List? ?? []).cast<String>(),
    workoutTime: j['workoutTime'] as String? ?? '',
    sessionMinutes: j['sessionMinutes'] as int? ?? 60,
    equipment: (j['equipment'] as List? ?? []).cast<String>(),
    exercisesToAvoid: j['exercisesToAvoid'] as String? ?? '',
    firstMealTime: j['firstMealTime'] as String? ?? '',
    lastMealTime: j['lastMealTime'] as String? ?? '',
    hungriestTime: j['hungriestTime'] as String? ?? '',
    favouriteFoods: j['favouriteFoods'] as String? ?? '',
    cookingTime: j['cookingTime'] as String? ?? '',
  );
}
