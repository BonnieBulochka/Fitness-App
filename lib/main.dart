import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'backend/backend.dart';
import 'backend/supabase_backend.dart';
import 'backend/sync_controller.dart';
import 'data/local_store.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final Backend backend = BackendConfig.configured ? await SupabaseBackend.initialize() : const OfflineBackend();
  runApp(
    ProviderScope(
      overrides: [localStoreProvider.overrideWithValue(LocalStore(prefs)), backendProvider.overrideWithValue(backend)],
      child: const FitnessApp(),
    ),
  );
}
