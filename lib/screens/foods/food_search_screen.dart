import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/food.dart';
import '../../services/label_parser.dart';
import '../coach/ai_access.dart';
import '../../services/open_food_facts.dart';
import 'barcode_scan_screen.dart';
import 'label_scan_screen.dart';
import 'meal_scan_screen.dart';
import 'portion_dialog.dart';
import 'product_form_screen.dart';

/// Food library. With [logToMealId] set, choosing a food logs it to that meal
/// on the selected day.
class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({super.key, this.logToMealId, this.pickOnly = false});

  final String? logToMealId;

  /// Just pick a food and pop it (used by the meal scanner).
  final bool pickOnly;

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
      ..sort((a, b) {
        // Names starting with the query first ("kiwi" before "Kiwi juice drink").
        final sa = a.name.toLowerCase().startsWith(q) ? 0 : 1, sb = b.name.toLowerCase().startsWith(q) ? 0 : 1;
        return sa != sb ? sa - sb : a.name.compareTo(b.name);
      });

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
                if (widget.logToMealId != null)
                  ActionChip(
                    key: const Key('scanMeal'),
                    avatar: const Icon(Icons.auto_awesome),
                    label: const Text('Scan my plate (AI)'),
                    onPressed: _busy
                        ? null
                        : () async {
                            if (!await requireAi(context, ref, highlight: 'AI food scanning')) return;
                            if (!context.mounted) return;
                            final logged = await Navigator.of(context).push<bool>(
                              MaterialPageRoute(builder: (_) => MealScanScreen(mealId: widget.logToMealId!)),
                            );
                            if (logged == true && context.mounted) Navigator.of(context).pop();
                          },
                  ),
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
                    '${f.listMacros.kcal.round()} kcal · P ${_g(f.listMacros.protein)} · C ${_g(f.listMacros.carbs)} · F ${_g(f.listMacros.fat)} ${f.basisLabel}',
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
    if (widget.pickOnly) return Navigator.of(context).pop(food);
    final mealId = widget.logToMealId;
    if (mealId == null) {
      if (food.source != FoodSource.standard) await _openForm(food);
      return;
    }
    final portion = await askPortion(context, food);
    if (portion == null || !mounted) return;
    final (amount, unit) = portion;
    ref
        .read(diaryProvider.notifier)
        .log(day: ref.read(selectedDayProvider), mealId: mealId, food: food, amount: amount, unit: unit);
    Navigator.of(context).pop();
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
    final code = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const BarcodeScanScreen()));
    if (code == null || !mounted) return;

    final existing = ref.read(foodLibraryProvider.notifier).byBarcode(code);
    if (existing != null) return _choose(existing);

    setState(() => _busy = true);
    FoodItem? found;
    var offline = false;
    try {
      found = await OpenFoodFactsClient().lookup(code);
    } catch (_) {
      offline = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (found != null && found.per100g.kcal == 0 && found.per100g.kcalFromMacros == 0) {
      // The database knows the product but not its nutrition.
      final scan = await _askForLabel(
        found.displayName,
        'This product is known, but not its nutrition. Scan the nutrition information on the pack to add it?',
      );
      if (scan == true) {
        await _scanLabel(barcode: code, known: found);
      } else if (scan == false) {
        await _openForm(found);
      }
    } else if (found != null) {
      await _openForm(found, note: 'Found in Open Food Facts. Please check the values before saving.');
    } else {
      final scan = await _askForLabel(
        offline ? 'Could not look it up' : 'Product not found',
        '${offline ? 'The product database did not answer. ' : 'Barcode $code is not in the product database yet. '}'
        'Scan the nutrition information on the pack (table or plain text, any language)? '
        'The app remembers it, so next time the barcode is enough.',
      );
      if (scan == true) {
        await _scanLabel(barcode: code);
      } else if (scan == false) {
        await _openForm(FoodItem(id: newId('food'), name: '', barcode: code, per100g: Macros.zero));
      }
    }
  }

  Future<bool?> _askForLabel(String title, String text) => showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Enter manually')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Scan label')),
      ],
    ),
  );

  /// [known]: name and brand already found by barcode.
  Future<void> _scanLabel({String? barcode, FoodItem? known}) async {
    final parsed = await Navigator.of(context)
        .push<ParsedLabel>(MaterialPageRoute(builder: (_) => const LabelScanScreen()));
    if (parsed == null || !mounted) return;
    await _openForm(
      FoodItem(
        id: known?.id ?? newId('food'),
        name: known?.name ?? parsed.name ?? '',
        brand: known?.brand ?? parsed.brand,
        barcode: barcode,
        source: FoodSource.scanned,
        per100g: parsed.toMacros(),
      ),
      note: parsed.isEmpty
          ? 'Could not read the label. Please enter the values per 100 g.'
          : parsed.plausible
          ? 'Values read from the label (per 100 g). Check them and correct anything that looks wrong.'
          : 'Some values could not be read or do not add up. Please check and complete them.',
    );
  }
}

String _g(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
