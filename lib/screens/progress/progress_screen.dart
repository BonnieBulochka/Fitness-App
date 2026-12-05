import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../models/progress.dart';
import '../../widgets/requires_registration.dart';
import 'checkin_form_screen.dart';
import 'photo_compare_screen.dart';
import 'progress_charts.dart';
import 'report_screen.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    // Check-ins and photos work for everyone and stay on this phone;
    // reports need an account.
    final canTrack = account.canTrack;
    final canLog = account.hasDataConsent;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          if (canTrack)
            IconButton(
              key: const Key('reports'),
              tooltip: 'Reports & export',
              icon: const Icon(Icons.ios_share),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportScreen())),
            ),
          const ProfileButton(),
        ],
      ),
      floatingActionButton: canLog
          ? FloatingActionButton.extended(
              key: const Key('addCheckIn'),
              heroTag: null,
              icon: const Icon(Icons.add),
              label: const Text('Weekly check-in'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckInFormScreen())),
            )
          : null,
      body: const RequiresDataConsent(feature: 'progress tracking', child: _ProgressBody()),
    );
  }
}

class _ProgressBody extends ConsumerWidget {
  const _ProgressBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkIns = ref.watch(checkInsProvider);
    if (checkIns.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Add your first weekly check-in: weight, measurements, a photo and how you feel.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final first = checkIns.first, last = checkIns.last;
    String delta(double? a, double? b, String unit) {
      if (a == null || b == null) return '–';
      final d = b - a;
      return '${d > 0 ? '+' : ''}${d.toStringAsFixed(1)} $unit';
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 16,
              runSpacing: 8,
              children: [
                _Stat('Weight', delta(first.weightKg, last.weightKg, 'kg')),
                _Stat('Waist', delta(first.waistCm, last.waistCm, 'cm')),
                _Stat('Hips', delta(first.hipsCm, last.hipsCm, 'cm')),
                _Stat('Arm', delta(first.armCm, last.armCm, 'cm')),
                _Stat('Thigh', delta(first.thighCm, last.thighCm, 'cm')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('Weight (kg)', style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: 200, child: WeightChart(checkIns: checkIns)),
        const SizedBox(height: 16),
        Text('Measurements (cm)', style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: 220, child: MeasurementsChart(checkIns: checkIns)),
        const SizedBox(height: 16),
        if (first != last && first.photos[PhotoPose.front] != null && last.photos[PhotoPose.front] != null) ...[
          Text('Before / now', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _Photo(path: first.photos[PhotoPose.front]!, label: DateFormat.yMMMd().format(first.date)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Photo(path: last.photos[PhotoPose.front]!, label: DateFormat.yMMMd().format(last.date)),
              ),
            ],
          ),
        ],
        Card(
          child: ListTile(
            leading: const Icon(Icons.compare),
            title: const Text('Compare progress photos'),
            subtitle: const Text('Front, side and back – any two check-ins'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PhotoCompareScreen())),
          ),
        ),
        const SizedBox(height: 16),
        Text('Check-ins', style: Theme.of(context).textTheme.titleMedium),
        for (final c in checkIns.reversed) _CheckInTile(checkIn: c),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: Theme.of(context).textTheme.titleMedium),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _Photo extends StatelessWidget {
  const _Photo({required this.path, required this.label});
  final String path;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black12),
          ),
        ),
      ),
      Text(label),
    ],
  );
}

class _CheckInTile extends ConsumerWidget {
  const _CheckInTile({required this.checkIn});
  final CheckIn checkIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = checkIn;
    final parts = [
      if (c.weightKg != null) '${c.weightKg} kg',
      if (c.waistCm != null) 'waist ${c.waistCm}',
      if (c.hipsCm != null) 'hips ${c.hipsCm}',
      if (c.photos.isNotEmpty) '📷 ${c.photos.keys.map((p) => p.label).join('/')}',
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(DateFormat.yMMMEd().format(c.date)),
      subtitle: Text(parts.join(' · ')),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CheckInFormScreen(existing: c))),
    );
  }
}
