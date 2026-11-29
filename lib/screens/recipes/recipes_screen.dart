import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/progress.dart';
import '../../widgets/requires_registration.dart';
import 'recipe_form_screen.dart';

class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesProvider);
    final canShare = ref.watch(accountProvider).isRegistered;
    final featured = recipes.where((r) => r.official).toList();
    final community = recipes
        .where((r) => !r.official && r.visibility == RecipeVisibility.community)
        .toList();
    final mine = recipes.where((r) => r.mine).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Recipes'),
          actions: const [ProfileButton()],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Featured'),
              Tab(text: 'Community'),
              Tab(text: 'Mine'),
            ],
          ),
        ),
        floatingActionButton: canShare
            ? FloatingActionButton.extended(
                heroTag: null,
                icon: const Icon(Icons.add),
                label: const Text('New recipe'),
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecipeFormScreen())),
              )
            : null,
        body: TabBarView(
          children: [
            _RecipeList(recipes: featured, empty: 'No featured recipes yet.'),
            _RecipeList(recipes: community, empty: 'No community recipes yet. Share one!'),
            canShare
                ? _RecipeList(recipes: mine, empty: 'Your private and shared recipes appear here.')
                : const RequiresRegistration(feature: 'your own recipes', child: SizedBox()),
          ],
        ),
      ),
    );
  }
}

class _RecipeList extends StatelessWidget {
  const _RecipeList({required this.recipes, required this.empty});
  final List<Recipe> recipes;
  final String empty;

  @override
  Widget build(BuildContext context) {
    if (recipes.isEmpty) return Center(child: Text(empty));
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        for (final r in recipes)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: ListTile(
              title: Text(r.title),
              subtitle: Text(
                '${r.kcal.round()} kcal · P ${r.protein.round()} g · C ${r.carbs.round()} g · F ${r.fat.round()} g per serving\nby ${r.author}',
              ),
              isThreeLine: true,
              trailing: r.mine
                  ? Icon(
                      r.visibility == RecipeVisibility.community ? Icons.public : Icons.lock_outline,
                      size: 18,
                    )
                  : null,
              onTap: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r))),
            ),
          ),
      ],
    );
  }
}

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = recipe;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(r.title),
        actions: [
          if (r.mine)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  Navigator.of(context)
                      .pushReplacement(MaterialPageRoute(builder: (_) => RecipeFormScreen(existing: r))),
            ),
          if (!r.mine && !r.official)
            IconButton(
              tooltip: 'Report',
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Thanks, our team will review this recipe.'))),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${r.servings} serving${r.servings == 1 ? '' : 's'} · by ${r.author}', style: t.labelLarge),
          const SizedBox(height: 8),
          Text(
            'Per serving: ${r.kcal.round()} kcal · protein ${r.protein.round()} g · carbs ${r.carbs.round()} g · fat ${r.fat.round()} g',
          ),
          const SizedBox(height: 16),
          Text('Ingredients', style: t.titleMedium),
          for (final i in r.ingredients) Text('• $i'),
          const SizedBox(height: 16),
          Text('Method', style: t.titleMedium),
          for (var i = 0; i < r.steps.length; i++)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text('${i + 1}. ${r.steps[i]}')),
        ],
      ),
    );
  }
}
