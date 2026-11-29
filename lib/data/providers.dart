import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/account.dart';
import '../models/food.dart';
import '../models/progress.dart';
import '../models/workout.dart';
import 'local_store.dart';
import 'seed_data.dart';

/// Overridden in main() with the real instance.
final localStoreProvider = Provider<LocalStore>((ref) => throw UnimplementedError());

final _rand = Random();
String newId(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_rand.nextInt(1 << 20)}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// A list persisted under one key.
abstract class PersistedList<T> extends Notifier<List<T>> {
  String get storageKey;
  T fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson(T item);
  String idOf(T item);

  List<T> get initial => const [];

  LocalStore get _store => ref.read(localStoreProvider);

  @override
  List<T> build() {
    final stored = _store.readList(storageKey);
    return stored.isEmpty ? [...initial] : stored.map(fromJson).toList();
  }

  void _save() => _store.writeList(storageKey, state.map(toJson).toList());

  void upsert(T item) {
    final i = state.indexWhere((e) => idOf(e) == idOf(item));
    state = i < 0 ? [...state, item] : ([...state]..[i] = item);
    _save();
  }

  void remove(String id) {
    state = state.where((e) => idOf(e) != id).toList();
    _save();
  }
}

// ---------------------------------------------------------------- account

class AccountNotifier extends Notifier<Account> {
  static const _key = 'account';

  @override
  Account build() {
    final j = ref.read(localStoreProvider).readObject(_key);
    return j == null ? Account.guest : Account.fromJson(j);
  }

  void _set(Account a) {
    state = a;
    ref.read(localStoreProvider).writeObject(_key, a.toJson());
  }

  /// PoC: local-only "registration". Production: Supabase Auth (email, Apple,
  /// Google), and the consent record is written to a `consents` table.
  void register({required String email, required String name, required ConsentRecord consent}) =>
      _set(Account(email: email, displayName: name, consent: consent, premium: state.premium));

  void updateConsent(ConsentRecord consent) => _set(
    Account(email: state.email, displayName: state.displayName, consent: consent, premium: state.premium),
  );

  /// PoC stand-in for RevenueCat purchase / restore.
  void setPremium(bool value) => _set(
    Account(email: state.email, displayName: state.displayName, consent: state.consent, premium: value),
  );

  /// GDPR erasure + Apple's in-app account deletion requirement.
  Future<void> deleteAccountAndData() async {
    await ref.read(localStoreProvider).clearAll();
    ref.invalidateSelf();
    ref.invalidate(foodLibraryProvider);
    ref.invalidate(mealSlotsProvider);
    ref.invalidate(diaryProvider);
    ref.invalidate(goalsProvider);
    ref.invalidate(routinesProvider);
    ref.invalidate(checkInsProvider);
    ref.invalidate(recipesProvider);
  }
}

final accountProvider = NotifierProvider<AccountNotifier, Account>(AccountNotifier.new);

// ---------------------------------------------------------------- food

class FoodLibraryNotifier extends PersistedList<FoodItem> {
  @override
  String get storageKey => 'foods_user';
  @override
  FoodItem fromJson(Map<String, dynamic> json) => FoodItem.fromJson(json);
  @override
  Map<String, dynamic> toJson(FoodItem item) => item.toJson();
  @override
  String idOf(FoodItem item) => item.id;

  /// Only user products are persisted; standard foods come from the seed table.
  @override
  List<FoodItem> build() => [...standardFoods, ...super.build()];

  @override
  void _save() =>
      _store.writeList(storageKey, state.where((f) => f.source != FoodSource.standard).map(toJson).toList());

  FoodItem? byBarcode(String code) {
    for (final f in state) {
      if (f.barcode == code) return f;
    }
    return null;
  }

  FoodItem? byId(String id) {
    for (final f in state) {
      if (f.id == id) return f;
    }
    return null;
  }
}

final foodLibraryProvider = NotifierProvider<FoodLibraryNotifier, List<FoodItem>>(FoodLibraryNotifier.new);

class MealSlotsNotifier extends PersistedList<MealSlot> {
  @override
  String get storageKey => 'meal_slots';
  @override
  List<MealSlot> get initial => MealSlot.defaults;
  @override
  MealSlot fromJson(Map<String, dynamic> json) => MealSlot.fromJson(json);
  @override
  Map<String, dynamic> toJson(MealSlot item) => item.toJson();
  @override
  String idOf(MealSlot item) => item.id;
}

final mealSlotsProvider = NotifierProvider<MealSlotsNotifier, List<MealSlot>>(MealSlotsNotifier.new);

class DiaryNotifier extends PersistedList<DiaryEntry> {
  @override
  String get storageKey => 'diary';
  @override
  DiaryEntry fromJson(Map<String, dynamic> json) => DiaryEntry.fromJson(json);
  @override
  Map<String, dynamic> toJson(DiaryEntry item) => item.toJson();
  @override
  String idOf(DiaryEntry item) => item.id;

  void log({required DateTime day, required String mealId, required FoodItem food, required double grams}) =>
      upsert(
        DiaryEntry(
          id: newId('entry'),
          date: dateOnly(day),
          mealId: mealId,
          foodId: food.id,
          foodName: food.displayName,
          grams: grams,
          macros: food.per100g.scale(grams / 100),
        ),
      );
}

final diaryProvider = NotifierProvider<DiaryNotifier, List<DiaryEntry>>(DiaryNotifier.new);

class SelectedDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => dateOnly(DateTime.now());
  void set(DateTime day) => state = dateOnly(day);
}

final selectedDayProvider = NotifierProvider<SelectedDayNotifier, DateTime>(SelectedDayNotifier.new);

class GoalsNotifier extends Notifier<MacroGoals> {
  static const _key = 'goals';
  @override
  MacroGoals build() {
    final j = ref.read(localStoreProvider).readObject(_key);
    return j == null ? const MacroGoals() : MacroGoals.fromJson(j);
  }

  void set(MacroGoals goals) {
    state = goals;
    ref.read(localStoreProvider).writeObject(_key, goals.toJson());
  }
}

final goalsProvider = NotifierProvider<GoalsNotifier, MacroGoals>(GoalsNotifier.new);

// ---------------------------------------------------------------- workouts

class RoutinesNotifier extends PersistedList<WorkoutRoutine> {
  @override
  String get storageKey => 'routines';
  @override
  WorkoutRoutine fromJson(Map<String, dynamic> json) => WorkoutRoutine.fromJson(json);
  @override
  Map<String, dynamic> toJson(WorkoutRoutine item) => item.toJson();
  @override
  String idOf(WorkoutRoutine item) => item.id;
}

final routinesProvider = NotifierProvider<RoutinesNotifier, List<WorkoutRoutine>>(RoutinesNotifier.new);

Exercise exerciseById(String id) => exerciseLibrary.firstWhere((e) => e.id == id);

// ---------------------------------------------------------------- progress

class CheckInsNotifier extends PersistedList<CheckIn> {
  @override
  String get storageKey => 'checkins';
  @override
  CheckIn fromJson(Map<String, dynamic> json) => CheckIn.fromJson(json);
  @override
  Map<String, dynamic> toJson(CheckIn item) => item.toJson();
  @override
  String idOf(CheckIn item) => item.id;

  @override
  void upsert(CheckIn item) {
    super.upsert(item);
    state = [...state]..sort((a, b) => a.date.compareTo(b.date));
  }
}

final checkInsProvider = NotifierProvider<CheckInsNotifier, List<CheckIn>>(CheckInsNotifier.new);

// ---------------------------------------------------------------- recipes

class RecipesNotifier extends PersistedList<Recipe> {
  @override
  String get storageKey => 'recipes_user';
  @override
  Recipe fromJson(Map<String, dynamic> json) => Recipe.fromJson(json);
  @override
  Map<String, dynamic> toJson(Recipe item) => item.toJson();
  @override
  String idOf(Recipe item) => item.id;

  @override
  List<Recipe> build() => [...officialRecipes, ...super.build()];

  @override
  void _save() => _store.writeList(storageKey, state.where((r) => !r.official).map(toJson).toList());
}

final recipesProvider = NotifierProvider<RecipesNotifier, List<Recipe>>(RecipesNotifier.new);
