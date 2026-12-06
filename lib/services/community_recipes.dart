import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../backend/sync_controller.dart' show backendProvider;
import '../data/providers.dart';
import '../models/progress.dart';

/// Recipes other users have shared, from the server. Shared recipes are the
/// one kind of user data that leaves the phone without the subscription:
/// the user publishes them on purpose, for everyone to see.
class CommunityRecipesNotifier extends AsyncNotifier<List<Recipe>> {
  @override
  Future<List<Recipe>> build() async {
    try {
      return await ref.read(backendProvider).fetchCommunityRecipes();
    } catch (_) {
      return const [];
    }
  }

  Future<void> refresh() async {
    // Keep showing the current list while the new one loads.
    state = AsyncData(await build());
  }

  /// Publishes [recipe] (with its photo, if it has one on this phone) and
  /// keeps the local copy marked as shared.
  Future<void> share(Recipe recipe) async {
    final local = recipe.image;
    List<int>? photo;
    if (local != null && !local.startsWith('http') && !local.startsWith('assets/')) {
      final file = File(local);
      if (file.existsSync()) photo = await compute(shrinkRecipePhoto, await file.readAsBytes());
    }
    await ref
        .read(backendProvider)
        .publishRecipe(recipe.copyWith(visibility: RecipeVisibility.community), photo: photo);
    ref.read(recipesProvider.notifier).upsert(recipe.copyWith(visibility: RecipeVisibility.community));
    await refresh();
  }

  /// Takes a shared recipe back; the user keeps it privately.
  Future<void> unshare(Recipe recipe) async {
    await ref.read(backendProvider).unpublishRecipe(recipe.id);
    if (recipe.mine) ref.read(recipesProvider.notifier).upsert(recipe.copyWith(visibility: RecipeVisibility.private));
    await refresh();
  }

  Future<void> report(Recipe recipe, String reason) => ref.read(backendProvider).reportRecipe(recipe.id, reason);
}

final communityRecipesProvider = AsyncNotifierProvider<CommunityRecipesNotifier, List<Recipe>>(
  CommunityRecipesNotifier.new,
);

/// 1200 px on the long side, JPEG: sharp in the app, small to upload.
List<int>? shrinkRecipePhoto(List<int> bytes) {
  final image = img.decodeImage(Uint8List.fromList(bytes));
  if (image == null) return null;
  final resized = image.width >= image.height
      ? img.copyResize(image, width: image.width > 1200 ? 1200 : image.width)
      : img.copyResize(image, height: image.height > 1200 ? 1200 : image.height);
  return img.encodeJpg(resized, quality: 82);
}
