import 'package:material_ui/material_ui.dart';

import '../../models/food.dart';
import '../../widgets/macro_rings.dart';

/// Asks how much of [food] was eaten, in any unit the food supports, and
/// previews the kcal and macros for that amount live. Pops (amount, unit).
/// With [initial], edits an already logged portion.
Future<(double, FoodUnit)?> askPortion(BuildContext context, FoodItem food, {(double, FoodUnit)? initial}) =>
    showDialog<(double, FoodUnit)>(
      context: context,
      builder: (_) => _PortionDialog(food: food, initial: initial),
    );

class _PortionDialog extends StatefulWidget {
  const _PortionDialog({required this.food, this.initial});
  final FoodItem food;
  final (double, FoodUnit)? initial;

  @override
  State<_PortionDialog> createState() => _PortionDialogState();
}

class _PortionDialogState extends State<_PortionDialog> {
  late FoodUnit _unit;
  late final TextEditingController _amount;

  @override
  void initState() {
    super.initState();
    final (amount, unit) = widget.initial ?? widget.food.defaultPortion;
    _unit = widget.food.units.contains(unit) ? unit : FoodUnit.g;
    _amount = TextEditingController(text: _fmt(amount));
  }

  String _fmt(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';
  double? get _value => double.tryParse(_amount.text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final v = _value;
    final macros = v == null || v <= 0 ? null : widget.food.macrosFor(v, _unit);
    final grams = v == null ? null : widget.food.gramsFor(v, _unit);
    return AlertDialog(
      title: Text(widget.food.displayName),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('portionAmount'),
                  controller: _amount,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<FoodUnit>(
                key: const Key('portionUnit'),
                value: _unit,
                items: [for (final u in widget.food.units) DropdownMenuItem(value: u, child: Text(u.label))],
                onChanged: (u) => setState(() {
                  // Switching to pieces: start from 1; back to weight: 100.
                  if (u!.kind == UnitKind.count && _unit.kind != UnitKind.count) _amount.text = '1';
                  if (u.kind != UnitKind.count && _unit.kind == UnitKind.count) {
                    _amount.text = u.factor >= 100 ? '1' : '100';
                  }
                  _unit = u;
                }),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (macros != null) ...[
            Text(
              grams != null && _unit != FoodUnit.g && _unit != FoodUnit.ml
                  ? 'This portion (≈ ${grams.round()} g)'
                  : 'This portion',
              style: t.textTheme.labelLarge,
            ),
            MacroChips(kcal: macros.kcal, protein: macros.protein, carbs: macros.carbs, fat: macros.fat),
          ] else
            Text('Enter an amount', style: t.textTheme.bodySmall),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          key: const Key('portionLog'),
          onPressed: macros == null ? null : () => Navigator.pop(context, (v!, _unit)),
          child: Text(widget.initial == null ? 'Log' : 'Save'),
        ),
      ],
    );
  }
}
