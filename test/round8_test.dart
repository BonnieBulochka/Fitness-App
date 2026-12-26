import 'package:fitness_app/backend/backend.dart';
import 'package:fitness_app/backend/sync_engine.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/account.dart';
import 'package:fitness_app/models/food.dart';
import 'package:fitness_app/models/profile.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/services/decimal_input.dart';
import 'package:fitness_app/services/health_sync.dart';
import 'package:fitness_app/services/nutrition_safety.dart';
import 'package:fitness_app/screens/onboarding/consent.dart';
import 'package:fitness_app/screens/onboarding/legal_texts.dart';
import 'package:fitness_app/services/plan_generator.dart';
import 'package:fitness_app/widgets/technique_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show FakeBackend;

UserProfile _p({
  Sex sex = Sex.female,
  int age = 30,
  double heightCm = 165,
  double weightKg = 62,
  Pregnancy pregnancy = Pregnancy.no,
  bool ed = false,
  List<Condition> conditions = const [],
}) => UserProfile(
  goal: FitnessGoal.loseFat,
  sex: sex,
  age: age,
  heightCm: heightCm,
  weightKg: weightKg,
  screened: true,
  pregnancy: pregnancy,
  eatingDisorderHistory: ed,
  conditions: conditions,
);

final _woman = _p();

const _starve = MacroGoals(kcal: 800, protein: 120, fat: 30, carbs: 40);

ConsentRecord _consent() => ConsentRecord(
  termsVersion: termsVersion,
  privacyVersion: privacyVersion,
  acceptedAt: DateTime.utc(2026, 12, 1),
  healthData: true,
  photos: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('nutrition safety', () {
    test('never below the minimum intake or faster than the weekly loss limit', () {
      final l = safetyLimitsFor(_woman);
      expect(l.minKcal, greaterThanOrEqualTo(minKcalFemale));
      expect(l.maxWeeklyLossKg, closeTo(0.62, 0.001));
      final g = applySafety(_starve, _woman);
      expect(g.kcal, greaterThanOrEqualTo(minKcalFemale));
      expect(g.kcal, greaterThanOrEqualTo(_woman.tdee - l.maxWeeklyLossKg * kcalPerKgFat / 7));
      expect(g.kcal, greaterThanOrEqualTo(_woman.tdee * (1 - maxDeficitShare) - 5)); // Terms 5.4
      final man = _p(sex: Sex.male, age: 40, heightCm: 180, weightKg: 130);
      expect(safetyLimitsFor(man).maxWeeklyLossKg, maxWeeklyLossCapKg);
      expect(applySafety(_starve, man).kcal, greaterThanOrEqualTo(minKcalMale));
      expect(applySafety(_starve, man).kcal, greaterThanOrEqualTo(man.tdee * 0.8 - 5));
    });

    test('pregnancy, breastfeeding, eating disorder history and under 18 get no deficit', () {
      for (final p in [
        _p(pregnancy: Pregnancy.pregnant),
        _p(pregnancy: Pregnancy.breastfeeding),
        _p(ed: true),
        _p(age: 16),
      ]) {
        final l = safetyLimitsFor(p);
        expect(l.noDeficit, isTrue);
        expect(l.maxWeeklyLossKg, 0);
        expect(applySafety(_starve, p).kcal, greaterThanOrEqualTo((p.tdee / 10).round() * 10.0));
      }
      expect(safetyLimitsFor(_p(ed: true)).seeProfessional, isTrue);
    });

    test('medical conditions: gentle deficit, a doctor first, protein capped for kidneys', () {
      final p = _p(conditions: [Condition.kidney]);
      final l = safetyLimitsFor(p);
      expect(l.seeProfessional, isTrue);
      expect(l.minKcal, greaterThanOrEqualTo((p.tdee * 0.9 / 10).round() * 10.0));
      expect(applySafety(_starve, p).protein, lessThanOrEqualTo(p.weightKg * 0.8 + 0.5));
    });

    test('the starting plan applies the floors and says why', () {
      final plan = generatePlan(_p(ed: true));
      expect(plan.goals.kcal, greaterThanOrEqualTo(safeMinimumKcal(_p(ed: true))));
      expect(plan.safety.noDeficit, isTrue);
    });
  });

  group('inputs', () {
    test('decimals with a point or a comma', () {
      expect(parseDecimal('62,5'), 62.5);
      expect(parseDecimal(' 7.25 '), 7.25);
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('abc'), isNull);
    });

    test('holds are timed; any exercise can switch to time and back', () {
      const copenhagen = RoutineExercise(exerciseId: 'ex_copenhagen', reps: null, durationSeconds: 20);
      expect(copenhagen.isTimed(exerciseById('ex_copenhagen')), isTrue);
      const bridge = RoutineExercise(exerciseId: 'ex_glute_bridge', weightKg: 20);
      final ex = exerciseById('ex_glute_bridge');
      expect(bridge.isTimed(ex), isFalse);
      final held = bridge.copyWith(durationSeconds: 30);
      expect(held.isTimed(ex), isTrue);
      expect(held.asReps().isTimed(ex), isFalse);
      expect(held.withWeight(22.5).weightKg, 22.5);
      expect(RoutineExercise.fromJson(held.toJson()).durationSeconds, 30);
    });
  });

  group('privacy', () {
    test('withdrawing the Apple Health consent disconnects and is logged', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      final c = ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]);
      addTearDown(c.dispose);
      c.read(accountProvider.notifier).register(email: 'a@b.co', name: 'A', consent: _consent());
      c.read(accountProvider.notifier).setHealthConnection(true, source: 'health connection');
      expect(c.read(accountProvider).consent!.healthConnection, isTrue);
      await c.read(healthSyncProvider.notifier).disconnect(withdraw: true);
      expect(c.read(healthSyncProvider).connected, isFalse);
      expect(c.read(accountProvider).consent!.healthConnection, isFalse);
      final health = c.read(consentLogProvider).where((e) => e.purpose == ConsentPurpose.healthConnection);
      expect(health.map((e) => e.granted), [false, true, false]); // refused at sign-up, given, withdrawn
      // The data consent itself can be withdrawn too.
      c.read(accountProvider.notifier).withdrawHealthData();
      expect(c.read(accountProvider).hasDataConsent, isFalse);
      expect(c.read(consentLogProvider).last.purpose, ConsentPurpose.healthData);
      expect(c.read(consentLogProvider).last.granted, isFalse);
    });
  });

  group('storage', () {
    test('without the subscription data stays on the phone; only consents are sent', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      final b = FakeBackend();
      final e = SyncEngine(store, b);
      await store.writeRaw('food_diary', '[{"id":"x"}]');
      await e.noteLocalWrite('food_diary');
      await store.writeRaw(
        'consent_log',
        '[{"id":"c1","at":"2026-12-01T00:00:00.000Z","purpose":"healthData","granted":true,'
            '"version":"1","source":"t"}]',
      );
      await e.sync(backup: false);
      expect(b.docs, isEmpty);
      expect(b.consent.keys, ['c1']);
      // With the subscription the backup starts.
      await e.sync();
      expect(b.docs.keys, contains('food_diary'));
    });

    test('a subscription bought on another phone turns the backup on here', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      final b = FakeBackend();
      b.docs['account'] = const RemoteDoc('account', '{"premium":true}', 5);
      final e = SyncEngine(store, b);
      await e.sync(backup: false);
      expect(store.readRaw('account'), '{"premium":true}');
    });
  });

  group('round 9', () {
    test('the biceps curl has its Bonnie clip, so the viewer shows only Bonnie', () async {
      expect(
        await bonnieTechniqueVideo(exerciseById('ex_barbell_curl')),
        'assets/technique/ex_barbell_curl_bonnie.mp4',
      );
      expect(await bonnieTechniqueVideo(exerciseById('ex_squat')), isNull);
    });

    test('the bench dip shows the Bonnie clip', () async {
      expect(await bonnieTechniqueVideo(exerciseById('ex_dips')), 'assets/technique/ex_dips_bonnie.mp4');
    });

    test('the overhead triceps extension shows the Bonnie clip', () async {
      expect(
        await bonnieTechniqueVideo(exerciseById('ex_overhead_triceps')),
        'assets/technique/ex_overhead_triceps_bonnie.mp4',
      );
    });

    test('the skull crusher shows the Bonnie clip', () async {
      expect(
        await bonnieTechniqueVideo(exerciseById('ex_skull_crusher')),
        'assets/technique/ex_skull_crusher_bonnie.mp4',
      );
    });

    test('the high row machine shows the Bonnie clip', () async {
      expect(await bonnieTechniqueVideo(exerciseById('ex_high_row')), 'assets/technique/ex_high_row_bonnie.mp4');
    });

    test('the lat pulldown and its variants show the Bonnie clip', () async {
      for (final id in ['ex_lat_pulldown', 'ex_close_pulldown', 'ex_single_arm_pulldown']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/ex_lat_pulldown_bonnie.mp4');
      }
    });

    test('the pull-ups and the seated cable row show their Bonnie clips', () async {
      for (final id in ['ex_pullup', 'ex_assisted_pullup']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/ex_pullup_bonnie.mp4');
      }
      expect(await bonnieTechniqueVideo(exerciseById('ex_cable_row')), 'assets/technique/ex_cable_row_bonnie.mp4');
    });

    test('the row machine, straight-arm pulldown, burpee and bench press show their Bonnie clips', () async {
      for (final id in ['ex_seated_row_machine', 'ex_chest_supported_row']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/ex_seated_row_machine_bonnie.mp4');
      }
      for (final id in ['ex_straight_arm', 'ex_burpee', 'ex_bench']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/${id}_bonnie.mp4');
      }
    });

    test('the cable fly, banded walk and Bulgarian split squat show their Bonnie clips', () async {
      for (final id in ['ex_cable_fly', 'ex_banded_walk', 'ex_bulgarian']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/${id}_bonnie.mp4');
      }
    });

    test('the glute kickbacks, cable pull-through and donkey kick show their Bonnie clips', () async {
      for (final id in ['ex_cable_kickback', 'ex_glute_kickback_machine']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/ex_cable_kickback_bonnie.mp4');
      }
      for (final id in ['ex_cable_pull_through', 'ex_donkey_kick']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/${id}_bonnie.mp4');
      }
    });

    test('the step-up, fire hydrant, frog pump, glute bridge and hip abduction show their Bonnie clips', () async {
      for (final id in ['ex_step_up', 'ex_fire_hydrant', 'ex_frog_pump', 'ex_glute_bridge', 'ex_abduction']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/${id}_bonnie.mp4');
      }
    });

    test('the hip thrust and its variants show the Bonnie clip', () async {
      for (final id in ['ex_hip_thrust', 'ex_hip_thrust_machine', 'ex_hip_thrust_smith']) {
        expect(await bonnieTechniqueVideo(exerciseById(id)), 'assets/technique/ex_hip_thrust_bonnie.mp4');
      }
    });

    testWidgets('a tall technique sheet stays below the camera and closes by button or by dragging the title', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 62, bottom: 34)
        ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
      addTearDown(tester.view.reset);
      final e = Exercise(
        id: 'test_tall',
        name: 'Tall exercise',
        muscleGroup: 'Back',
        equipment: 'Cable',
        instructions: 'Pull the bar to the upper chest. ' * 12,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TechniqueButton(exercise: e, compact: true)),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> open() async {
        await tester.tap(find.byTooltip('Watch technique'));
        await settle();
        expect(find.text('Tall exercise'), findsOneWidget);
      }

      await open();
      expect(tester.getTopLeft(find.byType(BottomSheet)).dy, greaterThanOrEqualTo(62));
      await tester.tap(find.byTooltip('Close'));
      await settle();
      expect(find.text('Tall exercise'), findsNothing);

      await open();
      await tester.fling(find.text('Tall exercise'), const Offset(0, 500), 1500);
      await settle();
      expect(find.text('Tall exercise'), findsNothing);
    });

    testWidgets('the Terms and the Privacy Policy are the v1 documents, drawn with headings', (tester) async {
      expect(termsText, contains('BonniFit'));
      expect(termsText, contains('20% of your estimated total daily energy expenditure'));
      expect(privacyText, contains('## 8. Who we share data with'));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: LegalText(termsText))),
        ),
      );
      expect(find.text('1. About these Terms'), findsOneWidget);
      expect(find.textContaining('**'), findsNothing);
    });
  });
}
