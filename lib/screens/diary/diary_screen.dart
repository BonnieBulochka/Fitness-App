import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../models/food.dart';
import '../../widgets/macro_bar.dart';
import '../../widgets/requires_registration.dart';
import '../foods/food_search_screen.dart';

class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food diary'),
        actions: [
          IconButton(
            tooltip: 'Food library',
            icon: const Icon(Icons.local_grocery_store_outlined),
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FoodSearchScreen())),
          ),
          const ProfileButton(),
        ],
      ),
      body: const RequiresRegistration(feature: 'the food diary', child: _DiaryBody()),
    );
  }
}

class _DiaryBody extends ConsumerWidget {
  const _DiaryBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(selectedDayProvider);
    final slots = ref.watch(mealSlotsProvider);
    final goals = ref.watch(goalsProvider);
    final entries = ref.watch(diaryProvider).where((e) => e.date == day).toList();
    final total = entries.fold(Macros.zero, (s, e) => s + e.macros);
    final dayNotifier = ref.read(selectedDayProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => dayNotifier.set(day.subtract(const Duration(days: 1))),
            ),
            Expanded(
              child: Text(
                DateUtils.isSameDay(day, DateTime.now()) ? 'Today' : DateFormat.yMMMEd().format(day),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => dayNotifier.set(day.add(const Duration(days: 1))),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                MacroBar(label: 'Calories', value: total.kcal, goal: goals.kcal, unit: 'kcal'),
                MacroBar(label: 'Protein', value: total.protein, goal: goals.protein),
                MacroBar(label: 'Carbs', value: total.carbs, goal: goals.carbs),
                MacroBar(label: 'Fat', value: total.fat, goal: goals.fat),
                if ((total.fiber ?? 0) > 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Fibre ${total.fiber!.toStringAsFixed(1)} g'),
                  ),
              ],
            ),
          ),
        ),
        for (final slot in slots)
          _MealCard(slot: slot, entries: entries.where((e) => e.mealId == slot.id).toList()),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Add custom meal'),
          onPressed: () => _addMeal(context, ref),
        ),
      ],
    );
  }

  Future<void> _addMeal(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New meal'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Pre-workout snack'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      ref.read(mealSlotsProvider.notifier).upsert(MealSlot(id: newId('meal'), name: name));
    }
  }
}

class _MealCard extends ConsumerWidget {
  const _MealCard({required this.slot, required this.entries});

  final MealSlot slot;
  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kcal = entries.fold<double>(0, (s, e) => s + e.macros.kcal);
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text(slot.name, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text('${kcal.round()} kcal'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!slot.isDefault)
                  IconButton(
                    tooltip: 'Remove meal',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref.read(mealSlotsProvider.notifier).remove(slot.id),
                  ),
                IconButton(
                  tooltip: 'Add food',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => FoodSearchScreen(logToMealId: slot.id))),
                ),
              ],
            ),
          ),
          for (final e in entries)
            Dismissible(
              key: ValueKey(e.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 16),
                color: Theme.of(context).colorScheme.errorContainer,
                child: const Icon(Icons.delete),
              ),
              onDismissed: (_) => ref.read(diaryProvider.notifier).remove(e.id),
              child: ListTile(
                dense: true,
                title: Text(e.foodName),
                subtitle: Text(
                  '${e.grams.round()} g · P ${e.macros.protein.round()} · C ${e.macros.carbs.round()} · F ${e.macros.fat.round()}',
                ),
                trailing: Text('${e.macros.kcal.round()} kcal'),
              ),
            ),
        ],
      ),
    );
  }
}
