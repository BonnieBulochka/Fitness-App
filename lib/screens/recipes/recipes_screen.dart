import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/backend.dart';
import '../../data/cookbook_recipes.dart' show cookbookAuthor;
import '../../data/providers.dart';
import '../../models/progress.dart';
import '../../services/community_recipes.dart';
import '../../theme.dart';
import 'recipe_cover.dart';
import 'recipe_form_screen.dart';

enum _RecipeFilter { featured, community, mine }

/// Recipes inside the Library tab: the featured cookbook, recipes other
/// users shared, and the user's own (private or shared).
class RecipesTab extends ConsumerStatefulWidget {
  const RecipesTab({super.key});

  @override
  ConsumerState<RecipesTab> createState() => _RecipesTabState();
}

class _RecipesTabState extends ConsumerState<RecipesTab> {
  _RecipeFilter _filter = _RecipeFilter.featured;
  String? _category;

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipesProvider);
    final community = ref.watch(communityRecipesProvider);
    var list = switch (_filter) {
      _RecipeFilter.featured => recipes.where((r) => r.official).toList(),
      _RecipeFilter.community => _communityList(
        recipes,
        community.value ?? const [],
        ref.watch(blockedAuthorsProvider),
      ),
      _RecipeFilter.mine => recipes.where((r) => r.mine).toList(),
    };
    final categories = [
      for (final c in recipeCategories)
        if (list.any((r) => r.category == c)) c,
    ];
    if (_category != null) list = list.where((r) => r.category == _category).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in _RecipeFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: Key('recipes_${f.name}'),
                            label: Text(switch (f) {
                              _RecipeFilter.featured => 'Featured',
                              _RecipeFilter.community => 'Community',
                              _RecipeFilter.mine => 'Mine',
                            }),
                            selected: _filter == f,
                            onSelected: (_) => setState(() {
                              _filter = f;
                              _category = null;
                              if (f == _RecipeFilter.community) ref.read(communityRecipesProvider.notifier).refresh();
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton.filled(
                key: const Key('newRecipe'),
                tooltip: 'New recipe',
                icon: const Icon(Icons.add),
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecipeFormScreen())),
              ),
            ],
          ),
        ),
        if (categories.length > 1)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              children: [
                for (final c in [null, ...categories])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      visualDensity: VisualDensity.compact,
                      avatar: c == null ? null : CategoryGlyph(c, color: Theme.of(context).colorScheme.primary),
                      label: Text(c ?? 'All'),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(communityRecipesProvider.notifier).refresh(),
            child: list.isEmpty
                ? ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(switch (_filter) {
                          _RecipeFilter.featured => 'No featured recipes yet.',
                          _RecipeFilter.community =>
                            community.isLoading
                                ? 'Loading recipes from the community…'
                                : 'No community recipes yet. Share one of yours with the + button!',
                          _RecipeFilter.mine => 'Your own recipes appear here – private or shared.',
                        }, textAlign: TextAlign.center),
                      ),
                    ],
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 260,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: list.length,
                    itemBuilder: (_, i) => RecipeCard(recipe: list[i]),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Everything shared with everyone: the user's own shared recipes (shown even
/// before the server answers), recipes other users shared (newest first), and
/// the BonniFit cookbook, which ships with the app for every user.
List<Recipe> _communityList(List<Recipe> local, List<Recipe> all, Map<String, String> blocked) {
  final remote = all.where((r) => !blocked.containsKey(r.authorId)).toList();
  final ids = {for (final r in all) r.id};
  final mine = local.where((r) => r.mine && r.visibility == RecipeVisibility.community && !ids.contains(r.id));
  final cookbook = local.where((r) => r.official && r.author == cookbookAuthor && !ids.contains(r.id));
  return [...mine, ...remote, ...cookbook];
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 13, color: Colors.white), const SizedBox(width: 3)],
        Text(
          text,
          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// A picture card: the dish, time, calories and protein at a glance.
class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final r = recipe;
    return Card(
      key: Key('recipe_${r.id}'),
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'recipe_${r.id}',
                    child: RecipeCover(recipe: r),
                  ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: _Pill('${r.kcal.round()} kcal', icon: Icons.local_fire_department),
                  ),
                  if (r.minutes != null)
                    Positioned(right: 8, top: 8, child: _Pill('${r.minutes} min', icon: Icons.schedule)),
                  if (r.mine)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: _Pill(
                        r.visibility == RecipeVisibility.community ? 'Shared' : 'Private',
                        icon: r.visibility == RecipeVisibility.community ? Icons.public : Icons.lock_outline,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'P ${r.protein.round()} g · C ${r.carbs.round()} g · F ${r.fat.round()} g',
                    style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe});
  final Recipe recipe;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  final _have = <int>{};

  Future<void> _report() async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report this recipe'),
        content: TextField(
          controller: reason,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'What is wrong with it? (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Report')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(communityRecipesProvider.notifier).report(widget.recipe, reason.text.trim());
      messenger.showSnackBar(const SnackBar(content: Text('Thanks – we will review this recipe.')));
    } on BackendException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _block() async {
    final r = widget.recipe;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Block ${r.author}?'),
        content: const Text(
          'You won\'t see any recipes from this author again, and we\'ll let our team know. '
          'You can unblock them in Settings → Privacy.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            key: const Key('confirmBlock'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Block'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await ref.read(communityRecipesProvider.notifier).blockAuthor(r);
    nav.pop();
    messenger.showSnackBar(SnackBar(content: Text('${r.author} is blocked.')));
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final t = Theme.of(context);
    Widget macro(String value, String label, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: t.textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800),
          ),
          Text(label, style: t.textTheme.labelSmall),
        ],
      ),
    );
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            actions: [
              if (r.mine)
                IconButton.filledTonal(
                  key: const Key('editRecipe'),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      Navigator.of(context)
                          .pushReplacement(MaterialPageRoute(builder: (_) => RecipeFormScreen(existing: r))),
                ),
              if (!r.mine && !r.official)
                IconButton.filledTonal(
                  key: const Key('reportRecipe'),
                  tooltip: 'Report',
                  icon: const Icon(Icons.flag_outlined),
                  onPressed: _report,
                ),
              if (!r.mine && !r.official && r.authorId != null)
                IconButton.filledTonal(
                  key: const Key('blockAuthor'),
                  tooltip: 'Block author',
                  icon: const Icon(Icons.block),
                  onPressed: _block,
                ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'recipe_${r.id}',
                    child: RecipeCover(recipe: r, big: true),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.transparent, Color(0xCC000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CategoryGlyph(r.category, size: 13, color: Colors.white70),
                            const SizedBox(width: 6),
                            Text(
                              r.category.toUpperCase(),
                              style: const TextStyle(color: Colors.white70, letterSpacing: 1.2, fontSize: 12),
                            ),
                          ],
                        ),
                        Text(
                          r.title,
                          style: t.textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            sliver: SliverList.list(
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    if (r.minutes != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule, size: 18),
                          const SizedBox(width: 4),
                          Text('${r.minutes} min'),
                        ],
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.restaurant, size: 18),
                        const SizedBox(width: 4),
                        Text('${r.servings} serving${r.servings == 1 ? '' : 's'}'),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [const Icon(Icons.person_outline, size: 18), const SizedBox(width: 4), Text(r.author)],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            macro('${r.kcal.round()}', 'kcal', AppColors.kcal),
                            macro('${r.protein.round()} g', 'protein', AppColors.protein),
                            macro('${r.carbs.round()} g', 'carbs', AppColors.carbs),
                            macro('${r.fat.round()} g', 'fat', AppColors.fat),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('per serving', style: t.textTheme.labelSmall),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Ingredients', style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                for (var i = 0; i < r.ingredients.length; i++)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _have.contains(i),
                    onChanged: (v) => setState(() => v == true ? _have.add(i) : _have.remove(i)),
                    title: Text(
                      r.ingredients[i],
                      style: _have.contains(i)
                          ? TextStyle(decoration: TextDecoration.lineThrough, color: t.colorScheme.onSurfaceVariant)
                          : null,
                    ),
                  ),
                const SizedBox(height: 16),
                Text('Method', style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (var i = 0; i < r.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: t.colorScheme.primary,
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(color: t.colorScheme.onPrimary, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(r.steps[i], style: t.textTheme.bodyLarge),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (r.note.isNotEmpty)
                  Card(
                    color: t.colorScheme.secondaryContainer,
                    child: ListTile(leading: const Icon(Icons.lightbulb_outline), title: Text(r.note)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
