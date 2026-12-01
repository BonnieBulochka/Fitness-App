import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/food.dart';

/// Product template: name, brand, nutrition per any basis (100 g, 100 ml,
/// 1 piece, 1 cup, 1 oz …), fibre, sugar and vitamins/minerals. Used for
/// manual entry and to correct scanned values. A scanned barcode is kept
/// but never typed. Pops with the saved [FoodItem].
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.initial, this.note});

  final FoodItem? initial;
  final String? note;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _brand, _basis, _pieceGrams, _kcal, _protein, _fat, _carbs, _fiber, _sugar;
  final List<(TextEditingController, TextEditingController)> _micros = [];
  late bool _shared;
  late FoodUnit _unit;

  String _fmt(double? v) =>
      v == null || v == 0 ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1));

  @override
  void initState() {
    super.initState();
    final f = widget.initial;
    _unit = f?.basisUnit ?? FoodUnit.g;
    final basisAmount = f?.basisAmount ?? 100;
    // Show the values on the basis they were entered in.
    final shown = f == null ? null : f.macrosFor(basisAmount, _unit) ?? f.listMacros;
    _name = TextEditingController(text: f?.name ?? '');
    _brand = TextEditingController(text: f?.brand ?? '');
    _basis = TextEditingController(text: _fmt(basisAmount));
    _pieceGrams = TextEditingController(text: _fmt(f?.pieceGrams));
    _kcal = TextEditingController(text: _fmt(shown?.kcal));
    _protein = TextEditingController(text: _fmt(shown?.protein));
    _fat = TextEditingController(text: _fmt(shown?.fat));
    _carbs = TextEditingController(text: _fmt(shown?.carbs));
    _fiber = TextEditingController(text: _fmt(shown?.fiber));
    _sugar = TextEditingController(text: _fmt(shown?.sugar));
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
    final amount = _num(_basis)!;
    final entered = Macros(
      kcal: _num(_kcal)!,
      protein: _num(_protein)!,
      fat: _num(_fat)!,
      carbs: _num(_carbs)!,
      fiber: _num(_fiber),
      sugar: _num(_sugar),
    );
    final count = _unit.kind == UnitKind.count;
    final pieceGrams = count ? _num(_pieceGrams) : null;
    final perPiece = count ? entered.scale(1 / amount) : null;
    // Normalise to per 100 g/ml whenever the weight is known.
    final grams = count ? (pieceGrams == null ? null : pieceGrams * amount) : amount * _unit.factor;
    final per100 = grams == null ? Macros.zero : entered.scale(100 / grams);
    final item = FoodItem(
      id: f?.id ?? newId('food'),
      name: _name.text.trim(),
      brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(),
      barcode: f?.barcode,
      source: f?.source == FoodSource.scanned ? FoodSource.scanned : FoodSource.user,
      shared: _shared,
      per100g: per100,
      perPiece: perPiece,
      pieceGrams: pieceGrams,
      liquid: _unit.kind == UnitKind.volume,
      basisAmount: amount,
      basisUnit: _unit,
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
    final t = Theme.of(context);
    Widget numField(TextEditingController c, String label, {bool required = false, String suffix = 'g', Key? key}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextFormField(
            key: key,
            controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: label, suffixText: suffix),
            validator: required ? _required : null,
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial?.name.isNotEmpty == true ? 'Edit product' : 'New product'),
        actions: [TextButton(key: const Key('saveProduct'), onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.note != null)
              Card(
                color: t.colorScheme.secondaryContainer,
                child: Padding(padding: const EdgeInsets.all(12), child: Text(widget.note!)),
              ),
            if (widget.initial?.barcode != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.qr_code_2, size: 18),
                    const SizedBox(width: 6),
                    Text('Barcode ${widget.initial!.barcode}', style: t.textTheme.bodySmall),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextFormField(
                key: const Key('productName'),
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Product name'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ),
            TextFormField(
              controller: _brand,
              decoration: const InputDecoration(labelText: 'Brand'),
            ),
            const SizedBox(height: 20),
            Text('Nutrition values per', style: t.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    key: const Key('basisAmount'),
                    controller: _basis,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount'),
                    validator: (v) => (double.tryParse((v ?? '').replaceAll(',', '.')) ?? 0) > 0 ? null : 'Required',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<FoodUnit>(
                    key: const Key('basisUnit'),
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: [
                      for (final u in FoodUnit.values)
                        DropdownMenuItem(
                          value: u,
                          child: Text(switch (u) {
                            FoodUnit.g => 'g (grams)',
                            FoodUnit.ml => 'ml (millilitres)',
                            FoodUnit.oz => 'oz (ounces)',
                            FoodUnit.lb => 'lb (pounds)',
                            FoodUnit.flOz => 'fl oz (fluid ounces)',
                            FoodUnit.cup => 'cup (US)',
                            FoodUnit.tbsp => 'tbsp (tablespoon)',
                            FoodUnit.tsp => 'tsp (teaspoon)',
                            FoodUnit.piece => 'piece',
                            FoodUnit.serving => 'serving',
                          }),
                        ),
                    ],
                    onChanged: (u) => setState(() {
                      if (u!.kind == UnitKind.count && _unit.kind != UnitKind.count) _basis.text = '1';
                      if (u.kind != UnitKind.count && _unit.kind == UnitKind.count) _basis.text = '100';
                      if ((u == FoodUnit.oz || u == FoodUnit.flOz || u == FoodUnit.cup) && _basis.text == '100') {
                        _basis.text = '1';
                      }
                      _unit = u;
                    }),
                  ),
                ),
              ],
            ),
            if (_unit.kind == UnitKind.count) ...[
              const SizedBox(height: 10),
              numField(_pieceGrams, 'Weight of one ${_unit.label}', key: const Key('pieceGrams')),
            ],
            const SizedBox(height: 10),
            numField(_kcal, 'Energy', required: true, suffix: 'kcal', key: const Key('kcal')),
            numField(_protein, 'Protein', required: true, key: const Key('protein')),
            numField(_carbs, 'Carbohydrates', required: true, key: const Key('carbs')),
            numField(_sugar, 'of which sugars'),
            numField(_fat, 'Fat', required: true, key: const Key('fat')),
            numField(_fiber, 'Fibre'),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Vitamins & minerals', style: t.textTheme.titleMedium),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => setState(() => _micros.add((TextEditingController(), TextEditingController()))),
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
