import 'package:fitness_app/backend/sync_controller.dart';
import 'package:fitness_app/data/cookbook_recipes.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/models/progress.dart';
import 'package:fitness_app/screens/recipes/recipe_cover.dart';
import 'package:fitness_app/screens/recipes/recipes_screen.dart';
import 'package:fitness_app/services/community_recipes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show FakeBackend;

Recipe _mine(String id, {RecipeVisibility visibility = RecipeVisibility.private}) => Recipe(
  id: id,
  title: 'Soup $id',
  author: 'Kate',
  servings: 2,
  ingredients: const ['water'],
  steps: const ['boil'],
  kcal: 100,
  protein: 5,
  fat: 1,
  carbs: 10,
  mine: true,
  visibility: visibility,
  category: 'Lunch',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, FakeBackend)> container() async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    final backend = FakeBackend();
    final c = ProviderContainer(
      overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(backend)],
    );
    addTearDown(c.dispose);
    return (c, backend);
  }

  group('cookbook recipes', () {
    test('all ten are featured, complete and point at a picture', () async {
      final (c, _) = await container();
      final featured = c.read(recipesProvider).where((r) => r.official).toList();
      for (final r in cookbookRecipes) {
        expect(featured.map((f) => f.id), contains(r.id));
        expect(r.ingredients, isNotEmpty, reason: r.id);
        expect(r.steps, isNotEmpty, reason: r.id);
        expect(r.image, 'assets/recipes/${r.id}.jpg');
        expect(recipeCategories, contains(r.category));
        // Calories add up from the macros (within 15%).
        final fromMacros = r.protein * 4 + r.carbs * 4 + r.fat * 9;
        expect((fromMacros - r.kcal).abs() / r.kcal, lessThan(0.15), reason: r.id);
      }
      expect(cookbookRecipes.length, 10);
    });

    test('recipe JSON keeps category, time, picture and tip', () {
      final r = cookbookRecipes.first;
      final back = Recipe.fromJson(r.toJson());
      expect((back.category, back.minutes, back.image, back.note), (r.category, r.minutes, r.image, r.note));
    });
  });

  group('community sharing', () {
    test('sharing publishes the recipe and keeps the local copy shared', () async {
      final (c, backend) = await container();
      await c.read(communityRecipesProvider.future);
      await c.read(communityRecipesProvider.notifier).share(_mine('r1'));
      expect(backend.shared.keys, ['r1']);
      expect(c.read(recipesProvider).firstWhere((r) => r.id == 'r1').visibility, RecipeVisibility.community);
      expect(c.read(communityRecipesProvider).value!.map((r) => r.id), ['r1']);
    });

    test('stop sharing takes it off the server but keeps it privately', () async {
      final (c, backend) = await container();
      await c.read(communityRecipesProvider.future);
      final n = c.read(communityRecipesProvider.notifier);
      await n.share(_mine('r2'));
      await n.unshare(_mine('r2', visibility: RecipeVisibility.community));
      expect(backend.shared, isEmpty);
      expect(c.read(recipesProvider).firstWhere((r) => r.id == 'r2').visibility, RecipeVisibility.private);
    });

    test('sharing offline queues the recipe and publishes it on the next try', () async {
      final (c, backend) = await container();
      await c.read(communityRecipesProvider.future);
      final n = c.read(communityRecipesProvider.notifier);
      backend.offline = true;
      expect(await n.share(_mine('r3')), isFalse);
      expect(backend.shared, isEmpty);
      // Shown as shared on this phone, waiting to be published.
      expect(c.read(recipesProvider).firstWhere((r) => r.id == 'r3').visibility, RecipeVisibility.community);
      expect(c.read(localStoreProvider).readObject(CommunityRecipesNotifier.pendingKey), {
        'ids': ['r3'],
      });
      await n.publishPending();
      expect(backend.shared, isEmpty);

      backend.offline = false;
      await n.publishPending();
      expect(backend.shared.keys, ['r3']);
      expect(c.read(localStoreProvider).readObject(CommunityRecipesNotifier.pendingKey), isNull);
    });

    test('stop sharing a queued recipe just drops it from the queue', () async {
      final (c, backend) = await container();
      await c.read(communityRecipesProvider.future);
      final n = c.read(communityRecipesProvider.notifier);
      backend.offline = true;
      await n.share(_mine('r4'));
      await n.unshare(_mine('r4', visibility: RecipeVisibility.community));
      backend.offline = false;
      await n.publishPending();
      expect(backend.shared, isEmpty);
      expect(c.read(recipesProvider).firstWhere((r) => r.id == 'r4').visibility, RecipeVisibility.private);
    });

    test('reporting reaches the server', () async {
      final (c, backend) = await container();
      await c.read(communityRecipesProvider.notifier).report(_mine('x'), 'spam');
      expect(backend.reports, ['x']);
    });
  });

  testWidgets('recipe tab shows picture cards; community lists other users\' recipes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    final backend = FakeBackend()
      ..shared['other'] = Recipe(
        id: 'other',
        title: 'Borscht from Anna',
        author: 'Anna',
        servings: 4,
        ingredients: const ['beetroot'],
        steps: const ['cook'],
        kcal: 150,
        protein: 6,
        fat: 4,
        carbs: 20,
        visibility: RecipeVisibility.community,
        authorId: 'anna-id',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStoreProvider.overrideWithValue(store), backendProvider.overrideWithValue(backend)],
        child: const MaterialApp(home: Scaffold(body: RecipesTab())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recipe_rec_medovik')), findsOneWidget);
    // No picture bundled in tests → the coloured cover.
    expect(find.byKey(const Key('recipeCoverFallback')), findsWidgets);

    await tester.tap(find.byKey(const Key('recipes_community')));
    await tester.pumpAndSettle();
    expect(find.text('Borscht from Anna'), findsOneWidget);
    // The cookbook is shared with everyone too, after other users' recipes.
    final grid = find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable));
    await tester.scrollUntilVisible(find.byKey(const Key('recipe_rec_medovik')), 300, scrollable: grid);
    expect(find.byKey(const Key('recipe_rec_medovik')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Borscht from Anna'), -300, scrollable: grid);

    await tester.tap(find.text('Borscht from Anna'));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.byKey(const Key('reportRecipe')), findsOneWidget);
    expect(find.byKey(const Key('editRecipe')), findsNothing);

    // Blocking the author hides all their recipes and reports this one.
    await tester.tap(find.byKey(const Key('blockAuthor')));
    await tester.pumpAndSettle();
    expect(find.text('Block Anna?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmBlock')));
    await tester.pumpAndSettle();
    expect(find.text('Anna is blocked.'), findsOneWidget);
    expect(find.text('Borscht from Anna'), findsNothing);
    expect(backend.reports, ['other']);
    expect(store.readObject(BlockedAuthorsNotifier.key), {
      'authors': {'anna-id': 'Anna'},
    });
  });
}
