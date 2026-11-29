import 'package:material_ui/material_ui.dart';

class MacroBar extends StatelessWidget {
  const MacroBar({super.key, required this.label, required this.value, required this.goal, this.unit = 'g'});

  final String label;
  final double value;
  final double goal;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final ratio = goal <= 0 ? 0.0 : value / goal;
    final over = ratio > 1.05;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label),
              const Spacer(),
              Text(
                '${value.round()} / ${goal.round()} $unit',
                style: TextStyle(color: over ? cs.error : null),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: ratio.clamp(0, 1).toDouble(),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: over ? cs.error : null,
          ),
        ],
      ),
    );
  }
}
