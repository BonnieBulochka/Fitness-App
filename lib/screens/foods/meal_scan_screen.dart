import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/providers.dart';
import '../../models/food.dart';
import '../../services/meal_recognition.dart';
import '../../widgets/macro_rings.dart';
import 'food_search_screen.dart';

final mealRecognizerProvider = Provider<MealRecognizer>((ref) => MockMealRecognizer());

class _Item {
  _Item(this.food, double grams, this.confidence) : grams = TextEditingController(text: '${grams.round()}');
  final FoodItem food;
  final TextEditingController grams;
  final double confidence;
}

/// Photo of a plate → AI recognises foods and portions → user corrects →
/// everything is logged to the meal in one go.
class MealScanScreen extends ConsumerStatefulWidget {
  const MealScanScreen({super.key, required this.mealId});
  final String mealId;

  @override
  ConsumerState<MealScanScreen> createState() => _MealScanScreenState();
}

class _MealScanScreenState extends ConsumerState<MealScanScreen> {
  String? _photo;
  bool _analysing = false;
  List<_Item>? _items;

  Future<void> _take(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (picked == null) return;
    setState(() {
      _photo = picked.path;
      _analysing = true;
      _items = null;
    });
    final found = await ref.read(mealRecognizerProvider).recognise(picked.path, ref.read(foodLibraryProvider));
    if (!mounted) return;
    setState(() {
      _analysing = false;
      _items = [for (final d in found) _Item(d.food, d.grams, d.confidence)];
    });
  }

  Macros get _total => (_items ?? const []).fold(Macros.zero, (s, i) {
    final g = double.tryParse(i.grams.text.replaceAll(',', '.')) ?? 0;
    return s + (i.food.macrosFor(g, FoodUnit.g) ?? Macros.zero);
  });

  Future<void> _addItem() async {
    // Reuse the library to pick a missing item; it returns via a temporary meal id.
    final food = await Navigator.of(context)
        .push<FoodItem>(MaterialPageRoute(builder: (_) => const FoodSearchScreen(pickOnly: true)));
    if (food != null) setState(() => _items!.add(_Item(food, food.pieceGrams ?? 100, 1)));
  }

  void _log() {
    final day = ref.read(selectedDayProvider);
    final diary = ref.read(diaryProvider.notifier);
    var n = 0;
    for (final i in _items!) {
      final g = double.tryParse(i.grams.text.replaceAll(',', '.')) ?? 0;
      if (g <= 0) continue;
      if (diary.log(day: day, mealId: widget.mealId, food: i.food, grams: g)) n++;
    }
    final meal = ref.read(mealSlotsProvider).where((m) => m.id == widget.mealId).firstOrNull?.name ?? 'meal';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$n item${n == 1 ? '' : 's'} logged to $meal')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a meal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_photo == null) ...[
            const SizedBox(height: 24),
            Icon(Icons.auto_awesome, size: 64, color: t.colorScheme.primary),
            const SizedBox(height: 12),
            Text('Snap your plate', textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'The AI recognises the foods and estimates the portions. You check and correct before anything is logged.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.photo_camera),
              label: const Text('Take a photo'),
              onPressed: () => _take(ImageSource.camera),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose from library'),
              onPressed: () => _take(ImageSource.gallery),
            ),
          ] else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.file(
                  File(_photo!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black26),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_analysing)
              Column(
                children: [
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Text('Analysing your meal…', style: t.textTheme.titleMedium),
                  const Text('Recognising foods and estimating portions'),
                ],
              )
            else if (items != null) ...[
              Row(
                children: [
                  Expanded(child: Text('Found on your plate', style: t.textTheme.titleMedium)),
                  TextButton.icon(onPressed: _addItem, icon: const Icon(Icons.add), label: const Text('Add')),
                ],
              ),
              for (final i in items)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(i.food.displayName, style: t.textTheme.titleSmall),
                              Text(
                                i.confidence >= 0.75 ? 'Confident' : 'Please check – not sure',
                                style: t.textTheme.labelSmall?.copyWith(
                                  color: i.confidence >= 0.75 ? t.colorScheme.secondary : t.colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: TextField(
                            controller: i.grams,
                            textAlign: TextAlign.center,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(suffixText: 'g', isDense: true),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => items.remove(i))),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text('Total', style: t.textTheme.labelLarge),
              MacroChips(kcal: _total.kcal, protein: _total.protein, carbs: _total.carbs, fat: _total.fat),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.check),
                label: const Text('Log this meal'),
                onPressed: items.isEmpty ? null : _log,
              ),
              TextButton(onPressed: () => _take(ImageSource.camera), child: const Text('Retake photo')),
              Text(
                'Demo: recognition is simulated until the AI backend is connected.',
                textAlign: TextAlign.center,
                style: t.textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
