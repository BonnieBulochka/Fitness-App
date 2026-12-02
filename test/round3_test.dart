import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/data/seed_data.dart';
import 'package:fitness_app/models/food.dart';
import 'package:fitness_app/models/profile.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/screens/foods/product_form_screen.dart';
import 'package:fitness_app/services/data_export.dart';
import 'package:fitness_app/services/plan_generator.dart';
import 'package:fitness_app/services/report.dart';
import 'package:fitness_app/services/report_pdf.dart';
import 'package:fitness_app/widgets/technique/dummy.dart';
import 'package:fitness_app/widgets/technique/moves.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final p = await SharedPreferences.getInstance();
  return ProviderContainer(overrides: [localStoreProvider.overrideWithValue(LocalStore(p))]);
}

FoodItem _std(String id) => standardFoods.firstWhere((f) => f.id == id);

void main() {
  group('food units', () {
    test('basic foods that were missing are in the library', () {
      final names = standardFoods.map((f) => f.name.toLowerCase()).join('|');
      for (final n in ['kiwi', 'cherries', 'buckwheat', 'strawberries', 'turkey', 'cottage', 'skyr']) {
        expect(names, contains(n));
      }
      expect(standardFoods.map((f) => f.id).toSet().length, standardFoods.length, reason: 'unique ids');
    });

    test('grams, ounces, pieces and cups convert correctly', () {
      final kiwi = _std('std_kiwi'); // 61 kcal / 100 g, 69 g a piece
      expect(kiwi.macrosFor(150, FoodUnit.g)!.kcal, closeTo(91.5, 0.01));
      expect(kiwi.macrosFor(1, FoodUnit.oz)!.kcal, closeTo(61 * 0.283495, 0.01));
      expect(kiwi.macrosFor(2, FoodUnit.piece)!.kcal, closeTo(61 * 1.38, 0.01));
      expect(kiwi.units, contains(FoodUnit.piece));
      final milk = _std('std_milk_whole');
      expect(milk.defaultPortion, (100, FoodUnit.ml));
      expect(milk.macrosFor(1, FoodUnit.cup)!.kcal, closeTo(61 * 2.4, 0.01));
    });

    test('a product known only per piece can only be logged in pieces', () {
      const bar = FoodItem(
        id: 'bar',
        name: 'Bar',
        per100g: Macros.zero,
        perPiece: Macros(kcal: 200, protein: 20, fat: 7, carbs: 18),
        basisAmount: 1,
        basisUnit: FoodUnit.piece,
      );
      expect(bar.units, [FoodUnit.piece]);
      expect(bar.macrosFor(100, FoodUnit.g), isNull);
      expect(bar.macrosFor(2, FoodUnit.piece)!.protein, 40);
      expect(FoodItem.fromJson(bar.toJson()).macrosFor(1, FoodUnit.piece)!.kcal, 200);
    });

    test('logging in pieces records the quantity; meals copy to other days', () async {
      final c = await _container();
      final diary = c.read(diaryProvider.notifier);
      expect(
        diary.log(
          day: DateTime(2026, 12, 1),
          mealId: 'breakfast',
          food: _std('std_egg'),
          amount: 2,
          unit: FoodUnit.piece,
        ),
        isTrue,
      );
      final e = c.read(diaryProvider).single;
      expect(e.quantityLabel, '2 pieces');
      expect(e.grams, 100);
      diary.copyTo([e], [DateTime(2026, 12, 2), DateTime(2026, 12, 3)]);
      expect(c.read(diaryProvider).map((x) => x.date.day), [1, 2, 3]);
    });
  });

  testWidgets('product form needs energy, protein, carbs and fat; per-serving values are normalised', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    FoodItem? saved;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(LocalStore(p))],
        child: MaterialApp(
          home: Builder(
            builder: (ctx) => TextButton(
              onPressed: () async =>
                  saved = await Navigator.of(ctx)
                      .push<FoodItem>(MaterialPageRoute(builder: (_) => const ProductFormScreen())),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Barcode'), findsNothing);
    expect(find.textContaining('optional'), findsNothing);
    await tester.enterText(find.byKey(const Key('productName')), 'Granola bites');
    await tester.enterText(find.byKey(const Key('basisAmount')), '40');
    await tester.enterText(find.byKey(const Key('protein')), '8');
    await tester.tap(find.byKey(const Key('saveProduct')));
    await tester.pumpAndSettle();
    expect(saved, isNull, reason: 'kcal, carbs and fat still missing');
    expect(find.text('Required'), findsWidgets);
    await tester.enterText(find.byKey(const Key('kcal')), '180');
    await tester.enterText(find.byKey(const Key('carbs')), '24');
    await tester.enterText(find.byKey(const Key('fat')), '6');
    await tester.tap(find.byKey(const Key('saveProduct')));
    await tester.pumpAndSettle();
    expect(saved, isNotNull);
    expect(saved!.per100g.kcal, closeTo(450, 0.01)); // 180 kcal per 40 g
    expect(saved!.macrosFor(40, FoodUnit.g)!.protein, closeTo(8, 0.01));
  });

  test('every exercise has a technique animation that stays on screen', () {
    for (final e in exerciseLibrary) {
      final m = moveFor(e.demoId);
      expect(m, isNotNull, reason: e.id);
      final b = DummyPainter.boundsOf(m!);
      expect(b.width, lessThan(4), reason: e.id);
      expect(b.height, lessThan(4), reason: e.id);
      expect(m.duration.inSeconds, inInclusiveRange(5, 7), reason: e.id);
    }
  });

  test('check-in waits for weight, waist and three photos before the coach reviews', () {
    final c = CheckIn(id: '1', date: DateTime(2026, 12, 1), weightKg: 70, photos: const {PhotoPose.front: 'f'});
    expect(c.missingForReview, ['waist', 'side photo', 'back photo']);
  });

  test('fat-loss plan has a deficit, cardio, steps and glute focus', () {
    const p = UserProfile(
      goal: FitnessGoal.loseFat,
      sex: Sex.female,
      age: 30,
      heightCm: 165,
      weightKg: 70,
      trainingDaysPerWeek: 4,
      targetAreas: ['Rounder, bigger glutes', 'Tiny waist'],
      place: TrainingPlace.other,
      placeOther: 'outdoor park',
    );
    final plan = generatePlan(p);
    expect(plan.goals.kcal, lessThan(p.tdee));
    expect(plan.cardioMinutesPerWeek, greaterThanOrEqualTo(120));
    expect(plan.steps, 10000);
    expect(plan.focusExercises, contains('ex_hip_thrust'));
    expect(plan.programmes, containsAll(['prog_glutes', 'prog_back']));
    expect(plan.strategy.join(' '), contains('outdoor park'));
    expect(UserProfile.fromJson(p.toJson()).targetAreas, p.targetAreas);
  });

  test('weekly report summarises the period and exports PDF and CSV', () async {
    final from = DateTime(2026, 11, 23), to = DateTime(2026, 11, 29);
    final r = ProgressReport(
      'Weekly progress report',
      from,
      to,
      ReportInput(
        name: 'Alex',
        profile: null,
        goals: const MacroGoals(kcal: 1800, protein: 140),
        activityGoals: const ActivityGoals(steps: 8000, waterMl: 2000, workoutsPerWeek: 2),
        checkIns: [
          CheckIn(id: 'a', date: DateTime(2026, 11, 16), weightKg: 71, waistCm: 80),
          CheckIn(id: 'b', date: DateTime(2026, 11, 29), weightKg: 70.2, waistCm: 79, wins: 'PR', energy: 4),
        ],
        diary: [
          for (var d = 23; d <= 29; d++)
            DiaryEntry(
              id: '$d',
              date: DateTime(2026, 11, d),
              mealId: 'lunch',
              foodId: 'x',
              foodName: 'x, "special"',
              grams: 100,
              macros: const Macros(kcal: 1800, protein: 120, fat: 60, carbs: 180),
            ),
        ],
        completedMeals: const {'2026-11-24|lunch'},
        workouts: [
          WorkoutLog(
            id: 'w1',
            routineId: 'r',
            routineName: 'Legs',
            date: DateTime(2026, 11, 20),
            sets: const [SetLog(exerciseId: 'ex_squat', reps: 8, weightKg: 50)],
          ),
          WorkoutLog(
            id: 'w2',
            routineId: 'r',
            routineName: 'Legs',
            date: DateTime(2026, 11, 25),
            sets: const [SetLog(exerciseId: 'ex_squat', reps: 8, weightKg: 55)],
          ),
        ],
        cardio: [
          CardioSession(id: 'c', date: DateTime(2026, 11, 26), type: CardioType.walking, minutes: 40, kcal: 180),
        ],
        steps: const {'2026-11-23': 9000, '2026-11-24': 6000},
        water: const {'2026-11-23': 2500},
        coach: const [],
      ),
    );
    expect(r.loggedDays, 7);
    expect(r.before!.weightKg, 71);
    expect(r.achievements, contains('Lost 0.8 kg'));
    expect(r.achievements, contains('1 personal record'));
    expect(r.shortcomings.join(), contains('Protein below target'));
    expect(r.mealsCompleted, 1);
    expect(r.avgSteps, 7500);
    final pdf = await buildReportPdf(r);
    expect(String.fromCharCodes(pdf.take(4)), '%PDF');
    final csv = exportCsv(r);
    expect(csv.keys, hasLength(5));
    expect(csv.values.firstWhere((v) => v.startsWith('date,meal')), contains('"x, ""special"""'));
  });
}
