import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/providers.dart';
import '../../models/progress.dart';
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
  late List<String> _photos;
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
    _photos = [...?c?.photoPaths];
    _energy = c?.energy ?? 3;
    _sleep = c?.sleep ?? 3;
    _hunger = c?.hunger ?? 3;
    _stress = c?.stress ?? 3;
    _activeKcal = c?.avgActiveKcal;
  }

  double? _n(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  Future<void> _addPhoto(ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (picked == null) return;
    // Keep photos in the app's private documents folder (not the gallery).
    // Production: upload to a private Supabase Storage bucket.
    final dir = await getApplicationDocumentsDirectory();
    final dest = '${dir.path}/progress_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(dest);
    setState(() => _photos.add(dest));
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
    ref
        .read(checkInsProvider.notifier)
        .upsert(
          CheckIn(
            id: widget.existing?.id ?? newId('checkin'),
            date: _date,
            weightKg: _n(_weight),
            waistCm: _n(_waist),
            hipsCm: _n(_hips),
            armCm: _n(_arm),
            thighCm: _n(_thigh),
            photoPaths: _photos,
            energy: _energy,
            sleep: _sleep,
            hunger: _hunger,
            stress: _stress,
            notes: _notes.text.trim(),
            avgActiveKcal: _activeKcal,
          ),
        );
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
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final p in _photos)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(p),
                            width: 90,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(width: 90, color: Colors.black12),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => setState(() => _photos.remove(p)),
                          ),
                        ),
                      ],
                    ),
                  ),
                OutlinedButton(
                  onPressed: () => _addPhoto(ImageSource.camera),
                  child: const Icon(Icons.photo_camera_outlined),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _addPhoto(ImageSource.gallery),
                  child: const Icon(Icons.photo_library_outlined),
                ),
              ],
            ),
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
