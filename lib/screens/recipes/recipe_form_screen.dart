import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/progress.dart';

class RecipeFormScreen extends ConsumerStatefulWidget {
  const RecipeFormScreen({super.key, this.existing});
  final Recipe? existing;

  @override
  ConsumerState<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends ConsumerState<RecipeFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title, _servings, _ingredients, _steps, _kcal, _protein, _carbs, _fat;
  late RecipeVisibility _visibility;

  @override
  void initState() {
    super.initState();
    final r = widget.existing;
    String n(double? v) => v == null ? '' : v.round().toString();
    _title = TextEditingController(text: r?.title ?? '');
    _servings = TextEditingController(text: '${r?.servings ?? 1}');
    _ingredients = TextEditingController(text: r?.ingredients.join('\n') ?? '');
    _steps = TextEditingController(text: r?.steps.join('\n') ?? '');
    _kcal = TextEditingController(text: n(r?.kcal));
    _protein = TextEditingController(text: n(r?.protein));
    _carbs = TextEditingController(text: n(r?.carbs));
    _fat = TextEditingController(text: n(r?.fat));
    _visibility = r?.visibility ?? RecipeVisibility.private;
  }

  List<String> _lines(TextEditingController c) =>
      c.text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

  double _d(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  void _save() {
    if (!_form.currentState!.validate()) return;
    final account = ref.read(accountProvider);
    ref
        .read(recipesProvider.notifier)
        .upsert(
          Recipe(
            id: widget.existing?.id ?? newId('recipe'),
            title: _title.text.trim(),
            author: account.displayName ?? 'Me',
            servings: int.tryParse(_servings.text) ?? 1,
            ingredients: _lines(_ingredients),
            steps: _lines(_steps),
            kcal: _d(_kcal),
            protein: _d(_protein),
            carbs: _d(_carbs),
            fat: _d(_fat),
            visibility: _visibility,
            mine: true,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    Widget num(TextEditingController c, String label) => Expanded(
      child: TextFormField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New recipe' : 'Edit recipe'),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                ref.read(recipesProvider.notifier).remove(widget.existing!.id);
                Navigator.of(context).pop();
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _servings,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Servings'),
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
            const SizedBox(height: 8),
            Text('Per serving', style: Theme.of(context).textTheme.titleSmall),
            Row(children: [num(_kcal, 'kcal'), const SizedBox(width: 8), num(_protein, 'Protein g')]),
            Row(children: [num(_carbs, 'Carbs g'), const SizedBox(width: 8), num(_fat, 'Fat g')]),
            const SizedBox(height: 16),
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
                  enabled: ref.watch(accountProvider).isRegistered,
                ),
              ],
              selected: {_visibility},
              onSelectionChanged: (s) => setState(() => _visibility = s.first),
            ),
            const SizedBox(height: 8),
            Text(
              _visibility == RecipeVisibility.community
                  ? 'Shared recipes are visible to all users and can be reported.'
                  : ref.watch(accountProvider).isRegistered
                  ? 'Only you can see this recipe.'
                  : 'Only you can see this recipe. Create a free account to share recipes with the community.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
