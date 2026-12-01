import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/progress.dart';
import '../../widgets/requires_registration.dart';
import 'recipe_form_screen.dart';

enum _RecipeFilter { featured, community, mine }

/// Recipes inside the Library tab: the owner's featured recipes, shared
/// community recipes and the user's own (private or shared).
class RecipesTab extends ConsumerStatefulWidget {
  const RecipesTab({super.key});

  @override
  ConsumerState<RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends ConsumerState<RecipesTab> {
  _RecipeFilter _filter = _RecipeFilter.featured;

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipesProvider);
    final canShare = ref.watch(accountProvider).isRegistered;
    final list = switch (_filter) {
      _RecipeFilter.featured => recipes.where((r) => r.official).toList(),
      _RecipeFilter.community =>
        recipes.where((r) => !r.official && r.visibility == RecipeVisibility.community).toList(),
      _RecipeFilter.mine => recipes.where((r) => r.mine).toList(),
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              for (final f in _RecipeFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(switch (f) {
                      _RecipeFilter.featured => 'Featured',
                      _RecipeFilter.community => 'Community',
                      _RecipeFilter.mine => 'Mine',
                    }),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
              const Spacer(),
              if (canShare)
                IconButton.filledTonal(
                  tooltip: 'New recipe',
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecipeFormScreen())),
                ),
            ],
          ),
        ),
        Expanded(
          child: _filter == _RecipeFilter.mine && !canShare
              ? const RequiresRegistration(feature: 'your own recipes', child: SizedBox())
              : _RecipeList(
                  recipes: list,
                  empty: switch (_filter) {
                    _RecipeFilter.featured => 'No featured recipes yet.',
                    _RecipeFilter.community => 'No community recipes yet. Share one!',
                    _RecipeFilter.mine => 'Your private and shared recipes appear here.',
                  },
                ),
        ),
      ],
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
                  ? Icon(r.visibility == RecipeVisibility.community ? Icons.public : Icons.lock_outline, size: 18)
                  : null,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r))),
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
              onPressed: () =>
                  ScaffoldMessenger.of(context)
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
