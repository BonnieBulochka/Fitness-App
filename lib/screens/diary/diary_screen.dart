import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../models/food.dart';
import '../../theme.dart';
import '../../widgets/macro_rings.dart';
import '../../widgets/requires_registration.dart';
import '../../services/achievements.dart';
import '../../services/health_service.dart';
import '../../services/health_sync.dart';
import '../foods/food_search_screen.dart';
import '../foods/portion_dialog.dart';

class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food diary'),
        actions: [
          // Food is added with the "+" of each meal.
          if (!ref.watch(accountProvider).hasDataConsent)
            IconButton(
              tooltip: 'Food library',
              icon: const Icon(Icons.menu_book_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FoodSearchScreen())),
            ),
          const ProfileButton(),
        ],
      ),
      body: const RequiresDataConsent(feature: 'the food diary', child: _DiaryBody()),
    );
  }
}

/// Asks which meal.
Future<String?> _pickMeal(BuildContext context, WidgetRef ref, {String title = 'Which meal?'}) {
  final slots = ref.read(mealSlotsProvider);
  return showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(title, style: Theme.of(ctx).textTheme.titleMedium)),
          for (final m in slots)
            ListTile(
              key: Key('pick_${m.id}'),
              leading: const Icon(Icons.restaurant),
              title: Text(m.name),
              onTap: () => Navigator.pop(ctx, m.id),
            ),
        ],
      ),
    ),
  );
}

void _paste(BuildContext context, WidgetRef ref, CopiedMeal copied, DateTime day, String mealId) {
  ref.read(diaryProvider.notifier).copyTo(copied.entries, [day], mealId: mealId);
  final meal = ref.read(mealSlotsProvider).where((m) => m.id == mealId).firstOrNull?.name ?? 'meal';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        '${copied.entries.length} item${copied.entries.length == 1 ? '' : 's'} pasted into $meal, '
        '${DateFormat.MMMEd().format(day)}',
      ),
    ),
  );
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
        _Trackers(day: day),
        if (ref.watch(mealClipboardProvider) case final copied?)
          Card(
            key: const Key('clipboardBanner'),
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(Icons.content_paste),
              title: Text('${copied.mealName} copied (${copied.entries.length} items)'),
              subtitle: Text('From ${DateFormat.MMMEd().format(copied.from)}. Go to any day and paste.'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    key: const Key('pasteButton'),
                    onPressed: () async {
                      final mealId = await _pickMeal(context, ref, title: 'Paste into which meal?');
                      if (mealId != null && context.mounted) _paste(context, ref, copied, day, mealId);
                    },
                    child: const Text('Paste'),
                  ),
                  IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close),
                    onPressed: () => ref.read(mealClipboardProvider.notifier).clear(),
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

enum _MealAction { copy, paste, copyDays, addBefore, addAfter, moveUp, moveDown, rename, remove }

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
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: _MealAction.copy, child: Text('Copy')),
                      if (ref.read(mealClipboardProvider) != null)
                        const PopupMenuItem(value: _MealAction.paste, child: Text('Paste here')),
                      const PopupMenuItem(value: _MealAction.copyDays, child: Text('Copy to other days')),
                      const PopupMenuDivider(),
                      const PopupMenuItem(value: _MealAction.addBefore, child: Text('Add a meal before')),
                      const PopupMenuItem(value: _MealAction.addAfter, child: Text('Add a meal after')),
                      const PopupMenuItem(value: _MealAction.moveUp, child: Text('Move up')),
                      const PopupMenuItem(value: _MealAction.moveDown, child: Text('Move down')),
                      const PopupMenuDivider(),
                      const PopupMenuItem(value: _MealAction.rename, child: Text('Rename')),
                      const PopupMenuItem(value: _MealAction.remove, child: Text('Remove meal')),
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
                  key: Key('entry_${e.id}'),
                  dense: true,
                  onTap: () => _editEntry(context, ref, e),
                  title: Text(e.foodName),
                  subtitle: Text(
                    '${e.quantityLabel} · P ${e.macros.protein.round()} · C ${e.macros.carbs.round()} · F ${e.macros.fat.round()}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${e.macros.kcal.round()} kcal'),
                      const SizedBox(width: 4),
                      Icon(Icons.edit_outlined, size: 16, color: t.colorScheme.onSurfaceVariant),
                    ],
                  ),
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

  /// Tap a logged food to change how much was eaten.
  Future<void> _editEntry(BuildContext context, WidgetRef ref, DiaryEntry e) async {
    final food = ref.read(foodLibraryProvider.notifier).byId(e.foodId);
    final shown =
        food ??
        FoodItem(id: e.foodId, name: e.foodName, per100g: e.grams > 0 ? e.macros.scale(100 / e.grams) : Macros.zero);
    final portion = await askPortion(context, shown, initial: food == null ? (e.grams, FoodUnit.g) : e.portion);
    if (portion == null || !context.mounted) return;
    final (amount, unit) = portion;
    final ok = ref.read(diaryProvider.notifier).updatePortion(e, amount, unit, food: food);
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('That unit does not work for this food')));
    }
  }

  Future<void> _onAction(BuildContext context, WidgetRef ref, _MealAction a) async {
    final meals = ref.read(mealSlotsProvider.notifier);
    switch (a) {
      case _MealAction.copy:
        if (entries.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nothing to copy yet')));
          return;
        }
        ref.read(mealClipboardProvider.notifier).copy(CopiedMeal(mealName: slot.name, from: day, entries: entries));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${slot.name} copied. Open any day and choose Paste.')));
      case _MealAction.paste:
        final copied = ref.read(mealClipboardProvider);
        if (copied != null) _paste(context, ref, copied, day, slot.id);
      case _MealAction.copyDays:
        if (entries.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nothing to copy yet')));
          return;
        }
        final days = await showDialog<List<DateTime>>(
          context: context,
          builder: (_) => _CopyDaysDialog(from: day, mealName: slot.name),
        );
        if (days == null || days.isEmpty || !context.mounted) return;
        ref.read(diaryProvider.notifier).copyTo(entries, days);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${slot.name} copied to ${days.length} day${days.length == 1 ? '' : 's'}')),
        );
      case _MealAction.addBefore || _MealAction.addAfter:
        final name = await _askName(
          context,
          title: a == _MealAction.addBefore ? 'New meal before ${slot.name}' : 'New meal after ${slot.name}',
          hint: 'e.g. Pre-workout snack',
        );
        if (name == null) break;
        final i = ref.read(mealSlotsProvider).indexWhere((m) => m.id == slot.id);
        meals.insertAt(a == _MealAction.addBefore ? i : i + 1, MealSlot(id: newId('meal'), name: name));
      case _MealAction.moveUp:
        meals.move(slot.id, -1);
      case _MealAction.moveDown:
        meals.move(slot.id, 1);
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

class _CopyDaysDialog extends StatefulWidget {
  const _CopyDaysDialog({required this.from, required this.mealName});
  final DateTime from;
  final String mealName;

  @override
  State<_CopyDaysDialog> createState() => _CopyDaysDialogState();
}

class _CopyDaysDialogState extends State<_CopyDaysDialog> {
  final _selected = <DateTime>{};

  @override
  Widget build(BuildContext context) {
    final next = [for (var i = 1; i <= 7; i++) widget.from.add(Duration(days: i))];
    return AlertDialog(
      title: Text('Copy ${widget.mealName} to…'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final d in {...next, ..._selected})
              CheckboxListTile(
                key: Key('copy_${dayKey(d)}'),
                dense: true,
                value: _selected.contains(d),
                title: Text(DateFormat.MMMEd().format(d)),
                onChanged: (v) => setState(() => v! ? _selected.add(d) : _selected.remove(d)),
              ),
            TextButton.icon(
              icon: const Icon(Icons.event),
              label: const Text('Other date'),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: widget.from,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d != null) setState(() => _selected.add(dateOnly(d)));
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          key: const Key('copyConfirm'),
          onPressed: _selected.isEmpty ? null : () => Navigator.pop(context, _selected.toList()..sort()),
          child: const Text('Copy'),
        ),
      ],
    );
  }
}

/// Water and steps for the day, with goals.
class _Trackers extends ConsumerStatefulWidget {
  const _Trackers({required this.day});
  final DateTime day;

  @override
  ConsumerState<_Trackers> createState() => _TrackersState();
}

class _TrackersState extends ConsumerState<_Trackers> {
  @override
  void initState() {
    super.initState();
    _syncSteps(silent: true);
  }

  @override
  void didUpdateWidget(_Trackers old) {
    super.didUpdateWidget(old);
    if (old.day != widget.day) _syncSteps(silent: true);
  }

  Future<void> _syncSteps({bool silent = false}) async {
    try {
      if (!silent && !await ref.read(healthSyncProvider.notifier).connect()) {
        throw Exception('Permission not granted');
      }
      final steps = await HealthService.instance.stepsOn(widget.day);
      final notifier = ref.read(stepsProvider.notifier);
      if (steps > notifier.of(widget.day)) notifier.set(widget.day, steps);
      if (mounted) await celebrateGoals(context, ref);
    } catch (e) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not read steps: $e')));
      }
    }
  }

  Future<void> _editWater() async {
    final notifier = ref.read(waterProvider.notifier);
    final before = notifier.of(widget.day);
    final total = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _WaterSheet(current: before),
    );
    if (total == null || total == before || !mounted) return;
    notifier.set(widget.day, total);
    if (total > before) await celebrateGoals(context, ref);
  }

  Future<void> _editSteps() async {
    final notifier = ref.read(stepsProvider.notifier);
    final c = TextEditingController(text: '${notifier.of(widget.day)}');
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Steps'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.tonalIcon(
              icon: const Icon(Icons.watch),
              label: const Text('Sync from Apple Health / Health Connect'),
              onPressed: () => Navigator.pop(ctx, 'sync'),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('stepsInput'),
              controller: c,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Or enter steps'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('Save')),
        ],
      ),
    );
    if (r == 'sync') return _syncSteps();
    if (r == 'save') {
      notifier.set(widget.day, int.tryParse(c.text) ?? 0);
      if (mounted) await celebrateGoals(context, ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final goals = ref.watch(activityGoalsProvider);
    ref.watch(waterProvider);
    ref.watch(stepsProvider);
    final water = ref.read(waterProvider.notifier).of(widget.day);
    final steps = ref.read(stepsProvider.notifier).of(widget.day);

    Widget tile({
      required Key key,
      required IconData icon,
      required Color color,
      required String value,
      required String goal,
      required double ratio,
      required List<Widget> actions,
      VoidCallback? onTap,
    }) => Expanded(
      child: Card(
        key: key,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: color, size: 20),
                    const Spacer(),
                    if (ratio >= 1) Icon(Icons.verified, color: color, size: 18),
                    ...actions,
                  ],
                ),
                Text(value, style: t.textTheme.titleLarge),
                Text(goal, style: t.textTheme.labelSmall),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0, 1).toDouble(),
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.18),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Widget small(IconData i, String tip, VoidCallback onTap, Key key) => SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        key: key,
        padding: EdgeInsets.zero,
        iconSize: 20,
        tooltip: tip,
        icon: Icon(i),
        onPressed: onTap,
      ),
    );

    return Row(
      children: [
        tile(
          key: const Key('waterCard'),
          icon: Icons.water_drop,
          color: AppColors.blue,
          value: '${(water / 1000).toStringAsFixed(2)} L',
          goal: 'of ${(goals.waterMl / 1000).toStringAsFixed(1)} L water',
          ratio: goals.waterMl == 0 ? 0 : water / goals.waterMl,
          onTap: _editWater,
          actions: [small(Icons.add, 'Add water', _editWater, const Key('waterPlus'))],
        ),
        const SizedBox(width: 8),
        tile(
          key: const Key('stepsCard'),
          icon: Icons.directions_walk,
          color: AppColors.lime,
          value: NumberFormat.decimalPattern().format(steps),
          goal: 'of ${NumberFormat.decimalPattern().format(goals.steps)} steps',
          ratio: goals.steps == 0 ? 0 : steps / goals.steps,
          onTap: _editSteps,
          actions: [small(Icons.sync, 'Sync steps', _syncSteps, const Key('stepsSync'))],
        ),
      ],
    );
  }
}

/// Water for the day: type the total directly, or tap a quick amount to add
/// it. Pops the new total in ml.
class _WaterSheet extends StatefulWidget {
  const _WaterSheet({required this.current});
  final int current;

  @override
  State<_WaterSheet> createState() => _WaterSheetState();
}

class _WaterSheetState extends State<_WaterSheet> {
  late final _ml = TextEditingController(text: '${widget.current}');
  static const _presets = [100, 200, 250, 330, 500, 750, 1000];

  int? get _value => int.tryParse(_ml.text.trim());

  @override
  void dispose() {
    _ml.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final v = _value;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Water today', style: t.textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            key: const Key('waterTotal'),
            controller: _ml,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: t.textTheme.headlineSmall,
            decoration: const InputDecoration(labelText: 'Total drunk today', suffixText: 'ml'),
            onTap: () => _ml.selection = TextSelection(baseOffset: 0, extentOffset: _ml.text.length),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => v == null || v < 0 ? null : Navigator.pop(context, v),
          ),
          const SizedBox(height: 12),
          Text('Or add a glass', style: t.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in _presets)
                ActionChip(
                  key: Key('water_$p'),
                  avatar: const Icon(Icons.water_drop, size: 16),
                  label: Text(p >= 1000 ? '+${p / 1000} L' : '+$p ml'),
                  onPressed: () => Navigator.pop(context, widget.current + p),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('waterSave'),
            onPressed: v == null || v < 0 ? null : () => Navigator.pop(context, v),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
