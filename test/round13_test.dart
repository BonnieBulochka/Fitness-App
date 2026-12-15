import 'dart:io';

import 'package:clock/clock.dart';
import 'package:fitness_app/backend/backend.dart';
import 'package:fitness_app/backend/sync_controller.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/data/strength_split.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/screens/coach/coach_screen.dart';
import 'package:fitness_app/screens/workouts/hold_timer.dart';
import 'package:fitness_app/screens/workouts/workout_session_screen.dart';
import 'package:fitness_app/services/ai_photo.dart';
import 'package:fitness_app/services/app_files.dart';
import 'package:fitness_app/services/barcodes.dart';
import 'package:fitness_app/services/coach_controller.dart';
import 'package:fitness_app/services/health_sync.dart';
import 'package:fitness_app/services/label_parser.dart';
import 'package:fitness_app/services/meal_recognition.dart';
import 'package:fitness_app/services/open_food_facts.dart';
import 'package:fitness_app/services/records.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show FakeBackend;

WorkoutLog _log(String id, String routine, int day, List<SetLog> sets, {String gym = 'main', String? gymName}) =>
    WorkoutLog(
      id: id,
      routineId: routine,
      routineName: routine,
      date: DateTime(2026, 12, day),
      sets: sets,
      gymId: gym,
      gymName: gymName,
    );

Future<ProviderContainer> _container({Backend? backend, Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = LocalStore(await SharedPreferences.getInstance());
  final c = ProviderContainer(
    overrides: [
      localStoreProvider.overrideWithValue(store),
      if (backend != null) backendProvider.overrideWithValue(backend),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('barcodes', () {
    test('ordinary barcodes, UPC and Честный знак codes give the same product number', () {
      expect(productNumber('4810268046100'), '4810268046100');
      expect(productNumber('036000291452'), '0036000291452');
      expect(productNumber('04252614'), '0042100005264'); // UPC-E
      expect(productNumber('0104810268046100215abc!DEF\u001d93xyz'), '4810268046100');
      expect(productNumber('\u001d010481026804610021serial'), '4810268046100');
      expect(productNumber('04810268046100a<serial'), '4810268046100');
      expect(productNumber('https://id.gs1.org/01/04810268046100/21/5'), '4810268046100');
    });

    test('other codes are not products', () {
      expect(productNumber('https://vk.com/promo'), isNull);
      expect(productNumber('4810268046101'), isNull); // wrong check digit
      expect(productNumber('12345'), isNull);
    });

    test('a product with only a Russian name is found; a bare barcode is no name', () {
      final f = OpenFoodFactsClient.parseProduct('4605246006296', {
        'lang': 'ru',
        'product_name': '4605246006296',
        'product_name_ru': 'Гречневая крупа',
        'nutriments': {'energy-kj_100g': 1290, 'proteins_100g': 12.6},
      })!;
      expect(f.name, 'Гречневая крупа');
      expect(f.per100g.kcal, 308);
      expect(OpenFoodFactsClient.parseProduct('4605246006296', {'product_name': '4605246006296'}), isNull);
    });
  });

  group('AI photos', () {
    test('meal answer: library foods by name, others with the AI estimate, junk dropped', () async {
      final c = await _container();
      final library = c.read(foodLibraryProvider);
      final known = library.firstWhere((f) => f.id == 'std_broccoli');
      final found = RemoteMealRecognizer.parse({
        'items': [
          {'name': known.name, 'grams': 90, 'confidence': 0.9},
          {
            'name': 'Borscht with sour cream',
            'grams': 300,
            'confidence': 0.7,
            'per100g': {'kcal': 55, 'protein': 2, 'carbs': 6, 'fat': 2.5},
          },
          {'name': 'Ghost', 'grams': 0},
          {'name': 'No nutrition', 'grams': 50},
        ],
      }, library);
      expect(found.map((d) => d.food.name), [known.name, 'Borscht with sour cream']);
      expect(found.first.food.id, 'std_broccoli');
      expect(found.last.food.macrosFor(300, found.last.food.basisUnit)!.kcal, closeTo(165, 0.1));
    });

    test('with a server the photo is really sent', () async {
      final backend = FakeBackend()..functions['coach'] = (_) => {'items': []};
      final c = await _container(backend: backend);
      final file = File('${Directory.systemTemp.createTempSync().path}/m.jpg')
        ..writeAsBytesSync(img.encodeJpg(img.Image(width: 2000, height: 1000)));
      expect(c.read(mealRecognizerProvider), isA<RemoteMealRecognizer>());
      expect(await c.read(mealRecognizerProvider).recognise(file.path, const []), isEmpty);
      final (name, body) = backend.calls.single;
      expect((name, body['mode']), ('coach', 'meal'));
      expect(body['image'], startsWith('data:image/jpeg;base64,'));
      // Only for subscribers who agreed to it.
      expect(c.read(aiLabelReaderProvider), isNull);
    });

    test('label answer: name and values, out-of-range dropped', () {
      final p = ParsedLabel.fromAi({
        'name': 'Творог',
        'kcal': 169,
        'protein': 18,
        'fat': 9,
        'carbs': 333,
        'sugar': null,
      });
      expect((p.name, p.kcal, p.protein, p.fat, p.carbs), ('Творог', 169, 18, 9, null));
    });
  });

  test('Apple Health is asked for once: connecting again asks and logs nothing', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final c = await _container(prefs: {'health_link': '{"connected": true, "seen": []}'});
    expect(await c.read(healthSyncProvider.notifier).connect(source: 'check-in'), isTrue);
    expect(c.read(consentLogProvider), isEmpty);
  });

  test('progress photos are found again after iOS moved the app folder', () {
    final dir = Directory.systemTemp.createTempSync();
    File('${dir.path}/progress_front_1.jpg').writeAsStringSync('x');
    documentsPath = dir.path;
    addTearDown(() => documentsPath = null);
    final c = CheckIn.fromJson({
      'id': 'c',
      'date': '2026-12-01',
      'photos': {'front': '/old/container/Documents/progress_front_1.jpg', 'side': '/old/gone.jpg'},
    });
    expect(c.photos[PhotoPose.front], '${dir.path}/progress_front_1.jpg');
    expect(c.photos[PhotoPose.side], '/old/gone.jpg');
  });

  testWidgets('a failed coach review says why and can be tried again', (tester) async {
    final backend = FakeBackend();
    var fail = true;
    backend.functions['coach'] = (_) =>
        fail ? throw const BackendException('The AI provider account has no credit left.') : {'text': 'Well done!'};
    final c = await _container(backend: backend);
    c
        .read(accountProvider.notifier)
        .register(
          email: 'a@b.c',
          name: 'A',
          consent: ConsentRecord(
            termsVersion: termsVersion,
            privacyVersion: privacyVersion,
            acceptedAt: DateTime.utc(2026, 11, 1),
            healthData: true,
            photos: true,
            aiProcessing: true,
          ),
        );
    c.read(accountProvider.notifier).setPremium(true);
    c.read(checkInsProvider.notifier).upsert(CheckIn(id: 'c1', date: DateTime(2026, 12, 14), weightKg: 60));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: CoachScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('The AI provider account has no credit left.'), findsOneWidget);
    fail = false;
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('reviewFailed')), findsNothing);
    expect(c.read(coachMessagesProvider).single.text, 'Well done!');
    expect(c.read(coachControllerProvider).hasReviewFor('c1'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('AI consent without a log line is asked again, then the waiting review runs', (tester) async {
    final backend = FakeBackend()..functions['coach'] = (_) => {'text': 'Well done!'};
    final c = await _container(backend: backend);
    final account = c.read(accountProvider.notifier);
    ConsentRecord consent(bool ai) => ConsentRecord(
      termsVersion: termsVersion,
      privacyVersion: privacyVersion,
      acceptedAt: DateTime.utc(2026, 11, 1),
      healthData: true,
      photos: true,
      aiProcessing: ai,
    );
    account.register(email: 'a@b.c', name: 'A', consent: consent(false));
    account.setPremium(true);
    final photo = '${Directory.systemTemp.createTempSync().path}/p.jpg';
    File(photo).writeAsBytesSync(img.encodeJpg(img.Image(width: 40, height: 60)));
    c
        .read(checkInsProvider.notifier)
        .upsert(
          CheckIn(
            id: 'waiting',
            date: DateTime(2026, 12, 14),
            weightKg: 52,
            waistCm: 62,
            photos: {for (final p in PhotoPose.values) p: photo},
          ),
        );
    // As on the affected accounts: the account says yes, the log has nothing.
    final store = c.read(localStoreProvider);
    await store.writeObject('account', {...c.read(accountProvider).toJson(), 'consent': consent(true).toJson()});
    c.invalidate(accountProvider);
    expect(c.read(accountProvider).consent!.aiProcessing, isTrue);
    expect(c.read(aiConsentProvider), isFalse);
    expect(c.read(aiPhotosAvailableProvider), isFalse);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: CoachScreen()),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('giveAiConsent')));
    await tester.pumpAndSettle();
    expect(backend.calls, isEmpty);
    await tester.ensureVisible(find.byKey(const Key('acceptAiProcessing')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.byKey(const Key('aiCoachIntroOk')));
    for (var i = 0; i < 40 && c.read(coachMessagesProvider).isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(c.read(aiConsentProvider), isTrue);
    final last = c.read(consentLogProvider).last;
    expect((last.purpose, last.granted), (ConsentPurpose.aiProcessing, true));
    expect(backend.consent[last.id]?.granted, isTrue, reason: 'the server has it too');
    expect(c.read(coachControllerProvider).hasReviewFor('waiting'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  group('history', () {
    test('each workout is compared only with itself', () {
      const raise = 'ex_lateral_raise';
      final logs = [
        _log('1', 'upper1', 1, const [SetLog(exerciseId: raise, reps: 15, weightKg: 12)]),
        _log('2', 'upper2', 3, const [SetLog(exerciseId: raise, reps: 12, weightKg: 6)]),
        _log('3', 'upper2', 10, const [SetLog(exerciseId: raise, reps: 12, weightKg: 7)]),
      ];
      final two = comparableLogs(raise, logs, routineId: 'upper2', gymId: 'main');
      expect(lastPerformance(raise, two).single.weightKg, 7);
      expect(recordsIn(logs).map((r) => (r.$1.id, r.$2.message)), [('3', 'Heaviest yet: 7 kg × 12 (was 6 kg)')]);
    });

    test('machines and cables are kept per gym, dumbbells are not', () {
      final logs = [
        _log('1', 'r', 1, const [
          SetLog(exerciseId: 'ex_cable_lateral', reps: 12, weightKg: 10),
          SetLog(exerciseId: 'ex_lateral_raise', reps: 12, weightKg: 6),
        ]),
      ];
      expect(comparableLogs('ex_cable_lateral', logs, routineId: 'r', gymId: 'hotel'), isEmpty);
      expect(comparableLogs('ex_lateral_raise', logs, routineId: 'r', gymId: 'hotel'), hasLength(1));
    });

    test('Upper Day 1: saved copies get the cable raise and lose the vacuum, once', () {
      Map<String, dynamic> saved(String id) => {
        'id': id,
        'name': 'Upper',
        'exercises': [
          {'exerciseId': 'ex_lateral_raise', 'sets': 4, 'reps': 15, 'weightKg': 5},
          {'exerciseId': 'ex_vacuum', 'sets': 3, 'durationSeconds': 20},
        ],
      };
      final one = WorkoutRoutine.fromJson(saved('split_upper_1'));
      expect(one.exercises.map((e) => (e.exerciseId, e.weightKg)), [('ex_cable_lateral', 5)]);
      expect(WorkoutRoutine.fromJson(saved('split_upper_2')).exercises, hasLength(2));
      // Added back by the user later: stays.
      expect(WorkoutRoutine.fromJson({...saved('split_upper_1'), 'rev': 2}).exercises, hasLength(2));
      expect(strengthSplit.first.exercises.any((e) => e.exerciseId == 'ex_vacuum'), isFalse);

      final log = WorkoutLog.fromJson({
        'id': 'l',
        'routineId': 'split_upper_1',
        'date': '2026-12-01',
        'sets': [
          {'exerciseId': 'ex_lateral_raise', 'reps': 15, 'weightKg': 5},
        ],
      });
      expect(log.sets.single.exerciseId, 'ex_cable_lateral');
      expect(WorkoutLog.fromJson(log.toJson()).sets.single.weightKg, 5);
    });
  });

  group('live workout', () {
    const routine = WorkoutRoutine(
      id: 'r',
      name: 'Upper',
      exercises: [
        RoutineExercise(exerciseId: 'ex_cable_row', sets: 3, reps: 10, restSeconds: 0),
        RoutineExercise(exerciseId: 'ex_copenhagen', sets: 1, reps: null, durationSeconds: 20, restSeconds: 0),
      ],
    );

    Future<ProviderContainer> start(WidgetTester tester, {Gym? extraGym}) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await _container();
      c.read(routinesProvider.notifier).upsert(routine);
      if (extraGym != null) c.read(gymsProvider.notifier).upsert(extraGym);
      c
          .read(workoutLogsProvider.notifier)
          .upsert(
            _log('1', 'r', 1, const [
              SetLog(exerciseId: 'ex_cable_row', reps: 11, weightKg: 35),
              SetLog(exerciseId: 'ex_cable_row', reps: 9, weightKg: 37.5),
              SetLog(exerciseId: 'ex_copenhagen', reps: 1, durationSeconds: 25),
            ]),
          );
      // The same exercise on another day must not show up here.
      c
          .read(workoutLogsProvider.notifier)
          .upsert(_log('2', 'other', 5, const [SetLog(exerciseId: 'ex_cable_row', reps: 5, weightKg: 60)]));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(home: WorkoutSessionScreen(routine: routine)),
        ),
      );
      return c;
    }

    String hint(WidgetTester tester, String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).decoration!.hintText!;

    testWidgets('suggests last time\'s weight and reps of this workout, set by set', (tester) async {
      final c = await start(tester);
      expect((hint(tester, 'kg_0_0'), hint(tester, 'reps_0_0')), ('35', '11'));
      expect((hint(tester, 'kg_0_1'), hint(tester, 'reps_0_1')), ('37.5', '9'));
      expect((hint(tester, 'kg_0_2'), hint(tester, 'reps_0_2')), ('37.5', '9'));
      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('finishWorkout')));
      await tester.pumpAndSettle();
      final s = c.read(workoutLogsProvider).last.sets.single;
      expect((s.weightKg, s.reps), (35, 11));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('remove permanently: out of the saved routine', (tester) async {
      final c = await start(tester);
      await tester.tap(find.byKey(const Key('removeExercise_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('removeForGood')));
      await tester.pumpAndSettle();
      expect(c.read(routinesProvider).single.exercises.map((e) => e.exerciseId), ['ex_cable_row']);
      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('finishWorkout')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(c.read(routinesProvider).single.exercises.map((e) => e.exerciseId), ['ex_cable_row']);
    });

    testWidgets('another gym: cable weights start fresh, with the old ones as a guide', (tester) async {
      final c = await start(
        tester,
        extraGym: const Gym(id: 'hotel', name: 'Hotel gym'),
      );
      await tester.tap(find.byKey(const Key('gymChip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('gym_hotel')));
      await tester.pumpAndSettle();
      expect(hint(tester, 'kg_0_0'), 'kg');
      expect(find.textContaining('First time at Hotel gym'), findsOneWidget);
      expect(find.textContaining('35 kg × 11'), findsOneWidget);
      expect(hint(tester, 'reps_1_0'), '25'); // bodyweight hold: same everywhere

      await tester.enterText(find.byKey(const Key('kg_0_0')), '50');
      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pumpAndSettle();
      expect(find.textContaining('New personal record'), findsNothing);
      await tester.tap(find.byKey(const Key('finishWorkout')));
      await tester.pumpAndSettle();
      final l = c.read(workoutLogsProvider).last;
      expect((l.gymId, l.gymName), ('hotel', 'Hotel gym'));
      expect(c.read(currentGymProvider).id, 'hotel');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('swap for another exercise today; the routine keeps its own', (tester) async {
      final c = await start(tester);
      await tester.tap(find.byKey(const Key('swapExercise_0')));
      await tester.pumpAndSettle();
      final alternative = find.byWidgetPredicate((w) => w.key is ValueKey && '${w.key}'.contains('alt_')).first;
      await tester.tap(alternative);
      await tester.pumpAndSettle();
      expect(find.textContaining('Instead of'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('kg_1_0')), '20');
      await tester.tap(find.byKey(const Key('done_1_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('finishWorkout')));
      await tester.pumpAndSettle();
      final l = c.read(workoutLogsProvider).last;
      expect(l.swaps, {l.sets.single.exerciseId: 'ex_cable_row'});
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(c.read(routinesProvider).single.exercises.map((e) => e.exerciseId), ['ex_cable_row', 'ex_copenhagen']);
    });

    testWidgets('swap for good replaces it in the routine', (tester) async {
      final c = await start(tester);
      await tester.tap(find.byKey(const Key('swapExercise_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byWidgetPredicate((w) => w.key is ValueKey && '${w.key}'.contains('alt_')).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Always'));
      await tester.pumpAndSettle();
      final ids = c.read(routinesProvider).single.exercises.map((e) => e.exerciseId).toList();
      expect(ids, hasLength(2));
      expect(ids.first, isNot('ex_cable_row'));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('hold timer: both sides, the shorter one is saved as the set', (tester) async {
      var now = DateTime(2026, 12, 15, 10);
      Future<void> pass(int seconds) async {
        now = now.add(Duration(seconds: seconds));
        await tester.pump(const Duration(milliseconds: 250));
      }

      await withClock(Clock(() => now), () async {
        final c = await start(tester);
        await tester.ensureVisible(find.byKey(const Key('holdTimer_1')));
        await tester.tap(find.byKey(const Key('holdTimer_1')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Side 1 of 2'), findsOneWidget);
        await pass(HoldTimerScreen.getReady);
        await pass(31);
        expect(find.textContaining('Target reached'), findsOneWidget);
        await tester.tap(find.byKey(const Key('holdMain')));
        await tester.pump();
        expect(find.textContaining('First side: 31 s'), findsOneWidget);
        await tester.tap(find.byKey(const Key('holdMain')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('holdMain'))); // start now
        await tester.pump();
        await pass(28);
        await tester.tap(find.byKey(const Key('holdMain')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.textContaining('Longest hold: 28s (was 25s)'), findsOneWidget);
        await tester.tap(find.text('Keep going 💪'));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.byKey(const Key('finishWorkout')));
        await tester.pump(const Duration(milliseconds: 500));
        expect(c.read(workoutLogsProvider).last.sets.single.durationSeconds, 28);
        await tester.pumpWidget(const SizedBox());
      });
    });
  });
}
