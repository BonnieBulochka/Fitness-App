import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../models/food.dart';
import '../../theme.dart';
import '../../widgets/macro_rings.dart';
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
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FoodSearchScreen())),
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
    final slotIds = slots.map((s) => s.id).toSet();
    // Food logged in a meal that was later removed still counts: show it.
    final orphans = entries.where((e) => !slotIds.contains(e.mealId)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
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
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                MacroRings(
                  key: ValueKey(day),
                  rings: [
                    RingValue('Calories', total.kcal, goals.kcal, 'kcal', AppColors.kcal),
                    RingValue('Protein', total.protein, goals.protein, 'g', AppColors.protein),
                    RingValue('Carbs', total.carbs, goals.carbs, 'g', AppColors.carbs),
                    RingValue('Fat', total.fat, goals.fat, 'g', AppColors.fat),
                  ],
                ),
                if ((total.fiber ?? 0) > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Fibre ${total.fiber!.toStringAsFixed(1)} g'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        for (final slot in slots)
          _MealCard(slot: slot, day: day, entries: entries.where((e) => e.mealId == slot.id).toList()),
        if (orphans.isNotEmpty)
          _MealCard(
            slot: const MealSlot(id: '_other', name: 'Other (removed meals)'),
            day: day,
            entries: orphans,
            editable: false,
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Add meal'),
          onPressed: () async {
            final name = await _askName(context, title: 'New meal', hint: 'e.g. Pre-workout snack');
            if (name != null) ref.read(mealSlotsProvider.notifier).upsert(MealSlot(id: newId('meal'), name: name));
          },
        ),
      ],
    );
  }
}

Future<String?> _askName(BuildContext context, {required String title, String hint = '', String initial = ''}) async {
  final controller = TextEditingController(text: initial);
  final name = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save')),
      ],
    ),
  );
  return name == null || name.isEmpty ? null : name;
}

enum _MealAction { rename, remove }

class _MealCard extends ConsumerWidget {
  const _MealCard({required this.slot, required this.day, required this.entries, this.editable = true});

  final MealSlot slot;
  final DateTime day;
  final List<DiaryEntry> entries;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final done = ref.watch(completedMealsProvider).contains(CompletedMealsNotifier.keyOf(day, slot.id));
    final sum = entries.fold(Macros.zero, (s, e) => s + e.macros);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: done ? BorderSide(color: t.colorScheme.secondary.withValues(alpha: 0.8), width: 1.5) : BorderSide.none,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(slot.name, style: t.textTheme.titleMedium)),
                          if (done) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check_circle, color: t.colorScheme.secondary, size: 20),
                            const SizedBox(width: 4),
                            Text('Completed', style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.secondary)),
                          ],
                        ],
                      ),
                      MacroChips(kcal: sum.kcal, protein: sum.protein, carbs: sum.carbs, fat: sum.fat),
                    ],
                  ),
                ),
                if (editable) ...[
                  IconButton(
                    key: Key('done_${slot.id}'),
                    tooltip: done ? 'Mark as not done' : 'Mark meal as done',
                    icon: Icon(done ? Icons.undo : Icons.check_circle_outline),
                    onPressed: () => ref.read(completedMealsProvider.notifier).toggle(day, slot.id),
                  ),
                  if (!done)
                    IconButton(
                      tooltip: 'Add food',
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () =>
                          Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => FoodSearchScreen(logToMealId: slot.id))),
                    ),
                  PopupMenuButton<_MealAction>(
                    tooltip: 'Meal options',
                    onSelected: (a) => _onAction(context, ref, a),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: _MealAction.rename, child: Text('Rename')),
                      PopupMenuItem(value: _MealAction.remove, child: Text('Remove meal')),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (!done)
            for (final e in entries)
              Dismissible(
                key: ValueKey(e.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  color: t.colorScheme.errorContainer,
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
          if (!done && entries.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Nothing logged yet', style: t.textTheme.bodySmall),
              ),
            ),
          if (!done && entries.isNotEmpty) const SizedBox(height: 4),
        ],
      ),
    );
  }

  Future<void> _onAction(BuildContext context, WidgetRef ref, _MealAction a) async {
    final meals = ref.read(mealSlotsProvider.notifier);
    switch (a) {
      case _MealAction.rename:
        final name = await _askName(context, title: 'Rename meal', initial: slot.name);
        if (name != null) meals.upsert(slot.rename(name));
      case _MealAction.remove:
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Remove ${slot.name}?'),
            content: const Text(
              'The meal disappears from your diary. Food already logged in it still counts towards your totals.',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
            ],
          ),
        );
        if (ok == true) meals.remove(slot.id);
    }
  }
}
