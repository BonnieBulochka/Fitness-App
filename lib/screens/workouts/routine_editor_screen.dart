import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/workout.dart';
import '../../widgets/technique_button.dart';
import 'exercise_library_screen.dart';

class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({super.key, this.routine});

  final WorkoutRoutine? routine;

  @override
  ConsumerState<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  late final TextEditingController _name;
  late List<RoutineExercise> _items;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.routine?.name ?? 'My routine');
    _items = [...?widget.routine?.exercises];
  }

  Future<void> _addExercise() async {
    final ex = await Navigator.of(context)
        .push<Exercise>(MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen(pickMode: true)));
    if (ex == null) return;
    setState(
      () => _items.add(
        ex.timed
            ? RoutineExercise(exerciseId: ex.id, sets: 3, reps: null, durationSeconds: 45)
            : RoutineExercise(exerciseId: ex.id),
      ),
    );
  }

  void _save() {
    ref
        .read(routinesProvider.notifier)
        .upsert(
          WorkoutRoutine(
            id: widget.routine?.id ?? newId('routine'),
            name: _name.text.trim().isEmpty ? 'My routine' : _name.text.trim(),
            exercises: _items,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine == null ? 'New routine' : 'Edit routine'),
        actions: [
          if (widget.routine != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                ref.read(routinesProvider.notifier).remove(widget.routine!.id);
                Navigator.of(context).pop();
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Routine name'),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: _items.length,
              onReorderItem: (from, to) => setState(() => _items.insert(to, _items.removeAt(from))),
              itemBuilder: (_, i) {
                final item = _items[i];
                final ex = exerciseById(item.exerciseId);
                return Card(
                  key: ValueKey('$i-${item.exerciseId}'),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(ex.name, style: Theme.of(context).textTheme.titleMedium)),
                            TechniqueButton(exercise: ex, compact: true),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _items.removeAt(i)),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            _Stepper(
                              label: 'Sets',
                              value: item.sets,
                              min: 1,
                              onChanged: (v) => setState(() => _items[i] = item.copyWith(sets: v)),
                            ),
                            if (!ex.timed)
                              _Stepper(
                                label: 'Reps',
                                value: item.reps ?? 10,
                                min: 1,
                                onChanged: (v) => setState(() => _items[i] = item.copyWith(reps: v)),
                              ),
                            if (ex.timed)
                              _Stepper(
                                label: 'Seconds',
                                value: item.durationSeconds ?? 45,
                                min: 5,
                                step: 5,
                                onChanged: (v) => setState(() => _items[i] = item.copyWith(durationSeconds: v)),
                              ),
                            _Stepper(
                              label: 'Rest (s)',
                              value: item.restSeconds,
                              min: 0,
                              step: 15,
                              onChanged: (v) => setState(() => _items[i] = item.copyWith(restSeconds: v)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, required this.onChanged, this.min = 0, this.step = 1});

  final String label;
  final int value;
  final int min;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value - step >= min ? () => onChanged(value - step) : null,
        ),
        Text('$value', style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: () => onChanged(value + step),
        ),
      ],
    );
  }
}
