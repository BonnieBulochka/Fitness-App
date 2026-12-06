import 'dart:io';

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/progress.dart';
import '../../theme.dart';

/// The assets bundled with the app, read once.
final bundledAssetsProvider = FutureProvider<Set<String>>((ref) async {
  try {
    return (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
  } catch (_) {
    return const {};
  }
});

/// Colours, an emoji and an icon per category, for recipes without a
/// picture yet.
(List<Color>, String, IconData) recipeStyle(String category) => switch (category) {
  'Breakfast' => ([const Color(0xFFFFB86B), const Color(0xFFFF7A45)], '🥞', Icons.breakfast_dining),
  'Dessert' => ([const Color(0xFFFF8FC7), const Color(0xFFB66DFF)], '🍰', Icons.cake),
  'Baking' => ([const Color(0xFFFFD447), const Color(0xFFFF7A45)], '🥧', Icons.bakery_dining),
  'Savoury' => ([const Color(0xFF8CF55B), const Color(0xFF2FA36B)], '🥟', Icons.dinner_dining),
  'Lunch' || 'Dinner' => ([const Color(0xFF4DA3FF), const Color(0xFF2F5FD8)], '🥗', Icons.rice_bowl),
  'Snack' => ([const Color(0xFFB66DFF), const Color(0xFF4DA3FF)], '🥜', Icons.cookie),
  _ => ([AppColors.pink, AppColors.violet], '🍽️', Icons.restaurant),
};

/// Apple's emoji look great on iPhone; Android's emoji font misses some of
/// them, so Android shows Material icons instead.
bool get _useEmoji => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

/// The category's symbol: an emoji on Apple devices, an icon elsewhere.
class CategoryGlyph extends StatelessWidget {
  const CategoryGlyph(this.category, {super.key, this.size = 16, this.color});
  final String category;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final (_, emoji, icon) = recipeStyle(category);
    return _useEmoji
        ? Text(emoji, style: TextStyle(fontSize: size, height: 1))
        : Icon(icon, size: size * 1.2, color: color ?? Colors.white);
  }
}

const recipeCategories = ['Breakfast', 'Lunch', 'Dinner', 'Savoury', 'Dessert', 'Baking', 'Snack', 'Other'];

/// The dish's picture, or a coloured cover while there is none.
class RecipeCover extends ConsumerWidget {
  const RecipeCover({super.key, required this.recipe, this.big = false});
  final Recipe recipe;
  final bool big;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final src = recipe.image;
    final fallback = _Fallback(recipe: recipe, big: big);
    if (src == null || src.isEmpty) return fallback;
    if (src.startsWith('assets/')) {
      final assets = ref.watch(bundledAssetsProvider).value;
      if (assets == null || !assets.contains(src)) return fallback;
      return Image.asset(src, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
    }
    if (src.startsWith('http')) {
      return Image.network(
        src,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (_, child, progress) => progress == null ? child : fallback,
      );
    }
    final file = File(src);
    return file.existsSync() ? Image.file(file, fit: BoxFit.cover) : fallback;
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.recipe, required this.big});
  final Recipe recipe;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final (colors, _, _) = recipeStyle(recipe.category);
    return DecoratedBox(
      key: const Key('recipeCoverFallback'),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Stack(
        children: [
          Positioned(
            right: big ? -20 : -12,
            bottom: big ? -30 : -16,
            child: Opacity(opacity: 0.25, child: CategoryGlyph(recipe.category, size: big ? 200 : 100)),
          ),
          Center(child: CategoryGlyph(recipe.category, size: big ? 88 : 44)),
        ],
      ),
    );
  }
}
