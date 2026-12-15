import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/providers.dart';
import '../../models/progress.dart';
import '../../services/coach_controller.dart';
import '../../services/health_service.dart';
import '../../services/health_sync.dart';

class CheckInFormScreen extends ConsumerStatefulWidget {
  const CheckInFormScreen({super.key, this.existing});

  final CheckIn? existing;

  @override
  ConsumerState<CheckInFormScreen> createState() => _CheckInFormScreenState();
}

class _CheckInFormScreenState extends ConsumerState<CheckInFormScreen> {
  late DateTime _date;
  late final TextEditingController _weight, _waist, _hips, _arm, _thigh, _notes;
  late Map<PhotoPose, String> _photos;
  late int _energy, _sleep, _hunger, _stress, _motivation, _digestion, _soreness, _diet, _training;
  late final TextEditingController _wins, _challenges;
  String? _cycle;
  double? _activeKcal;
  bool _loadingHealth = false;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    String s(double? v) => v?.toString() ?? '';
    _date = c?.date ?? dateOnly(DateTime.now());
    _weight = TextEditingController(text: s(c?.weightKg));
    _waist = TextEditingController(text: s(c?.waistCm));
    _hips = TextEditingController(text: s(c?.hipsCm));
    _arm = TextEditingController(text: s(c?.armCm));
    _thigh = TextEditingController(text: s(c?.thighCm));
    _notes = TextEditingController(text: c?.notes ?? '');
    _photos = {...?c?.photos};
    _energy = c?.energy ?? 3;
    _sleep = c?.sleep ?? 3;
    _hunger = c?.hunger ?? 3;
    _stress = c?.stress ?? 3;
    _motivation = c?.motivation ?? 3;
    _digestion = c?.digestion ?? 3;
    _soreness = c?.soreness ?? 3;
    _diet = c?.dietAdherence ?? 3;
    _training = c?.trainingAdherence ?? 3;
    _cycle = c?.cyclePhase;
    _wins = TextEditingController(text: c?.wins ?? '');
    _challenges = TextEditingController(text: c?.challenges ?? '');
    _activeKcal = c?.avgActiveKcal;
    // Apple Health was allowed before: nothing to ask or tap any more.
    if (_activeKcal == null && ref.read(healthSyncProvider).connected) {
      _loadingHealth = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _importActivity(quiet: true));
    }
  }

  /// Average steps and water over the 7 days before the check-in date.
  (int?, int?) _weekAverages() {
    final steps = ref.read(stepsProvider.notifier), water = ref.read(waterProvider.notifier);
    var s = 0, w = 0, sd = 0, wd = 0;
    for (var i = 0; i < 7; i++) {
      final d = _date.subtract(Duration(days: i));
      if (steps.of(d) > 0) {
        s += steps.of(d);
        sd++;
      }
      if (water.of(d) > 0) {
        w += water.of(d);
        wd++;
      }
    }
    return (sd == 0 ? null : s ~/ sd, wd == 0 ? null : w ~/ wd);
  }

  double? _n(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  Future<void> _pickPhoto(PhotoPose pose) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text('${pose.label} photo', style: Theme.of(ctx).textTheme.titleMedium)),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from library'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            if (_photos.containsKey(pose))
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remove photo'),
                onTap: () {
                  setState(() => _photos.remove(pose));
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (picked == null) return;
    // Keep photos in the app's private documents folder (not the gallery).
    // Production: upload to a private Supabase Storage bucket.
    final dir = await getApplicationDocumentsDirectory();
    final dest = '${dir.path}/progress_${pose.name}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(dest);
    setState(() => _photos[pose] = dest);
  }

  Future<void> _importActivity({bool quiet = false}) async {
    setState(() => _loadingHealth = true);
    try {
      final ok = await ref.read(healthSyncProvider.notifier).connect(source: 'check-in');
      if (!ok) throw Exception('Permission not granted');
      final summary = await HealthService.instance.lastDays(7);
      final kcal = summary.avgActiveKcal.roundToDouble();
      // Nothing came back: don't write a 0 nobody asked for.
      if (mounted && (kcal > 0 || !quiet)) setState(() => _activeKcal = kcal);
    } catch (e) {
      if (mounted && !quiet) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not read health data: $e')));
      }
    } finally {
      if (mounted) setState(() => _loadingHealth = false);
    }
  }

  void _save() {
    final (avgSteps, avgWater) = _weekAverages();
    final checkIn = CheckIn(
      id: widget.existing?.id ?? newId('checkin'),
      date: _date,
      weightKg: _n(_weight),
      waistCm: _n(_waist),
      hipsCm: _n(_hips),
      armCm: _n(_arm),
      thighCm: _n(_thigh),
      photos: _photos,
      energy: _energy,
      sleep: _sleep,
      hunger: _hunger,
      stress: _stress,
      motivation: _motivation,
      digestion: _digestion,
      soreness: _soreness,
      dietAdherence: _diet,
      trainingAdherence: _training,
      cyclePhase: _cycle,
      wins: _wins.text.trim(),
      challenges: _challenges.text.trim(),
      notes: _notes.text.trim(),
      avgActiveKcal: _activeKcal,
      avgSteps: avgSteps,
      avgWaterMl: avgWater,
    );
    ref.read(checkInsProvider.notifier).upsert(checkIn);
    // The coach reviews automatically once the required data is in.
    final coach = ref.read(coachControllerProvider);
    if (coach.available) {
      final missing = checkIn.missingForReview;
      final messenger = ScaffoldMessenger.of(context);
      if (missing.isEmpty) {
        if (!coach.hasReviewFor(checkIn.id)) {
          coach.weeklyReview(forCheckIn: checkIn, notify: true).catchError((_) => null);
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Check-in complete! Your coach is analysing it – we\'ll let you know when it\'s ready.'),
            ),
          );
        }
      } else {
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 5),
            content: Text('Saved. Your coach reviews it as soon as you add: ${missing.join(', ')}.'),
          ),
        );
      }
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    Widget field(TextEditingController c, String label, String unit) => TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, suffixText: unit),
    );
    Widget rating(String label, int value, ValueChanged<int> onChanged, String low, String high) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(width: 110, child: Text(label)),
            Expanded(
              child: Slider(
                value: value.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: '$value',
                onChanged: (v) => onChanged(v.round()),
              ),
            ),
            Text('$value/5'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 110, right: 32),
          child: Row(
            children: [
              Text(low, style: Theme.of(context).textTheme.labelSmall),
              const Spacer(),
              Text(high, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
    final female = ref.read(profileProvider)?.sex.name != 'male';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly check-in'),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                ref.read(checkInsProvider.notifier).remove(widget.existing!.id);
                Navigator.of(context).pop();
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(DateFormat.yMMMEd().format(_date)),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => _date = dateOnly(d));
            },
          ),
          field(_weight, 'Weight', 'kg'),
          field(_waist, 'Waist', 'cm'),
          field(_hips, 'Hips', 'cm'),
          field(_arm, 'Arm', 'cm'),
          field(_thigh, 'Thigh', 'cm'),
          const SizedBox(height: 16),
          Text('Progress photos', style: Theme.of(context).textTheme.titleMedium),
          Text(
            'Same place, same light, same time of day. Relaxed pose, arms slightly away from the body.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final pose in PhotoPose.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: pose == PhotoPose.back ? 0 : 8),
                    child: _PoseSlot(pose: pose, path: _photos[pose], onTap: () => _pickPhoto(pose)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('How was your week?', style: Theme.of(context).textTheme.titleMedium),
          rating('Energy', _energy, (v) => setState(() => _energy = v), 'exhausted', 'full of energy'),
          rating('Sleep quality', _sleep, (v) => setState(() => _sleep = v), 'very poor', 'great'),
          rating('Hunger', _hunger, (v) => setState(() => _hunger = v), 'never hungry', 'always hungry'),
          rating('Stress', _stress, (v) => setState(() => _stress = v), 'relaxed', 'very stressed'),
          rating('Motivation', _motivation, (v) => setState(() => _motivation = v), 'struggling', 'fired up'),
          rating('Digestion', _digestion, (v) => setState(() => _digestion = v), 'bloated / issues', 'perfect'),
          rating('Muscle soreness', _soreness, (v) => setState(() => _soreness = v), 'none', 'very sore'),
          const SizedBox(height: 8),
          Text('How closely did you follow the plan?', style: Theme.of(context).textTheme.titleMedium),
          rating('Nutrition', _diet, (v) => setState(() => _diet = v), 'off plan', '100 %'),
          rating('Training', _training, (v) => setState(() => _training = v), 'missed most', 'all sessions'),
          if (female) ...[
            const SizedBox(height: 8),
            Text('Cycle phase this week (optional)', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final p in const ['Period', 'Follicular', 'Ovulation', 'Luteal / PMS', 'Not tracking'])
                  ChoiceChip(
                    label: Text(p),
                    selected: _cycle == p,
                    onSelected: (on) => setState(() => _cycle = on ? p : null),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _wins,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Biggest win this week'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _challenges,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Biggest challenge'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Questions or anything else for your coach'),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.watch_outlined),
              title: Text(
                _activeKcal == null
                    ? 'Activity from Apple Health / Health Connect'
                    : 'Avg active energy: ${_activeKcal!.round()} kcal/day',
              ),
              subtitle: const Text('Last 7 days from your watch or fitness tracker'),
              trailing: _loadingHealth
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : TextButton(
                      key: const Key('importHealth'),
                      onPressed: _importActivity,
                      child: Text(ref.watch(healthSyncProvider).connected ? 'Refresh' : 'Import'),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PoseSlot extends StatelessWidget {
  const _PoseSlot({required this.pose, required this.path, required this.onTap});

  final PhotoPose pose;
  final String? path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        InkWell(
          key: Key('pose_${pose.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: path == null ? cs.outlineVariant : cs.primary, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: path == null
                  ? Icon(
                      switch (pose) {
                        PhotoPose.front => Icons.accessibility_new,
                        PhotoPose.side => Icons.directions_walk,
                        PhotoPose.back => Icons.accessibility,
                      },
                      size: 40,
                      color: cs.onSurfaceVariant,
                    )
                  : Image.file(File(path!), fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox()),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(pose.label, style: Theme.of(context).textTheme.labelLarge),
      ],
    );
  }
}
