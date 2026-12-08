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
    Future.microtask(publishPending);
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

  static const pendingKey = 'pending_shares';

  /// Recipes the user shared while the server couldn't be reached. They show
  /// in Community on this phone and are published on the next try.
  Set<String> get _pending => {...(ref.read(localStoreProvider).readObject(pendingKey)?['ids'] as List? ?? const [])};

  void _setPending(Set<String> ids) =>
      ref.read(localStoreProvider).writeObject(pendingKey, ids.isEmpty ? null : {'ids': ids.toList()});

  Future<void> _publish(Recipe recipe) async {
    final local = recipe.image;
    List<int>? photo;
    if (local != null && !local.startsWith('http') && !local.startsWith('assets/')) {
      final file = File(local);
      if (file.existsSync()) photo = await compute(shrinkRecipePhoto, await file.readAsBytes());
    }
    await ref
        .read(backendProvider)
        .publishRecipe(recipe.copyWith(visibility: RecipeVisibility.community), photo: photo);
  }

  /// Saves [recipe] as shared and publishes it (with its photo, if it has one
  /// on this phone). Returns false if it couldn't be published now: it is
  /// then queued and published by [publishPending].
  Future<bool> share(Recipe recipe) async {
    ref.read(recipesProvider.notifier).upsert(recipe.copyWith(visibility: RecipeVisibility.community));
    try {
      await _publish(recipe);
    } catch (_) {
      _setPending({..._pending, recipe.id});
      return false;
    }
    _setPending(_pending..remove(recipe.id));
    await refresh();
    return true;
  }

  bool _publishing = false;

  /// Publishes the recipes queued by [share]. Called when the app starts and
  /// when the community list loads; whatever still fails stays queued.
  Future<void> publishPending() async {
    if (_publishing) return;
    final ids = _pending;
    if (ids.isEmpty) return;
    _publishing = true;
    var published = false;
    try {
      final recipes = {for (final r in ref.read(recipesProvider)) r.id: r};
      for (final id in ids.toList()) {
        final r = recipes[id];
        if (r == null || !r.mine || r.visibility != RecipeVisibility.community) {
          ids.remove(id);
          continue;
        }
        try {
          await _publish(r);
          ids.remove(id);
          published = true;
        } catch (_) {
          // Stays queued for the next try.
        }
      }
      _setPending(ids);
    } finally {
      _publishing = false;
    }
    if (published) await refresh();
  }

  /// Takes a shared recipe back; the user keeps it privately.
  Future<void> unshare(Recipe recipe) async {
    if (_pending.contains(recipe.id)) {
      _setPending(_pending..remove(recipe.id));
    } else {
      await ref.read(backendProvider).unpublishRecipe(recipe.id);
    }
    if (recipe.mine) ref.read(recipesProvider.notifier).upsert(recipe.copyWith(visibility: RecipeVisibility.private));
    await refresh();
  }

  Future<void> report(Recipe recipe, String reason) => ref.read(backendProvider).reportRecipe(recipe.id, reason);

  /// Blocks the recipe's author: none of their recipes are shown again, and
  /// the recipe is reported so the team knows about it.
  Future<void> blockAuthor(Recipe recipe) async {
    final id = recipe.authorId;
    if (id == null) return;
    ref.read(blockedAuthorsProvider.notifier).block(id, recipe.author);
    try {
      await report(recipe, 'Author blocked by a user');
    } catch (_) {
      // Blocking works on this phone even if the report can't be sent.
    }
  }
}

/// Authors of shared recipes the user has blocked (account id → name). Kept
/// with the account's data, so it follows the user to a new phone.
class BlockedAuthorsNotifier extends Notifier<Map<String, String>> {
  static const key = 'blocked_authors';

  @override
  Map<String, String> build() {
    final j = ref.read(localStoreProvider).readObject(key);
    return {for (final e in (j?['authors'] as Map? ?? const {}).entries) e.key as String: e.value as String};
  }

  void _set(Map<String, String> v) {
    state = v;
    ref.read(localStoreProvider).writeObject(key, {'authors': v});
  }

  void block(String id, String name) => _set({...state, id: name});

  void unblock(String id) => _set({...state}..remove(id));
}

final blockedAuthorsProvider = NotifierProvider<BlockedAuthorsNotifier, Map<String, String>>(
  BlockedAuthorsNotifier.new,
);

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
