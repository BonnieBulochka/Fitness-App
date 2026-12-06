import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../backend/backend.dart';
import '../../data/providers.dart';
import '../../models/progress.dart';
import '../../services/community_recipes.dart';
import 'recipe_cover.dart';

class RecipeFormScreen extends ConsumerStatefulWidget {
  const RecipeFormScreen({super.key, this.existing});
  final Recipe? existing;

  @override
  ConsumerState<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends ConsumerState<RecipeFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _servings, _minutes, _ingredients, _steps, _note;
  late final TextEditingController _kcal, _protein, _carbs, _fat;
  late RecipeVisibility _visibility;
  late String _category;
  String? _image;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    String n(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.round().toString() : v.toString());
    _title = TextEditingController(text: r?.title ?? '');
    _servings = TextEditingController(text: '${r?.servings ?? 1}');
    _minutes = TextEditingController(text: r?.minutes?.toString() ?? '');
    _ingredients = TextEditingController(text: r?.ingredients.join('\n') ?? '');
    _steps = TextEditingController(text: r?.steps.join('\n') ?? '');
    _note = TextEditingController(text: r?.note ?? '');
    _kcal = TextEditingController(text: n(r?.kcal));
    _protein = TextEditingController(text: n(r?.protein));
    _carbs = TextEditingController(text: n(r?.carbs));
    _fat = TextEditingController(text: n(r?.fat));
    _visibility = r?.visibility ?? RecipeVisibility.private;
    _category = recipeCategories.contains(r?.category) ? r!.category : 'Other';
    _image = r?.image;
  }

  List<String> _lines(TextEditingController c) =>
      c.text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

  double _d(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from library'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final dest = '${dir.path}/recipe_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(dest);
    setState(() => _image = dest);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final account = ref.read(accountProvider);
    final before = widget.existing;
    final recipe = Recipe(
      id: before?.id ?? newId('recipe'),
      title: _title.text.trim(),
      author: before?.author ?? account.displayName ?? 'Me',
      servings: int.tryParse(_servings.text) ?? 1,
      ingredients: _lines(_ingredients),
      steps: _lines(_steps),
      kcal: _d(_kcal),
      protein: _d(_protein),
      carbs: _d(_carbs),
      fat: _d(_fat),
      visibility: _visibility,
      mine: true,
      category: _category,
      minutes: int.tryParse(_minutes.text),
      image: _image,
      note: _note.text.trim(),
    );
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final community = ref.read(communityRecipesProvider.notifier);
      if (_visibility == RecipeVisibility.community) {
        await community.share(recipe);
        messenger.showSnackBar(const SnackBar(content: Text('Shared with the community')));
      } else {
        if (before?.visibility == RecipeVisibility.community) await community.unshare(recipe);
        ref.read(recipesProvider.notifier).upsert(recipe);
      }
      navigator.pop();
    } on BackendException catch (e) {
      // Keep the recipe on the phone even if sharing failed.
      ref
          .read(recipesProvider.notifier)
          .upsert(recipe.copyWith(visibility: before?.visibility ?? RecipeVisibility.private));
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Saved on your phone, but sharing failed: ${e.message}')));
    } catch (e) {
      ref
          .read(recipesProvider.notifier)
          .upsert(recipe.copyWith(visibility: before?.visibility ?? RecipeVisibility.private));
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Saved on your phone, but sharing failed: $e')));
    }
  }

  Future<void> _delete() async {
    final r = widget.existing!;
    final navigator = Navigator.of(context);
    if (r.visibility == RecipeVisibility.community) {
      try {
        await ref.read(communityRecipesProvider.notifier).unshare(r);
      } catch (_) {}
    }
    ref.read(recipesProvider.notifier).remove(r.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final registered = ref.watch(accountProvider).isRegistered;
    Widget num(TextEditingController c, String label) => Expanded(
      child: TextFormField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
    final preview = Recipe(
      id: widget.existing?.id ?? 'new',
      title: '',
      author: '',
      servings: 1,
      ingredients: const [],
      steps: const [],
      kcal: 0,
      protein: 0,
      carbs: 0,
      fat: 0,
      category: _category,
      image: _image,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New recipe' : 'Edit recipe'),
        actions: [
          if (widget.existing != null)
            IconButton(key: const Key('deleteRecipe'), icon: const Icon(Icons.delete_outline), onPressed: _delete),
          TextButton(
            key: const Key('saveRecipe'),
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RecipeCover(recipe: preview, big: true),
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: FilledButton.tonalIcon(
                            key: const Key('recipePhoto'),
                            onPressed: _pickPhoto,
                            icon: const Icon(Icons.add_a_photo_outlined),
                            label: Text(_image == null ? 'Add a photo of the dish' : 'Change photo'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextFormField(
                  key: const Key('recipeTitle'),
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in recipeCategories)
                      DropdownMenuItem(
                        value: c,
                        child: Row(
                          children: [
                            CategoryGlyph(c, color: t.colorScheme.primary),
                            const SizedBox(width: 10),
                            Text(c),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _category = v ?? 'Other'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _servings,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Servings'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _minutes,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Time (min)'),
                      ),
                    ),
                  ],
                ),
                TextFormField(
                  controller: _ingredients,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Ingredients (one per line)'),
                ),
                TextFormField(
                  controller: _steps,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Method (one step per line)'),
                ),
                TextFormField(
                  controller: _note,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Tip (optional)'),
                ),
                Text('Nutrition per serving', style: t.textTheme.titleSmall),
                Row(children: [num(_kcal, 'kcal'), const SizedBox(width: 8), num(_protein, 'Protein g')]),
                Row(children: [num(_carbs, 'Carbs g'), const SizedBox(width: 8), num(_fat, 'Fat g')]),
                SegmentedButton<RecipeVisibility>(
                  segments: [
                    const ButtonSegment(
                      value: RecipeVisibility.private,
                      icon: Icon(Icons.lock_outline),
                      label: Text('Only me'),
                    ),
                    ButtonSegment(
                      value: RecipeVisibility.community,
                      icon: const Icon(Icons.public),
                      label: const Text('Community'),
                      // Sharing with others needs an account.
                      enabled: registered,
                    ),
                  ],
                  selected: {_visibility},
                  onSelectionChanged: (s) => setState(() => _visibility = s.first),
                ),
                Text(
                  _visibility == RecipeVisibility.community
                      ? 'Shared recipes, with their photo and your display name, are visible to everyone using the app '
                            'and can be reported. You can stop sharing at any time.'
                      : registered
                      ? 'Only you can see this recipe.'
                      : 'Only you can see this recipe. Create a free account to share recipes with the community.',
                  style: t.textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
