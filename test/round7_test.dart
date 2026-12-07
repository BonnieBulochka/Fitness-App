import 'package:fitness_app/backend/sync_controller.dart';
import 'package:fitness_app/backend/sync_engine.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/models/food.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/screens/workouts/warm_up_screen.dart';
import 'package:fitness_app/screens/workouts/workout_session_screen.dart';
import 'package:fitness_app/services/label_parser.dart';
import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show FakeBackend;

Future<ProviderContainer> _container({List overrides = const []}) async {
  SharedPreferences.setMockInitialValues({});
  final p = await SharedPreferences.getInstance();
  return ProviderContainer(overrides: [localStoreProvider.overrideWithValue(LocalStore(p)), ...overrides.cast()]);
}

ConsentRecord _consent({bool health = true, bool photos = true}) => ConsentRecord(
  termsVersion: termsVersion,
  privacyVersion: privacyVersion,
  acceptedAt: DateTime.utc(2026, 12, 1),
  healthData: health,
  photos: photos,
);

void main() {
  group('label reading', () {
    test('the ingredient list does not fool the table', () {
      const text = '''
Ingredients: sugar, palm fat, whey protein 3%, cocoa butter 12%, emulsifier
Nutrition information per 100 g
Energy 2210 kJ / 529 kcal
Fat 31 g
of which saturates 18 g
Carbohydrate 55 g
of which sugars 50 g
Protein 6.4 g
Salt 0.2 g
''';
      final r = NutritionLabelParser.parse(text);
      expect([r.kcal, r.fat, r.carbs, r.sugar, r.protein], [529, 31, 55, 50, 6.4]);
    });

    test('Swiss three-language label with %RI columns', () {
      const text = '''
Nährwerte / Valeurs nutritives / Valori nutritivi pro 100 g
Energie / Énergie / Energia 1550 kJ / 370 kcal 19 %
Fett / Matières grasses / Grassi 12,5 g 18 %
davon gesättigte Fettsäuren / dont acides gras saturés 2,0 g 10 %
Kohlenhydrate / Glucides / Carboidrati 55,3 g 21 %
davon Zucker / dont sucres / di cui zuccheri 20,1 g 22 %
Eiweiss / Protéines / Proteine 9,2 g 18 %
Salz / Sel / Sale 0,3 g 5 %
''';
      final r = NutritionLabelParser.parse(text);
      expect([r.kcal, r.fat, r.carbs, r.sugar, r.protein], [370, 12.5, 55.3, 20.1, 9.2]);
    });

    test('OCR slips and a kJ/kcal pair are read', () {
      const text = '''
Energy kJ/kcal 1046/250
Fat 3,O g
Carbohydrate 4l g
Protein l2 g
''';
      final r = NutritionLabelParser.parse(text);
      expect([r.kcal, r.fat, r.carbs, r.protein], [250, 3.0, 41, 12]);
    });

    test('live scanning decides by vote, so one bad frame cannot stick', () {
      final v = LabelVotes()
        ..add(const ParsedLabel(kcal: 870, protein: 12, fat: 5.5, carbs: 65)) // misread
        ..add(const ParsedLabel(kcal: 370, protein: 12, fat: 5.5, carbs: 65))
        ..add(const ParsedLabel(kcal: 370, protein: 12, fat: 5.5, carbs: 65));
      expect(v.best.kcal, 370);
      expect(v.agreed(2), isTrue);
      expect(v.best.plausible, isTrue);
    });
  });

  group('diary', () {
    test('a meal can be added before an existing one and moved', () async {
      final c = await _container();
      final meals = c.read(mealSlotsProvider.notifier);
      meals.insertAt(0, const MealSlot(id: 'pre', name: 'Pre-workout snack'));
      meals.insertAt(2, const MealSlot(id: 'mid', name: 'Snack'));
      expect(c.read(mealSlotsProvider).map((m) => m.id), ['pre', 'breakfast', 'mid', 'lunch', 'dinner']);
      meals.move('dinner', -1);
      meals.move('pre', -1); // already first
      expect(c.read(mealSlotsProvider).map((m) => m.id), ['pre', 'breakfast', 'mid', 'dinner', 'lunch']);
    });
  });

  group('diary day', () {
    test('today moves on with the date; a day the user picked stays', () async {
      final c = await _container();
      var now = DateTime(2026, 12, 3, 23, 59);
      await withClock(Clock(() => now), () async {
        final day = c.read(selectedDayProvider.notifier);
        expect(c.read(selectedDayProvider), DateTime(2026, 12, 3));
        now = DateTime(2026, 12, 4, 7);
        day.catchUp();
        expect(c.read(selectedDayProvider), DateTime(2026, 12, 4));
        day.set(DateTime(2026, 12, 1));
        now = DateTime(2026, 12, 5, 7);
        day.catchUp();
        expect(c.read(selectedDayProvider), DateTime(2026, 12, 1));
        day.set(DateTime(2026, 12, 5));
        now = DateTime(2026, 12, 6, 0, 0, 2);
        day.catchUp();
        expect(c.read(selectedDayProvider), DateTime(2026, 12, 6));
      });
      c.dispose();
    });
  });

  group('accounts', () {
    test('guests log after the data consent; check-ins, reports and AI need an account', () {
      final guestTerms = Account(consent: _consent(health: false, photos: false));
      expect(guestTerms.hasTermsAccepted, isTrue);
      expect(guestTerms.hasDataConsent, isFalse);
      final guest = Account(consent: _consent(photos: false));
      expect(guest.hasDataConsent, isTrue);
      expect(guest.hasPhotoConsent, isFalse);
      expect(guest.canTrack, isFalse);
      expect(Account(email: 'a@b.co', consent: _consent(photos: false)).canTrack, isFalse);
      expect(Account(email: 'a@b.co', consent: _consent()).canTrack, isTrue);
    });

    test('first launch logs the two documents and the data consents, nothing optional', () async {
      final c = await _container();
      c.read(accountProvider.notifier).acceptTerms();
      expect(c.read(accountProvider).hasMandatoryConsents, isTrue);
      expect(c.read(accountProvider).consent!.aiProcessing, isFalse);
      final log = c.read(consentLogProvider);
      expect(log.map((e) => e.purpose), [
        ConsentPurpose.terms,
        ConsentPurpose.privacy,
        ConsentPurpose.healthData,
        ConsentPurpose.photos,
      ]);
      expect(log.every((e) => e.granted && e.source == 'first launch'), isTrue);
    });

    test('"Me" follows the email of the signed-in cloud account', () async {
      final b = FakeBackend();
      final c = await _container(overrides: [backendProvider.overrideWithValue(b)]);
      c
          .read(accountProvider.notifier)
          .register(email: 'xyz123@privaterelay.appleid.com', name: 'Kate', consent: _consent());
      c.read(syncProvider);
      for (var i = 0; i < 5 && c.read(syncProvider).lastSynced == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(c.read(accountProvider).email, 'kate@example.com');
      expect(c.read(accountProvider).displayName, 'Kate');
    });

    test('a first sync never blanks the cloud account with empty values from this phone', () {
      final merged = SyncEngine.mergeJson(
        '{"email":null,"displayName":null,"premium":false}',
        '{"email":"kate@example.com","displayName":"Kate","premium":false}',
        localIsNewer: true,
      );
      expect(merged, contains('"displayName":"Kate"'));
      expect(merged, contains('"email":"kate@example.com"'));
    });
  });

  group('workouts', () {
    test('the warm-up fits the routine and ramps up the first lift', () {
      const legs = WorkoutRoutine(
        id: 'l',
        name: 'Legs',
        exercises: [RoutineExercise(exerciseId: 'ex_squat', sets: 3, reps: 8, weightKg: 60)],
      );
      final plan = warmUpFor(legs);
      expect(plan.moves.map((m) => m.exerciseId), containsAll(['ex_jumping_jack', 'ex_glute_bridge']));
      expect(plan.moves.map((m) => m.exerciseId), isNot(contains('ex_band_pull_apart')));
      expect(plan.rampUp, contains('30 kg × 10'));
      expect(plan.rampUp, contains('45 kg × 5'));
      const push = WorkoutRoutine(
        id: 'p',
        name: 'Push',
        exercises: [RoutineExercise(exerciseId: 'ex_bench')],
      );
      expect(warmUpFor(push).moves.map((m) => m.exerciseId), contains('ex_band_pull_apart'));
    });

    test('the workout time is shown as h:mm:ss', () {
      expect(formatDuration(const Duration(minutes: 42, seconds: 7)), '42:07');
      expect(formatDuration(const Duration(hours: 1, minutes: 5, seconds: 9)), '1:05:09');
    });

    testWidgets('exercises can be added during a workout; 3-2-1 before the rest ends', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      const routine = WorkoutRoutine(
        id: 'r',
        name: 'Legs',
        exercises: [RoutineExercise(exerciseId: 'ex_squat', sets: 2, reps: 8, weightKg: 60, restSeconds: 5)],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [localStoreProvider.overrideWithValue(store)],
          child: const MaterialApp(home: WorkoutSessionScreen(routine: routine)),
        ),
      );
      await tester.tap(find.byKey(const Key('done_0_0')));
      await tester.pump();
      expect(find.byKey(const Key('restCountdownBig')), findsNothing);
      await tester.pump(const Duration(seconds: 2, milliseconds: 100));
      expect(find.byKey(const Key('restCountdownBig')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('restCountdownBig'))).data, '3');
      await tester.pump(const Duration(seconds: 3));
      expect(tester.widget<Text>(find.byKey(const Key('restCountdownBig'))).data, 'GO!');
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('restCountdownBig')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('addExerciseLive')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addExerciseLive')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('exerciseSearch')), 'hip thrust');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('hip thrust', findRichText: true).last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('done_1_0')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
