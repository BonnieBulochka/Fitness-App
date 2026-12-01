import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../models/progress.dart';

/// Compare two check-ins' photos of the same pose, side by side or with a
/// before/after slider.
class PhotoCompareScreen extends ConsumerStatefulWidget {
  const PhotoCompareScreen({super.key});

  @override
  ConsumerState<PhotoCompareScreen> createState() => _PhotoCompareScreenState();
}

class _PhotoCompareScreenState extends ConsumerState<PhotoCompareScreen> {
  PhotoPose _pose = PhotoPose.front;
  String? _beforeId, _afterId;
  bool _slider = false;
  double _split = 0.5;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final withPose = ref.watch(checkInsProvider).where((c) => c.photos.containsKey(_pose)).toList();
    CheckIn? find(String? id) => withPose.where((c) => c.id == id).firstOrNull;
    final before = find(_beforeId) ?? withPose.firstOrNull;
    final after = find(_afterId) ?? withPose.lastOrNull;

    DropdownButtonFormField<String> picker(String label, CheckIn? value, ValueChanged<String?> onChanged) =>
        DropdownButtonFormField<String>(
          initialValue: value?.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: label, isDense: true),
          items: [
            for (final c in withPose)
              DropdownMenuItem(
                value: c.id,
                child: Text('${DateFormat.yMMMd().format(c.date)}${c.weightKg == null ? '' : ' · ${c.weightKg} kg'}'),
              ),
          ],
          onChanged: onChanged,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Compare photos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<PhotoPose>(
            segments: [for (final p in PhotoPose.values) ButtonSegment(value: p, label: Text(p.label))],
            selected: {_pose},
            onSelectionChanged: (s) => setState(() {
              _pose = s.first;
              _beforeId = _afterId = null;
            }),
          ),
          const SizedBox(height: 16),
          if (withPose.length < 2)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Add a ${_pose.label.toLowerCase()} photo to at least two check-ins to compare them.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(child: picker('Before', before, (id) => setState(() => _beforeId = id))),
                const SizedBox(width: 12),
                Expanded(child: picker('After', after, (id) => setState(() => _afterId = id))),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, icon: Icon(Icons.view_column_outlined), label: Text('Side by side')),
                  ButtonSegment(value: true, icon: Icon(Icons.compare), label: Text('Slider')),
                ],
                selected: {_slider},
                onSelectionChanged: (s) => setState(() => _slider = s.first),
              ),
            ),
            const SizedBox(height: 12),
            if (!_slider)
              Row(
                children: [
                  Expanded(
                    child: _Labelled(checkIn: before!, pose: _pose),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Labelled(checkIn: after!, pose: _pose),
                  ),
                ],
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: LayoutBuilder(
                    builder: (_, box) => GestureDetector(
                      onHorizontalDragUpdate: (d) =>
                          setState(() => _split = (d.localPosition.dx / box.maxWidth).clamp(0.0, 1.0)),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _img(after!.photos[_pose]!),
                          ClipRect(clipper: _LeftClip(_split), child: _img(before!.photos[_pose]!)),
                          Positioned(
                            left: box.maxWidth * _split - 1.5,
                            top: 0,
                            bottom: 0,
                            child: Container(width: 3, color: t.colorScheme.primary),
                          ),
                          Positioned(left: 8, top: 8, child: _tag(context, DateFormat.yMMMd().format(before.date))),
                          Positioned(right: 8, top: 8, child: _tag(context, DateFormat.yMMMd().format(after.date))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (before!.weightKg != null && after!.weightKg != null)
              Text(
                'Change: ${(after.weightKg! - before.weightKg!).toStringAsFixed(1)} kg'
                '${before.waistCm != null && after.waistCm != null ? ' · waist ${(after.waistCm! - before.waistCm!).toStringAsFixed(1)} cm' : ''}'
                ' in ${after.date.difference(before.date).inDays} days',
                textAlign: TextAlign.center,
                style: t.textTheme.titleSmall,
              ),
          ],
        ],
      ),
    );
  }

  Widget _img(String path) => Image.file(
    File(path),
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black26),
  );

  Widget _tag(BuildContext context, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
    ),
  );
}

class _LeftClip extends CustomClipper<Rect> {
  _LeftClip(this.fraction);
  final double fraction;
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * fraction, size.height);
  @override
  bool shouldReclip(_LeftClip old) => old.fraction != fraction;
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.checkIn, required this.pose});
  final CheckIn checkIn;
  final PhotoPose pose;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Image.file(
            File(checkIn.photos[pose]!),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black26),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(DateFormat.yMMMd().format(checkIn.date), style: Theme.of(context).textTheme.labelLarge),
      if (checkIn.weightKg != null) Text('${checkIn.weightKg} kg'),
    ],
  );
}
