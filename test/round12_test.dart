import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  CardioSession watch({double kcal = 0, int minutes = 30, String notes = 'Imported from Pixel Watch'}) => CardioSession(
    id: 'watch_1',
    date: DateTime(2026, 12, 6),
    type: CardioType.running,
    minutes: minutes,
    kcal: kcal,
    distanceKm: 5,
    notes: notes,
  );

  test('a watch workout without calories gets an estimate, and says so', () {
    final c = watch().withKcalEstimate(60);
    // running MET 9.8 × 60 kg × 0.5 h
    expect(c.kcal, 294);
    expect(c.distanceKm, 5);
    expect(c.notes, 'Imported from Pixel Watch · calories estimated');
  });

  test('calories from the watch are kept as they are', () {
    final c = watch(kcal: 312).withKcalEstimate(60);
    expect(c.kcal, 312);
    expect(c.notes, 'Imported from Pixel Watch');
  });

  test('a workout with no duration is not estimated', () {
    expect(watch(minutes: 0).withKcalEstimate(60).kcal, 0);
  });

  test('body weight: latest check-in, else questionnaire, else 70 kg', () async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    final c = ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]);
    addTearDown(c.dispose);
    expect(c.read(bodyWeightProvider), 70);
    c.read(checkInsProvider.notifier).upsert(CheckIn(id: 'a', date: DateTime(2026, 11, 1), weightKg: 64));
    c.read(checkInsProvider.notifier).upsert(CheckIn(id: 'b', date: DateTime(2026, 12, 1), weightKg: 62.5));
    expect(c.read(bodyWeightProvider), 62.5);
  });
}
