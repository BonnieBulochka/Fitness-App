import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../widgets/requires_registration.dart';
import '../../services/achievements.dart';
import '../onboarding/consent.dart';
import 'cardio_screen.dart';
import 'exercise_library_screen.dart';
import 'routine_editor_screen.dart';
import 'strength_progress_screen.dart';
import 'warm_up_screen.dart';
import 'workout_session_screen.dart';

class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this)..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardio = _tabs.index == 1;
    final canLog = ref.watch(accountProvider).hasDataConsent;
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
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.fitness_center), text: 'Strength'),
            Tab(icon: Icon(Icons.directions_run), text: 'Cardio'),
          ],
        ),
      ),
      floatingActionButton: cardio && !canLog
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              icon: const Icon(Icons.add),
              label: Text(cardio ? 'Log cardio' : 'New routine'),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => cardio ? const CardioFormScreen() : const RoutineEditorScreen()),
                );
                if (context.mounted) await celebrateGoals(context, ref);
              },
            ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          _RoutineList(),
          RequiresDataConsent(feature: 'cardio logging', child: CardioList()),
        ],
      ),
    );
  }
}

class _RoutineList extends ConsumerWidget {
  const _RoutineList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(routinesProvider);
    final logs = ref.watch(workoutLogsProvider);
    if (routines.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Build your first routine from the exercise library, or add a free programme from the Library tab.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final t = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        for (final r in routines)
          () {
            final last = logs.lastWhereOrNull((l) => l.routineId == r.id);
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () =>
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => RoutineEditorScreen(routine: r))),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.name, style: t.textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              r.exercises.map((e) => exerciseById(e.exerciseId).name).join(' · '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: t.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              last == null ? 'Not done yet' : 'Last: ${DateFormat.MMMEd().format(last.date)}',
                              style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.primary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Progress chart',
                        icon: const Icon(Icons.insights),
                        onPressed: r.exercises.isEmpty
                            ? null
                            : () =>
                                  Navigator.of(context)
                                      .push(MaterialPageRoute(builder: (_) => StrengthProgressScreen(routine: r))),
                      ),
                      IconButton.filled(
                        tooltip: 'Start workout',
                        iconSize: 28,
                        icon: const Icon(Icons.play_arrow),
                        onPressed: () async {
                          // Weights and reps are personal data.
                          if (!await ensureDataConsent(context, ref, source: 'first workout')) return;
                          if (!context.mounted) return;
                          final go = await Navigator.of(context)
                              .push<bool>(MaterialPageRoute(builder: (_) => WarmUpScreen(routine: r)));
                          if (go != true || !context.mounted) return;
                          await Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => WorkoutSessionScreen(routine: r)));
                          if (context.mounted) await celebrateGoals(context, ref);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }(),
      ],
    );
  }
}

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}
