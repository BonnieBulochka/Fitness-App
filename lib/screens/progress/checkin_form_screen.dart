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
  late int _energy, _sleep, _hunger, _stress;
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
    _activeKcal = c?.avgActiveKcal;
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

  Future<void> _importActivity() async {
    setState(() => _loadingHealth = true);
    try {
      final ok = await HealthService.instance.connect();
      if (!ok) throw Exception('Permission not granted');
      final summary = await HealthService.instance.lastDays(7);
      setState(() => _activeKcal = summary.avgActiveKcal.roundToDouble());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not read health data: $e')));
      }
    } finally {
      if (mounted) setState(() => _loadingHealth = false);
    }
  }

  void _save() {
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
      notes: _notes.text.trim(),
      avgActiveKcal: _activeKcal,
    );
    ref.read(checkInsProvider.notifier).upsert(checkIn);
    // A new check-in gets a coach reply (premium + AI consent), like a real
    // coach answering on check-in day. Runs after this screen closes.
    final coach = ref.read(coachControllerProvider);
    if (widget.existing == null && coach.available) {
      coach.weeklyReview(forCheckIn: checkIn, notify: true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Check-in sent. Your coach is reviewing it – see the Coach tab.')));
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
    Widget rating(String label, int value, ValueChanged<int> onChanged) => Row(
      children: [
        SizedBox(width: 72, child: Text(label)),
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
    );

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
          rating('Energy', _energy, (v) => setState(() => _energy = v)),
          rating('Sleep', _sleep, (v) => setState(() => _sleep = v)),
          rating('Hunger', _hunger, (v) => setState(() => _hunger = v)),
          rating('Stress', _stress, (v) => setState(() => _stress = v)),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Notes for your coach'),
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
                  : TextButton(onPressed: _importActivity, child: const Text('Import')),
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
