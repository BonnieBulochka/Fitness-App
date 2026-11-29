import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../widgets/requires_registration.dart';
import 'exercise_library_screen.dart';
import 'routine_editor_screen.dart';
import 'workout_session_screen.dart';

class WorkoutsScreen extends ConsumerWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            tooltip: 'Exercise library',
            icon: const Icon(Icons.video_library_outlined),
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ExerciseLibraryScreen())),
          ),
          const ProfileButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        icon: const Icon(Icons.add),
        label: const Text('New routine'),
        onPressed: () =>
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RoutineEditorScreen())),
      ),
      body: routines.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Build your first routine from the exercise library.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                for (final r in routines)
                  Card(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: ListTile(
                      title: Text(r.name),
                      subtitle: Text(
                        r.exercises.map((e) => exerciseById(e.exerciseId).name).join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () =>
                          Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => RoutineEditorScreen(routine: r))),
                      trailing: IconButton.filled(
                        tooltip: 'Start workout',
                        icon: const Icon(Icons.play_arrow),
                        onPressed: r.exercises.isEmpty
                            ? null
                            : () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => WorkoutSessionScreen(routine: r))),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
