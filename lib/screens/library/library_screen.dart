import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/seed_data.dart';
import '../../models/workout.dart';
import '../../widgets/requires_registration.dart';
import '../../widgets/technique_button.dart';
import '../recipes/recipes_screen.dart';

/// Free content from the app owner: workout programmes and recipes.
/// (Personalised plans are the paid AI coach.)
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: const [ProfileButton()],
        bottom: const TabBar(
          tabs: [
            Tab(icon: Icon(Icons.fitness_center), text: 'Programmes'),
            Tab(icon: Icon(Icons.restaurant_menu), text: 'Recipes'),
          ],
        ),
      ),
      body: const TabBarView(children: [_ProgrammesTab(), RecipesTab()]),
    ),
  );
}

class _ProgrammesTab extends StatelessWidget {
  const _ProgrammesTab();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final accents = [t.colorScheme.primary, t.colorScheme.secondary, t.colorScheme.tertiary, Colors.orange];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text('Free programmes', style: t.textTheme.titleMedium),
        Text('Ready-made plans. Want one built around you? That\'s your AI coach.', style: t.textTheme.bodySmall),
        const SizedBox(height: 8),
        for (var i = 0; i < freeProgrammes.length; i++)
          _ProgrammeCard(programme: freeProgrammes[i], accent: accents[i % accents.length]),
      ],
    );
  }
}

class _ProgrammeCard extends StatelessWidget {
  const _ProgrammeCard({required this.programme, required this.accent});
  final Programme programme;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final p = programme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProgrammeScreen(programme: p))),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [accent.withValues(alpha: 0.28), accent.withValues(alpha: 0.04)]),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.title, style: t.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(p.summary),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(p.level), visualDensity: VisualDensity.compact),
                  Chip(label: Text('${p.daysPerWeek}× / week'), visualDensity: VisualDensity.compact),
                  Chip(
                    label: Text('${p.workouts.length} workout${p.workouts.length == 1 ? '' : 's'}'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProgrammeScreen extends ConsumerWidget {
  const ProgrammeScreen({super.key, required this.programme});
  final Programme programme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final p = programme;
    final routines = ref.watch(routinesProvider);
    final added = p.workouts.every((w) => routines.any((r) => r.id == w.id));
    return Scaffold(
      appBar: AppBar(title: Text(p.title)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        icon: Icon(added ? Icons.check : Icons.add),
        label: Text(added ? 'In my workouts' : 'Add to my workouts'),
        onPressed: added
            ? null
            : () {
                final n = ref.read(routinesProvider.notifier);
                for (final w in p.workouts) {
                  n.upsert(w);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${p.workouts.length} workout(s) added – find them in the Workouts tab.')),
                );
              },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          Text(p.summary, style: t.textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text('${p.level} · ${p.daysPerWeek} days a week', style: t.textTheme.labelLarge),
          const SizedBox(height: 12),
          for (final tip in p.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.bolt, size: 18, color: t.colorScheme.primary),
                  const SizedBox(width: 6),
                  Expanded(child: Text(tip)),
                ],
              ),
            ),
          for (final w in p.workouts) ...[
            const SizedBox(height: 16),
            Text(w.name, style: t.textTheme.titleMedium),
            Card(
              child: Column(
                children: [
                  for (final item in w.exercises)
                    () {
                      final ex = exerciseById(item.exerciseId);
                      return ListTile(
                        leading: TechniqueButton(exercise: ex, compact: true),
                        title: Text(ex.name),
                        subtitle: Text(
                          '${item.sets} × ${item.durationSeconds != null ? '${item.durationSeconds}s' : '${item.reps} reps'}'
                          ' · rest ${item.restSeconds}s',
                        ),
                      );
                    }(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
