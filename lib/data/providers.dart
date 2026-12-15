import 'dart:async';

import 'package:clock/clock.dart';

import 'dart:math';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/account.dart';
import '../models/coach.dart';
import '../models/food.dart';
import '../models/profile.dart';
import '../models/progress.dart';
import '../models/trainer.dart';
import '../models/workout.dart';
import '../services/barcodes.dart';
import 'local_store.dart';
import 'seed_data.dart';
import 'trainer_seed.dart';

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
    // Defaults only on first run, so a user can remove every default item.
    if (!_store.has(storageKey)) return [...initial];
    return _store.readList(storageKey).map(fromJson).toList();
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

  /// Puts a new item at [index] (clamped).
  void insertAt(int index, T item) {
    state = [...state]..insert(index.clamp(0, state.length), item);
    _save();
  }

  /// Moves the item with [id] by [delta] places.
  void move(String id, int delta) {
    final i = state.indexWhere((e) => idOf(e) == id);
    final j = i + delta;
    if (i < 0 || j < 0 || j >= state.length) return;
    final list = [...state];
    list.insert(j, list.removeAt(i));
    state = list;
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

  /// Makes this phone's account a registered one and logs the consents given.
  /// With the cloud on, sign-up goes through Supabase Auth first (email code)
  /// and the consent log is sent to the `consent_events` table by the sync.
  void register({
    required String email,
    required String name,
    required ConsentRecord consent,
    String source = 'registration',
  }) {
    _logConsent(state.consent, consent, source, email);
    _set(Account(email: email, displayName: name, consent: consent, premium: state.premium));
  }

  /// Signed in to a cloud account that has no data yet: this phone's
  /// account becomes it. Consent already given here is kept; otherwise it is
  /// asked the first time personal data is entered.
  void adoptSignedIn({required String email, String? name}) => _set(
    Account(email: email, displayName: name ?? state.displayName, consent: state.consent, premium: state.premium),
  );

  /// Signed out without the subscription: this phone's data stays here, as
  /// a guest's (the consents given on this phone stay too).
  void signedOutKeepingData() => _set(Account(consent: state.consent));

  void updateConsent(ConsentRecord consent, {String source = 'settings'}) {
    _logConsent(state.consent, consent, source, state.email);
    _set(Account(email: state.email, displayName: state.displayName, consent: consent, premium: state.premium));
  }

  /// First launch: the Terms and the Privacy Policy are accepted and the
  /// processing of personal and health data (photos included) is agreed to,
  /// guests too. Optional consents keep their answers.
  void acceptTerms({String source = 'first launch'}) {
    final before = state.consent;
    final after = ConsentRecord(
      termsVersion: termsVersion,
      privacyVersion: privacyVersion,
      acceptedAt: DateTime.now().toUtc(),
      healthData: true,
      photos: true,
      healthConnection: before?.healthConnection ?? false,
      aiProcessing: before?.aiProcessing ?? false,
      marketing: before?.marketing ?? false,
    );
    _logConsent(before, after, source, state.email, only: _askedAtLaunch);
    _set(Account(email: state.email, displayName: state.displayName, consent: after, premium: state.premium));
  }

  static const _askedAtLaunch = {
    ConsentPurpose.terms,
    ConsentPurpose.privacy,
    ConsentPurpose.healthData,
    ConsentPurpose.photos,
  };

  /// Appends one log line per purpose whose answer (or document version)
  /// changed. Terms and privacy are logged on every (re)acceptance.
  void _logConsent(
    ConsentRecord? before,
    ConsentRecord after,
    String source,
    String? subject, {
    Set<ConsentPurpose>? only,
  }) {
    final log = ref.read(consentLogProvider.notifier);
    final at = DateTime.now().toUtc();
    for (final p in ConsentPurpose.values) {
      if (only != null && !only.contains(p)) continue;
      final version = p == ConsentPurpose.terms ? after.termsVersion : after.privacyVersion;
      final docChanged =
          before == null || before.termsVersion != after.termsVersion || before.privacyVersion != after.privacyVersion;
      final changed = before == null || before.granted(p) != after.granted(p);
      final isDoc = p == ConsentPurpose.terms || p == ConsentPurpose.privacy;
      if (isDoc ? !(docChanged || only != null) : !(changed || docChanged)) continue;
      log.append(
        ConsentLogEntry(
          id: newId('consent'),
          at: at,
          purpose: p,
          granted: after.granted(p),
          version: version,
          source: source,
          subject: subject,
        ),
      );
    }
  }

  /// The user agreed to the AI processing. Always logged, also when the
  /// account already says so: the server only goes by the log.
  void grantAiProcessing({required String source}) {
    final c = state.consent;
    if (c == null) return;
    final after = c.copyWith(aiProcessing: true);
    _logConsent(c.copyWith(aiProcessing: false), after, source, state.email);
    _set(Account(email: state.email, displayName: state.displayName, consent: after, premium: state.premium));
  }

  /// Records the Apple Health / Health Connect permission in the consent
  /// log ([granted] when connecting, false when the user withdraws it).
  /// A withdrawal is always logged, even for a link made before this
  /// consent was recorded.
  void setHealthConnection(bool granted, {required String source}) {
    final c = state.consent;
    if (c == null) return;
    if (!granted && !c.healthConnection) {
      ref
          .read(consentLogProvider.notifier)
          .append(
            ConsentLogEntry(
              id: newId('consent'),
              at: DateTime.now().toUtc(),
              purpose: ConsentPurpose.healthConnection,
              granted: false,
              version: c.privacyVersion,
              source: source,
              subject: state.email,
            ),
          );
      return;
    }
    updateConsent(c.copyWith(healthConnection: granted), source: source);
  }

  /// Withdraws the consent to process health data: tracking stops until it
  /// is given again. The Health connection goes with it.
  void withdrawHealthData({String source = 'settings – privacy'}) {
    final c = state.consent;
    if (c == null || !c.healthData) return;
    updateConsent(c.copyWith(healthData: false, healthConnection: false), source: source);
  }

  /// Set from the `verify-purchase` server answer (see services/subscription.dart),
  /// and by the debug-only unlock button.
  void setPremium(bool value) =>
      _set(Account(email: state.email, displayName: state.displayName, consent: state.consent, premium: value));

  /// GDPR erasure + Apple's in-app account deletion requirement.
  ///
  /// [beforeWipe] runs after the withdrawals are logged and before local
  /// data is cleared: the cloud uses it to send them and delete the account
  /// on the server. If it throws, nothing local is deleted.
  Future<void> deleteAccountAndData({Future<void> Function()? beforeWipe}) async {
    // The consent log is kept as proof of what was agreed (GDPR Art. 7(1),
    // 17(3)(e)), ending with the withdrawal of every consent.
    final c = state.consent;
    if (c != null) {
      final at = DateTime.now().toUtc();
      for (final p in ConsentPurpose.values) {
        if (!c.granted(p)) continue;
        ref
            .read(consentLogProvider.notifier)
            .append(
              ConsentLogEntry(
                id: newId('consent'),
                at: at,
                purpose: p,
                granted: false,
                version: p == ConsentPurpose.terms ? c.termsVersion : c.privacyVersion,
                source: 'account deletion',
                subject: state.email,
              ),
            );
      }
    }
    await beforeWipe?.call();
    final log = ref.read(consentLogProvider).map((e) => e.toJson()).toList();
    await ref.read(localStoreProvider).clearAll();
    await ref.read(localStoreProvider).writeList(ConsentLogNotifier.key, log);
    reloadAll();
  }

  /// Re-reads every piece of user data from the local store (after sync
  /// brought new copies, or after signing out).
  void reloadAll() {
    ref.invalidateSelf();
    ref.invalidate(consentLogProvider);
    ref.invalidate(foodLibraryProvider);
    ref.invalidate(mealSlotsProvider);
    ref.invalidate(diaryProvider);
    ref.invalidate(goalsProvider);
    ref.invalidate(routinesProvider);
    ref.invalidate(checkInsProvider);
    ref.invalidate(recipesProvider);
    ref.invalidate(workoutLogsProvider);
    ref.invalidate(gymsProvider);
    ref.invalidate(currentGymProvider);
    ref.invalidate(exerciseNotesProvider);
    ref.invalidate(cardioProvider);
    ref.invalidate(completedMealsProvider);
    ref.invalidate(profileProvider);
    ref.invalidate(coachMessagesProvider);
    ref.invalidate(checkInReminderProvider);
    ref.invalidate(waterProvider);
    ref.invalidate(stepsProvider);
    ref.invalidate(activityGoalsProvider);
    ref.invalidate(celebratedProvider);
    ref.invalidate(supportMessagesProvider);
  }
}

final accountProvider = NotifierProvider<AccountNotifier, Account>(AccountNotifier.new);

/// The AI processing was agreed to AND that answer is in the consent log.
/// Without the log line (accounts from before it was kept) the server refuses
/// every AI request, so the user has to be asked again.
final aiConsentProvider = Provider<bool>((ref) {
  if (!(ref.watch(accountProvider).consent?.aiProcessing ?? false)) return false;
  ConsentLogEntry? latest;
  for (final e in ref.watch(consentLogProvider)) {
    if (e.purpose == ConsentPurpose.aiProcessing && (latest == null || !e.at.isBefore(latest.at))) latest = e;
  }
  return latest?.granted ?? false;
});

/// Append-only consent log. Never edited or removed, not even on deletion.
class ConsentLogNotifier extends Notifier<List<ConsentLogEntry>> {
  static const key = 'consent_log';

  @override
  List<ConsentLogEntry> build() => ref.read(localStoreProvider).readList(key).map(ConsentLogEntry.fromJson).toList();

  void append(ConsentLogEntry e) {
    state = [...state, e];
    ref.read(localStoreProvider).writeList(key, state.map((e) => e.toJson()).toList());
  }
}

final consentLogProvider = NotifierProvider<ConsentLogNotifier, List<ConsentLogEntry>>(ConsentLogNotifier.new);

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
    final wanted = productNumber(code) ?? code;
    for (final f in state) {
      final b = f.barcode;
      if (b != null && (b == code || productNumber(b) == wanted)) return f;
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

  /// Logs [amount] [unit] of [food]. Returns false if the food can't be
  /// measured in that unit.
  bool log({
    required DateTime day,
    required String mealId,
    required FoodItem food,
    double? grams,
    double? amount,
    FoodUnit unit = FoodUnit.g,
  }) {
    final qty = amount ?? grams ?? 100;
    final u = grams != null ? FoodUnit.g : unit;
    final macros = food.macrosFor(qty, u);
    if (macros == null) return false;
    upsert(
      DiaryEntry(
        id: newId('entry'),
        date: dateOnly(day),
        mealId: mealId,
        foodId: food.id,
        foodName: food.displayName,
        grams: food.gramsFor(qty, u) ?? 0,
        macros: macros,
        quantity: u == FoodUnit.g ? '' : u.format(qty),
        amount: qty,
        unit: u,
      ),
    );
    return true;
  }

  /// Changes the portion of a logged entry in place. Uses the food's current
  /// nutrition when it still exists, otherwise scales the logged macros.
  bool updatePortion(DiaryEntry e, double amount, FoodUnit unit, {FoodItem? food}) {
    Macros? macros;
    double? grams;
    if (food != null) {
      macros = food.macrosFor(amount, unit);
      grams = food.gramsFor(amount, unit);
    } else if (unit == FoodUnit.g && e.grams > 0) {
      macros = e.macros.scale(amount / e.grams);
      grams = amount;
    }
    if (macros == null) return false;
    upsert(
      DiaryEntry(
        id: e.id,
        date: e.date,
        mealId: e.mealId,
        foodId: e.foodId,
        foodName: e.foodName,
        grams: grams ?? 0,
        macros: macros,
        quantity: unit == FoodUnit.g ? '' : unit.format(amount),
        amount: amount,
        unit: unit,
      ),
    );
    return true;
  }

  /// Copies [entries] to each of [days] (same meal), skipping exact duplicates.
  int copyTo(List<DiaryEntry> entries, List<DateTime> days, {String? mealId}) {
    var n = 0;
    for (final day in days) {
      for (final e in entries) {
        upsert(e.copyTo(id: newId('entry'), date: dateOnly(day), mealId: mealId));
        n++;
      }
    }
    return n;
  }
}

final diaryProvider = NotifierProvider<DiaryNotifier, List<DiaryEntry>>(DiaryNotifier.new);

/// A meal copied with "Copy", waiting to be pasted into any meal on any day.
class CopiedMeal {
  const CopiedMeal({required this.mealName, required this.from, required this.entries});
  final String mealName;
  final DateTime from;
  final List<DiaryEntry> entries;
}

class MealClipboardNotifier extends Notifier<CopiedMeal?> {
  @override
  CopiedMeal? build() => null;
  void copy(CopiedMeal m) => state = m;
  void clear() => state = null;
}

final mealClipboardProvider = NotifierProvider<MealClipboardNotifier, CopiedMeal?>(MealClipboardNotifier.new);

/// The day shown in the diary. While it shows today it moves on by itself
/// at midnight and when the app comes back after a new day started; a day
/// the user picked stays put.
class SelectedDayNotifier extends Notifier<DateTime> {
  Timer? _midnight;
  bool _onToday = true;

  @override
  DateTime build() {
    final life = AppLifecycleListener(onResume: catchUp);
    ref.onDispose(() {
      _midnight?.cancel();
      life.dispose();
    });
    _armMidnight();
    return dateOnly(clock.now());
  }

  void set(DateTime day) {
    state = dateOnly(day);
    _onToday = state == dateOnly(clock.now());
  }

  /// Moves to the new today if the diary was showing "today".
  void catchUp() {
    final today = dateOnly(clock.now());
    if (_onToday && state != today) state = today;
    _armMidnight();
  }

  void _armMidnight() {
    _midnight?.cancel();
    final now = clock.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    _midnight = Timer(next.difference(now), catchUp);
  }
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

// ---------------------------------------------------------------- meals done

/// Meals the user marked as finished, per day ("2026-12-01|breakfast").
class CompletedMealsNotifier extends Notifier<Set<String>> {
  static const _key = 'meals_done';

  static String keyOf(DateTime day, String mealId) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}|$mealId';

  @override
  Set<String> build() => ref.read(localStoreProvider).readList(_key).map((e) => e['k'] as String).toSet();

  bool isDone(DateTime day, String mealId) => state.contains(keyOf(day, mealId));

  void toggle(DateTime day, String mealId) {
    final k = keyOf(day, mealId);
    state = state.contains(k) ? ({...state}..remove(k)) : {...state, k};
    ref.read(localStoreProvider).writeList(_key, [
      for (final k in state) {'k': k},
    ]);
  }
}

final completedMealsProvider = NotifierProvider<CompletedMealsNotifier, Set<String>>(CompletedMealsNotifier.new);

// ---------------------------------------------------------------- workout logs

class WorkoutLogsNotifier extends PersistedList<WorkoutLog> {
  @override
  String get storageKey => 'workout_logs';
  @override
  WorkoutLog fromJson(Map<String, dynamic> json) => WorkoutLog.fromJson(json);
  @override
  Map<String, dynamic> toJson(WorkoutLog item) => item.toJson();
  @override
  String idOf(WorkoutLog item) => item.id;

  @override
  void upsert(WorkoutLog item) {
    super.upsert(item);
    state = [...state]..sort((a, b) => a.date.compareTo(b.date));
  }
}

/// The gyms the user trains at; the first one is there from the start.
class GymsNotifier extends PersistedList<Gym> {
  @override
  String get storageKey => 'gyms';
  @override
  List<Gym> get initial => const [Gym.main];
  @override
  Gym fromJson(Map<String, dynamic> json) => Gym.fromJson(json);
  @override
  Map<String, dynamic> toJson(Gym item) => item.toJson();
  @override
  String idOf(Gym item) => item.id;
}

final gymsProvider = NotifierProvider<GymsNotifier, List<Gym>>(GymsNotifier.new);

/// The gym of the last workout, offered for the next one.
class CurrentGymNotifier extends Notifier<Gym> {
  static const _key = 'current_gym';

  @override
  Gym build() {
    final gyms = ref.watch(gymsProvider);
    final id = ref.read(localStoreProvider).readObject(_key)?['id'];
    return gyms.firstWhere((g) => g.id == id, orElse: () => gyms.firstOrNull ?? Gym.main);
  }

  void set(Gym gym) {
    ref.read(localStoreProvider).writeObject(_key, {'id': gym.id});
    state = gym;
  }
}

final currentGymProvider = NotifierProvider<CurrentGymNotifier, Gym>(CurrentGymNotifier.new);

/// The user's notes on an exercise at a gym ("seat 4, blue cable tower").
class ExerciseNotesNotifier extends Notifier<Map<String, String>> {
  static const _key = 'exercise_notes';
  static String _id(String gymId, String exerciseId) => '$gymId|$exerciseId';

  @override
  Map<String, String> build() =>
      ref.read(localStoreProvider).readObject(_key)?.map((k, v) => MapEntry(k, v as String)) ?? const {};

  String of(String gymId, String exerciseId) => state[_id(gymId, exerciseId)] ?? '';

  void set(String gymId, String exerciseId, String text) {
    // An empty note stays as '' so the removal also reaches other phones.
    state = {...state, _id(gymId, exerciseId): text.trim()};
    ref.read(localStoreProvider).writeObject(_key, state);
  }
}

final exerciseNotesProvider = NotifierProvider<ExerciseNotesNotifier, Map<String, String>>(ExerciseNotesNotifier.new);

final workoutLogsProvider = NotifierProvider<WorkoutLogsNotifier, List<WorkoutLog>>(WorkoutLogsNotifier.new);

class CardioNotifier extends PersistedList<CardioSession> {
  @override
  String get storageKey => 'cardio';
  @override
  CardioSession fromJson(Map<String, dynamic> json) => CardioSession.fromJson(json);
  @override
  Map<String, dynamic> toJson(CardioSession item) => item.toJson();
  @override
  String idOf(CardioSession item) => item.id;

  @override
  void upsert(CardioSession item) {
    super.upsert(item);
    state = [...state]..sort((a, b) => b.date.compareTo(a.date));
  }
}

final cardioProvider = NotifierProvider<CardioNotifier, List<CardioSession>>(CardioNotifier.new);

// ---------------------------------------------------------------- profile

class ProfileNotifier extends Notifier<UserProfile?> {
  static const _key = 'profile';
  @override
  UserProfile? build() {
    final j = ref.read(localStoreProvider).readObject(_key);
    return j == null ? null : UserProfile.fromJson(j);
  }

  void set(UserProfile p) {
    state = p;
    ref.read(localStoreProvider).writeObject(_key, p.toJson());
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile?>(ProfileNotifier.new);

/// Body weight for calorie estimates: latest check-in, else questionnaire, else 70 kg.
final bodyWeightProvider = Provider<double>((ref) {
  final withWeight = ref.watch(checkInsProvider).where((c) => c.weightKg != null);
  return withWeight.isNotEmpty ? withWeight.last.weightKg! : (ref.watch(profileProvider)?.weightKg ?? 70);
});

// ---------------------------------------------------------------- coach

class CoachMessagesNotifier extends PersistedList<CoachMessage> {
  @override
  String get storageKey => 'coach_messages';
  @override
  CoachMessage fromJson(Map<String, dynamic> json) => CoachMessage.fromJson(json);
  @override
  Map<String, dynamic> toJson(CoachMessage item) => item.toJson();
  @override
  String idOf(CoachMessage item) => item.id;
}

final coachMessagesProvider = NotifierProvider<CoachMessagesNotifier, List<CoachMessage>>(CoachMessagesNotifier.new);

// ---------------------------------------------------------------- reminders

/// Weekly check-in reminder: weekday (1 = Monday) and time, or off.
class CheckInReminder {
  final bool enabled;
  final int weekday;
  final int hour;
  final int minute;
  const CheckInReminder({this.enabled = true, this.weekday = DateTime.sunday, this.hour = 9, this.minute = 0});

  Map<String, dynamic> toJson() => {'enabled': enabled, 'weekday': weekday, 'hour': hour, 'minute': minute};
  factory CheckInReminder.fromJson(Map<String, dynamic> j) => CheckInReminder(
    enabled: j['enabled'] as bool,
    weekday: j['weekday'] as int,
    hour: j['hour'] as int,
    minute: j['minute'] as int,
  );
}

class CheckInReminderNotifier extends Notifier<CheckInReminder> {
  static const _key = 'checkin_reminder';
  @override
  CheckInReminder build() {
    final j = ref.read(localStoreProvider).readObject(_key);
    return j == null ? const CheckInReminder() : CheckInReminder.fromJson(j);
  }

  void set(CheckInReminder r) {
    state = r;
    ref.read(localStoreProvider).writeObject(_key, r.toJson());
  }
}

final checkInReminderProvider = NotifierProvider<CheckInReminderNotifier, CheckInReminder>(CheckInReminderNotifier.new);

// ---------------------------------------------------------------- daily tracking

String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A number per day (water in ml, steps), stored as one JSON object.
abstract class DailyCounter extends Notifier<Map<String, int>> {
  String get storageKey;

  @override
  Map<String, int> build() {
    final j = ref.read(localStoreProvider).readObject(storageKey) ?? const {};
    return j.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  int of(DateTime day) => state[dayKey(day)] ?? 0;

  void set(DateTime day, int value) {
    state = {...state, dayKey(day): value < 0 ? 0 : value};
    ref.read(localStoreProvider).writeObject(storageKey, state);
  }

  void add(DateTime day, int delta) => set(day, of(day) + delta);
}

class WaterNotifier extends DailyCounter {
  @override
  String get storageKey => 'water_ml';
}

final waterProvider = NotifierProvider<WaterNotifier, Map<String, int>>(WaterNotifier.new);

/// Steps per day: synced from Apple Health / Health Connect, or typed in.
class StepsNotifier extends DailyCounter {
  @override
  String get storageKey => 'steps';
}

final stepsProvider = NotifierProvider<StepsNotifier, Map<String, int>>(StepsNotifier.new);

/// The user's own targets besides macros.
class ActivityGoals {
  final int steps;
  final int waterMl;
  final int workoutsPerWeek;
  final int cardioMinutesPerWeek;
  const ActivityGoals({
    this.steps = 8000,
    this.waterMl = 2500,
    this.workoutsPerWeek = 3,
    this.cardioMinutesPerWeek = 90,
  });

  Map<String, dynamic> toJson() => {
    'steps': steps,
    'waterMl': waterMl,
    'workoutsPerWeek': workoutsPerWeek,
    'cardioMinutesPerWeek': cardioMinutesPerWeek,
  };
  factory ActivityGoals.fromJson(Map<String, dynamic> j) => ActivityGoals(
    steps: j['steps'] as int,
    waterMl: j['waterMl'] as int,
    workoutsPerWeek: j['workoutsPerWeek'] as int,
    cardioMinutesPerWeek: j['cardioMinutesPerWeek'] as int,
  );
}

class ActivityGoalsNotifier extends Notifier<ActivityGoals> {
  static const _key = 'activity_goals';
  @override
  ActivityGoals build() {
    final j = ref.read(localStoreProvider).readObject(_key);
    return j == null ? const ActivityGoals() : ActivityGoals.fromJson(j);
  }

  void set(ActivityGoals g) {
    state = g;
    ref.read(localStoreProvider).writeObject(_key, g.toJson());
  }
}

final activityGoalsProvider = NotifierProvider<ActivityGoalsNotifier, ActivityGoals>(ActivityGoalsNotifier.new);

/// Goals already celebrated ("steps|2026-12-01"), so each win is cheered once.
class CelebratedNotifier extends Notifier<Set<String>> {
  static const _key = 'celebrated';
  @override
  Set<String> build() => ref.read(localStoreProvider).readList(_key).map((e) => e['k'] as String).toSet();

  /// True the first time [key] is seen.
  bool claim(String key) {
    if (state.contains(key)) return false;
    state = {...state, key};
    ref.read(localStoreProvider).writeList(_key, [
      for (final k in state) {'k': k},
    ]);
    return true;
  }
}

final celebratedProvider = NotifierProvider<CelebratedNotifier, Set<String>>(CelebratedNotifier.new);

/// Conversation with customer support (stand-in for the support platform).
class SupportMessagesNotifier extends PersistedList<CoachMessage> {
  @override
  String get storageKey => 'support_messages';
  @override
  CoachMessage fromJson(Map<String, dynamic> json) => CoachMessage.fromJson(json);
  @override
  Map<String, dynamic> toJson(CoachMessage item) => item.toJson();
  @override
  String idOf(CoachMessage item) => item.id;
}

final supportMessagesProvider = NotifierProvider<SupportMessagesNotifier, List<CoachMessage>>(
  SupportMessagesNotifier.new,
);

// ---------------------------------------------------------------- coaches

class TrainersNotifier extends PersistedList<TrainerProfile> {
  @override
  String get storageKey => 'trainers';
  @override
  List<TrainerProfile> get initial => sampleTrainers;
  @override
  TrainerProfile fromJson(Map<String, dynamic> json) => TrainerProfile.fromJson(json);
  @override
  Map<String, dynamic> toJson(TrainerProfile item) => item.toJson();
  @override
  String idOf(TrainerProfile item) => item.id;

  TrainerProfile? get mine => state.where((t) => t.mine).firstOrNull;

  void addPost(TrainerProfile t, String text) => upsert(
    t.copyWith(
      posts: [
        TrainerPost(id: 'post_${DateTime.now().microsecondsSinceEpoch}', at: DateTime.now().toUtc(), text: text),
        ...t.posts,
      ],
    ),
  );

  void removePost(TrainerProfile t, String postId) =>
      upsert(t.copyWith(posts: t.posts.where((p) => p.id != postId).toList()));
}

final trainersProvider = NotifierProvider<TrainersNotifier, List<TrainerProfile>>(TrainersNotifier.new);

class CoachingRequestsNotifier extends PersistedList<CoachingRequest> {
  @override
  String get storageKey => 'coaching_requests';
  @override
  CoachingRequest fromJson(Map<String, dynamic> json) => CoachingRequest.fromJson(json);
  @override
  Map<String, dynamic> toJson(CoachingRequest item) => item.toJson();
  @override
  String idOf(CoachingRequest item) => item.id;
}

final coachingRequestsProvider = NotifierProvider<CoachingRequestsNotifier, List<CoachingRequest>>(
  CoachingRequestsNotifier.new,
);
