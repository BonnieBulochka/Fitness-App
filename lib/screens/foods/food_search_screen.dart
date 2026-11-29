import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/providers.dart';
import '../../models/food.dart';
import '../../services/label_scanner.dart';
import '../../services/open_food_facts.dart';
import 'barcode_scan_screen.dart';
import 'product_form_screen.dart';

/// Food library. With [logToMealId] set, choosing a food logs it to that meal
/// on the selected day.
class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({super.key, this.logToMealId});

  final String? logToMealId;

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  String _query = '';
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final foods = ref.watch(foodLibraryProvider);
    final q = _query.toLowerCase();
    final results = foods.where((f) => q.isEmpty || f.displayName.toLowerCase().contains(q)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: Text(widget.logToMealId == null ? 'Food library' : 'Add food')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search foods and products',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan barcode'),
                  onPressed: _busy ? null : _scanBarcode,
                ),
                ActionChip(
                  avatar: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Scan label'),
                  onPressed: _busy ? null : () => _scanLabel(),
                ),
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: const Text('New product'),
                  onPressed: _busy ? null : () => _openForm(null),
                ),
              ],
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (_, i) {
                final f = results[i];
                return ListTile(
                  title: Text(f.displayName),
                  subtitle: Text(
                    '${f.per100g.kcal.round()} kcal · P ${f.per100g.protein} · C ${f.per100g.carbs} · F ${f.per100g.fat} per 100 g',
                  ),
                  trailing: f.source == FoodSource.standard
                      ? null
                      : Icon(f.shared ? Icons.public : Icons.person_outline, size: 18),
                  onTap: () => _choose(f),
                  onLongPress: f.source == FoodSource.standard ? null : () => _openForm(f),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _choose(FoodItem food) async {
    final mealId = widget.logToMealId;
    if (mealId == null) {
      if (food.source != FoodSource.standard) await _openForm(food);
      return;
    }
    final grams = await _askPortion(food);
    if (grams == null || !mounted) return;
    ref
        .read(diaryProvider.notifier)
        .log(day: ref.read(selectedDayProvider), mealId: mealId, food: food, grams: grams);
    Navigator.of(context).pop();
  }

  Future<double?> _askPortion(FoodItem food) {
    final controller = TextEditingController(text: '100');
    return showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(food.displayName),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount', suffixText: 'g'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(controller.text.replaceAll(',', '.'))),
            child: const Text('Log'),
          ),
        ],
      ),
    );
  }

  /// Opens the product form; when a product is saved and we are logging, log it.
  Future<void> _openForm(FoodItem? initial, {String? note}) async {
    final saved = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(initial: initial, note: note),
      ),
    );
    if (saved != null && widget.logToMealId != null && mounted) await _choose(saved);
  }

  Future<void> _scanBarcode() async {
    final code = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const BarcodeScanScreen()));
    if (code == null || !mounted) return;

    final existing = ref.read(foodLibraryProvider.notifier).byBarcode(code);
    if (existing != null) return _choose(existing);

    setState(() => _busy = true);
    FoodItem? found;
    try {
      found = await OpenFoodFactsClient().lookup(code);
    } catch (_) {
      found = null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (found != null) {
      await _openForm(found, note: 'Found in Open Food Facts. Please check the values before saving.');
    } else {
      final scan = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Product not found'),
          content: const Text('Take a photo of the nutrition table to add it?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Enter manually')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Scan label')),
          ],
        ),
      );
      if (scan == true) {
        await _scanLabel(barcode: code);
      } else if (scan == false) {
        await _openForm(FoodItem(id: newId('food'), name: '', barcode: code, per100g: Macros.zero));
      }
    }
  }

  Future<void> _scanLabel({String? barcode}) async {
    final photo = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 2000);
    if (photo == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final parsed = await LabelScanner().scanImage(photo.path);
      if (!mounted) return;
      await _openForm(
        FoodItem(
          id: newId('food'),
          name: '',
          barcode: barcode,
          source: FoodSource.scanned,
          per100g: parsed.toMacros(),
        ),
        note: parsed.isEmpty
            ? 'Could not read the label. Please enter the values per 100 g.'
            : 'Values read from the label. Please check and correct them before saving.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
