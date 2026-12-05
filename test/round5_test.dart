import 'package:fitness_app/data/exercise_catalog.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/data/seed_data.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/models/food.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/screens/onboarding/consent.dart';
import 'package:fitness_app/screens/workouts/cardio_screen.dart';
import 'package:fitness_app/screens/workouts/routine_editor_screen.dart';
import 'package:fitness_app/services/label_parser.dart';
import 'package:fitness_app/services/label_scanner.dart';
import 'package:fitness_app/widgets/keyboard_done_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(ProviderContainer, LocalStore)> _container() async {
  SharedPreferences.setMockInitialValues({});
  final store = LocalStore(await SharedPreferences.getInstance());
  return (ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]), store);
}

ConsentRecord _consent({bool photos = true, bool ai = false}) => ConsentRecord(
  termsVersion: termsVersion,
  privacyVersion: privacyVersion,
  acceptedAt: DateTime.utc(2026, 12, 1),
  healthData: true,
  photos: photos,
  aiProcessing: ai,
);

void main() {
  group('consent', () {
    test('photo consent is mandatory; every change is logged and the log survives deletion', () async {
      final (c, store) = await _container();
      final account = c.read(accountProvider.notifier);
      account.register(email: 'a@b.co', name: 'A', consent: _consent(photos: false));
      expect(c.read(accountProvider).canTrack, isFalse);

      account.updateConsent(_consent(), source: 'consent prompt');
      expect(c.read(accountProvider).canTrack, isTrue);
      account.updateConsent(_consent(ai: true), source: 'AI coach');

      final log = c.read(consentLogProvider);
      expect(log.where((e) => e.purpose == ConsentPurpose.photos).map((e) => e.granted), [false, true]);
      expect(log.last.purpose, ConsentPurpose.aiProcessing);
      expect(log.last.source, 'AI coach');

      await account.deleteAccountAndData();
      final kept = store.readList('consent_log');
      expect(kept.length, greaterThan(log.length), reason: 'withdrawals appended');
      expect(kept.last['granted'], isFalse);
      expect(kept.last['source'], 'account deletion');
    });

    testWidgets('a guest is asked for consent before entering personal data', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      bool? result;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [localStoreProvider.overrideWithValue(store)],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () async => result = await ensureDataConsent(context, ref, source: 'first workout'),
                child: const Text('start'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('start'));
      await tester.pumpAndSettle();
      expect(find.text('Before you continue'), findsOneWidget);
      FilledButton agree() => tester.widget<FilledButton>(find.byKey(const Key('agreeConsent')));
      expect(agree().onPressed, isNull);

      for (final doc in ['termsDoc', 'privacyDoc']) {
        await tester.tap(find.byKey(Key(doc)));
        await tester.pumpAndSettle();
        for (var i = 0; i < 300 && find.byKey(const Key('acceptDocument')).evaluate().isEmpty; i++) {
          await tester.tap(find.byKey(const Key('scrollDocument')));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const Key('acceptDocument')));
        await tester.pumpAndSettle();
      }
      for (final k in ['acceptHealth', 'acceptPhotos']) {
        await tester.ensureVisible(find.byKey(Key(k)));
        await tester.tap(find.byKey(Key(k)));
        await tester.pump();
      }
      expect(agree().onPressed, isNotNull);
      await tester.tap(find.byKey(const Key('agreeConsent')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      final log = store.readList('consent_log');
      expect(log.every((e) => e['source'] == 'first workout' && e['subject'] == null), isTrue);
      // Optional consents are logged too, as declined.
      expect(
        {for (final e in log) e['purpose']: e['granted']},
        {
          'terms': true,
          'privacy': true,
          'healthData': true,
          'photos': true,
          'healthConnection': false,
          'aiProcessing': false,
          'marketing': false,
        },
      );
    });
  });

  group('label scanning', () {
    test('label and value recognised separately are joined into rows', () {
      final text = rowsToText(const [
        TextPiece('Protein', 0.1, 0.50, 0.2, 0.03),
        TextPiece('Energy', 0.1, 0.30, 0.2, 0.03),
        TextPiece('12 g', 0.7, 0.505, 0.1, 0.03),
        TextPiece('1510 kJ / 360 kcal', 0.5, 0.302, 0.4, 0.03),
        TextPiece('Fat', 0.1, 0.40, 0.2, 0.03),
        TextPiece('5.5 g', 0.7, 0.398, 0.1, 0.03),
        TextPiece('Carbohydrate', 0.1, 0.45, 0.3, 0.03),
        TextPiece('65 g', 0.7, 0.452, 0.1, 0.03),
      ]);
      final r = NutritionLabelParser.parse(text);
      expect([r.kcal, r.fat, r.carbs, r.protein], [360, 5.5, 65, 12]);
      expect(r.plausible, isTrue);
    });

    test('readings are merged across frames and checked against 4/4/9', () {
      const a = ParsedLabel(kcal: 360, protein: 12);
      const b = ParsedLabel(fat: 5.5, carbs: 65);
      final m = b.merge(a);
      expect(m.complete, isTrue);
      expect(m.plausible, isTrue);
      expect(const ParsedLabel(kcal: 900, protein: 12, fat: 5.5, carbs: 65).plausible, isFalse);
    });
  });

  group('diary', () {
    test('a logged portion can be changed in place', () async {
      final (c, _) = await _container();
      final semolina = const FoodItem(
        id: 'semolina',
        name: 'Semolina',
        per100g: Macros(kcal: 353, protein: 13, fat: 1.1, carbs: 76.9),
      );
      c.read(diaryProvider.notifier).log(day: DateTime(2026, 12, 2), mealId: 'breakfast', food: semolina, grams: 100);
      final e = c.read(diaryProvider).single;
      expect(e.portion, (100.0, FoodUnit.g));
      c.read(diaryProvider.notifier).updatePortion(e, 70, FoodUnit.g, food: semolina);
      final edited = c.read(diaryProvider).single;
      expect(edited.id, e.id);
      expect(edited.grams, 70);
      expect(edited.macros.kcal, closeTo(247.1, 0.01));
      // Without the food (deleted), the logged macros are scaled.
      c.read(diaryProvider.notifier).updatePortion(edited, 35, FoodUnit.g);
      expect(c.read(diaryProvider).single.macros.kcal, closeTo(123.55, 0.01));
    });

    test('a copied meal pastes into another meal on another day', () async {
      final (c, _) = await _container();
      final oats = c.read(foodLibraryProvider.notifier).byId('std_oats')!;
      c.read(diaryProvider.notifier).log(day: DateTime(2026, 12, 1), mealId: 'breakfast', food: oats, grams: 50);
      final copied = CopiedMeal(mealName: 'Breakfast', from: DateTime(2026, 12, 1), entries: c.read(diaryProvider));
      c.read(mealClipboardProvider.notifier).copy(copied);
      c.read(diaryProvider.notifier).copyTo(copied.entries, [DateTime(2026, 12, 5)], mealId: 'dinner');
      final pasted = c.read(diaryProvider).where((e) => e.date == DateTime(2026, 12, 5)).single;
      expect(pasted.mealId, 'dinner');
      expect(pasted.grams, 50);
    });
  });

  group('workouts', () {
    test('the library has equipment variants and coaching scenarios', () {
      final ids = exerciseLibrary.map((e) => e.id).toSet();
      expect(ids.length, exerciseLibrary.length, reason: 'ids are unique');
      expect(exerciseLibrary.length, greaterThan(90));
      expect(ids, containsAll(['ex_rdl', 'ex_rdl_db', 'ex_hack_squat', 'ex_leg_press', 'ex_hip_thrust_machine']));
      final hack = exerciseById('ex_hack_squat');
      expect(variationsOf(hack).any((v) => v.contains('45°') && v.contains('glutes')), isTrue);
      expect(variationsOf(hack).any((v) => v.contains('parallel') && v.contains('quads')), isTrue);
      expect(tempoNote, contains('2–3 seconds'));
    });

    testWidgets('an exercise can be inserted between two others and moved', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      const routine = WorkoutRoutine(
        id: 'r',
        name: 'Legs',
        exercises: [
          RoutineExercise(exerciseId: 'ex_hip_thrust'),
          RoutineExercise(exerciseId: 'ex_rdl'),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [localStoreProvider.overrideWithValue(store)],
          child: const MaterialApp(home: RoutineEditorScreen(routine: routine)),
        ),
      );
      await tester.tap(find.byKey(const Key('exMenu_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Insert exercise below'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('exerciseSearch')), 'leg press');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leg press (45°)'));
      await tester.pumpAndSettle();
      expect(find.text('2. Leg press (45°)'), findsOneWidget);
      expect(find.text('3. Romanian deadlift (barbell)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('exMenu_2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move up'));
      await tester.pumpAndSettle();
      expect(find.text('2. Romanian deadlift (barbell)'), findsOneWidget);
    });
  });

  testWidgets('cardio shows today or the last 7 days with daily averages', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    final today = DateTime.now();
    await store.writeList('cardio', [
      CardioSession(id: 'a', date: today, type: CardioType.walking, minutes: 30, kcal: 150).toJson(),
      CardioSession(
        id: 'b',
        date: today.subtract(const Duration(days: 3)),
        type: CardioType.cycling,
        minutes: 40,
        kcal: 340,
      ).toJson(),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(store)],
        child: const MaterialApp(home: Scaffold(body: CardioList())),
      ),
    );
    expect(find.text('30'), findsOneWidget); // today's minutes
    expect(find.text('avg 10/day'), findsOneWidget); // 70 min / 7 days
    expect(find.text('Cycling / bike'), findsNothing);
    await tester.tap(find.text('Last 7 days'));
    await tester.pumpAndSettle();
    expect(find.text('70'), findsOneWidget);
    expect(find.text('Cycling / bike'), findsOneWidget);
  });

  testWidgets('a Done bar sits on top of the keyboard and closes it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(400, 800), viewInsets: EdgeInsets.only(bottom: 300)),
          child: const KeyboardDoneBar(force: true, child: Scaffold(body: TextField(autofocus: true))),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('keyboardDone')), findsOneWidget);
    await tester.tap(find.byKey(const Key('keyboardDone')));
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.context?.widget is EditableText, isFalse);
  });
}
