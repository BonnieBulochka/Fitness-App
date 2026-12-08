import '../models/account.dart';
import '../models/progress.dart' show Recipe;

/// Supabase project, given at build time:
/// `flutter build ios --dart-define-from-file=supabase.env.json` with
/// `{"SUPABASE_URL": "https://….supabase.co", "SUPABASE_KEY": "sb_publishable_…"}`
/// (the publishable/anon key is meant to ship in apps; never the secret key).
/// Without them the app runs fully offline, as before.
abstract final class BackendConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const key = String.fromEnvironment('SUPABASE_KEY');
  static bool get configured => url.isNotEmpty && key.isNotEmpty;

  /// Where the link in a sign-in email sends the user: back into the app
  /// (URL scheme in ios/Runner/Info.plist). Must be listed under
  /// Authentication → URL Configuration → Redirect URLs.
  static const redirect = 'com.befit.fitnessapp://login-callback';

  /// What the sign-in email contains. Supabase's built-in sender only sends
  /// its default email with a link; once a custom SMTP sender is set up and
  /// the templates show `{{ .Token }}`, build with
  /// `"EMAIL_SIGN_IN": "code"` to ask for the 6-digit code instead.
  static const emailCodes = String.fromEnvironment('EMAIL_SIGN_IN') == 'code';
}

class BackendUser {
  final String id;
  final String? email;
  final String? displayName;
  const BackendUser({required this.id, this.email, this.displayName});
}

/// One synced storage key as the server holds it.
class RemoteDoc {
  final String key;

  /// JSON text of the value.
  final String json;

  /// Device time (ms) of the write that produced it.
  final int updatedMs;
  const RemoteDoc(this.key, this.json, this.updatedMs);
}

/// A failure worth showing to the user, already in plain words.
class BackendException implements Exception {
  final String message;
  const BackendException(this.message);
  @override
  String toString() => message;
}

/// Everything the app needs from the server in phase 1.
abstract class Backend {
  bool get enabled;
  BackendUser? get currentUser;

  /// Sign-ins and sign-outs as they happen (not the session restored at
  /// start-up, nor token refreshes): a sign-in here was just made.
  Stream<BackendUser?> get userChanges;

  /// Emails a one-time sign-in code. Creates the account if the email is
  /// new ([name] is stored with it). No passwords.
  Future<void> sendEmailCode(String email, {String? name});

  /// Checks the emailed code and signs in.
  Future<BackendUser> verifyEmailCode(String email, String code);
  Future<void> signOut();

  Future<List<RemoteDoc>> fetchDocs();
  Future<void> putDocs(List<RemoteDoc> docs);
  Future<void> deleteDocs(List<String> keys);

  /// Appends consent log lines. Lines already on the server are ignored.
  Future<void> appendConsent(List<ConsentLogEntry> entries);

  /// Deletes the account and its data on the server.
  Future<void> deleteAccount();

  /// Calls a server function (e.g. the AI coach) as the signed-in user and
  /// returns its JSON answer.
  Future<Map<String, dynamic>> callFunction(String name, Map<String, dynamic> body);

  /// Recipes users have shared, newest first (guests can read them too).
  Future<List<Recipe>> fetchCommunityRecipes();

  /// Shares (or updates) the signed-in user's recipe with everyone; uploads
  /// [photo] (JPEG) if given. Returns the picture's web address, if any.
  Future<String?> publishRecipe(Recipe recipe, {List<int>? photo});

  /// Takes a shared recipe back.
  Future<void> unpublishRecipe(String id);

  /// Reports a shared recipe; three reports hide it until it is reviewed.
  Future<void> reportRecipe(String id, String reason);
}

/// The app without a server: nothing is signed in, nothing syncs.
class OfflineBackend implements Backend {
  const OfflineBackend();
  static const _msg = BackendException('The cloud is not connected in this version of the app.');

  @override
  bool get enabled => false;
  @override
  BackendUser? get currentUser => null;
  @override
  Stream<BackendUser?> get userChanges => const Stream.empty();
  @override
  Future<void> sendEmailCode(String email, {String? name}) => Future.error(_msg);
  @override
  Future<BackendUser> verifyEmailCode(String email, String code) => Future.error(_msg);
  @override
  Future<void> signOut() async {}
  @override
  Future<List<RemoteDoc>> fetchDocs() async => const [];
  @override
  Future<void> putDocs(List<RemoteDoc> docs) async {}
  @override
  Future<void> deleteDocs(List<String> keys) async {}
  @override
  Future<void> appendConsent(List<ConsentLogEntry> entries) async {}
  @override
  Future<void> deleteAccount() async {}
  @override
  Future<Map<String, dynamic>> callFunction(String name, Map<String, dynamic> body) => Future.error(_msg);
  @override
  Future<List<Recipe>> fetchCommunityRecipes() async => const [];
  @override
  Future<String?> publishRecipe(Recipe recipe, {List<int>? photo}) => Future.error(_msg);
  @override
  Future<void> unpublishRecipe(String id) async {}
  @override
  Future<void> reportRecipe(String id, String reason) async {}
}
