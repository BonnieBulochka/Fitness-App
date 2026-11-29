import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/food.dart';

/// Product template: brand, name, macros per 100 g, optional fibre, sugar and
/// vitamins/minerals. Used for manual entry and to correct scanned values.
/// Pops with the saved [FoodItem].
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.initial, this.note});

  final FoodItem? initial;
  final String? note;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _brand, _barcode, _kcal, _protein, _fat, _carbs, _fiber, _sugar;
  final List<(TextEditingController, TextEditingController)> _micros = [];
  late bool _shared;

  String _fmt(double? v) =>
      v == null || v == 0 ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  @override
  void initState() {
    super.initState();
    final f = widget.initial;
    _name = TextEditingController(text: f?.name ?? '');
    _brand = TextEditingController(text: f?.brand ?? '');
    _barcode = TextEditingController(text: f?.barcode ?? '');
    _kcal = TextEditingController(text: _fmt(f?.per100g.kcal));
    _protein = TextEditingController(text: _fmt(f?.per100g.protein));
    _fat = TextEditingController(text: _fmt(f?.per100g.fat));
    _carbs = TextEditingController(text: _fmt(f?.per100g.carbs));
    _fiber = TextEditingController(text: _fmt(f?.per100g.fiber));
    _sugar = TextEditingController(text: _fmt(f?.per100g.sugar));
    for (final m in (f?.micros ?? const <String, double>{}).entries) {
      _micros.add((TextEditingController(text: m.key), TextEditingController(text: _fmt(m.value))));
    }
    _shared = f?.shared ?? false;
  }

  double? _num(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  String? _required(String? v) =>
      v == null || double.tryParse(v.trim().replaceAll(',', '.')) == null ? 'Required' : null;

  void _save() {
    if (!_form.currentState!.validate()) return;
    final f = widget.initial;
    final p = _num(_protein)!, fat = _num(_fat)!, c = _num(_carbs)!;
    final item = FoodItem(
      id: f?.id ?? newId('food'),
      name: _name.text.trim(),
      brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(),
      barcode: _barcode.text.trim().isEmpty ? null : _barcode.text.trim(),
      source: f?.source == FoodSource.scanned ? FoodSource.scanned : FoodSource.user,
      shared: _shared,
      per100g: Macros(
        kcal: _num(_kcal) ?? (p * 4 + c * 4 + fat * 9),
        protein: p,
        fat: fat,
        carbs: c,
        fiber: _num(_fiber),
        sugar: _num(_sugar),
      ),
      micros: {
        for (final (k, v) in _micros)
          if (k.text.trim().isNotEmpty && _num(v) != null) k.text.trim(): _num(v)!,
      },
    );
    ref.read(foodLibraryProvider.notifier).upsert(item);
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    Widget numField(TextEditingController c, String label, {bool required = false, String suffix = 'g'}) =>
        TextFormField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: required ? label : '$label (optional)', suffixText: suffix),
          validator: required ? _required : null,
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial?.name.isNotEmpty == true ? 'Edit product' : 'New product'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.note != null)
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(padding: const EdgeInsets.all(12), child: Text(widget.note!)),
              ),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Product name'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _brand,
              decoration: const InputDecoration(labelText: 'Brand (optional)'),
            ),
            TextFormField(
              controller: _barcode,
              decoration: const InputDecoration(labelText: 'Barcode (optional)'),
            ),
            const SizedBox(height: 16),
            Text('Per 100 g / 100 ml', style: Theme.of(context).textTheme.titleMedium),
            numField(_kcal, 'Energy', suffix: 'kcal'),
            numField(_protein, 'Protein', required: true),
            numField(_carbs, 'Carbohydrates', required: true),
            numField(_sugar, 'of which sugars'),
            numField(_fat, 'Fat', required: true),
            numField(_fiber, 'Fibre'),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Vitamins & minerals (optional)', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      setState(() => _micros.add((TextEditingController(), TextEditingController()))),
                ),
              ],
            ),
            for (final (k, v) in _micros)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: k,
                      decoration: const InputDecoration(hintText: 'e.g. Vitamin C (mg)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: v,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(hintText: 'Amount'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: _shared,
              onChanged: (v) => setState(() => _shared = v),
              title: const Text('Share with the community library'),
              subtitle: const Text('Other users can find this product after review.'),
            ),
          ],
        ),
      ),
    );
  }
}
