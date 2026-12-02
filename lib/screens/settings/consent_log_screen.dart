import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/providers.dart';

/// Read-only view of the append-only consent log, exportable as JSON.
class ConsentLogScreen extends ConsumerWidget {
  const ConsentLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(consentLogProvider).reversed.toList();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consent log'),
        actions: [
          IconButton(
            tooltip: 'Export',
            icon: const Icon(Icons.ios_share),
            onPressed: log.isEmpty
                ? null
                : () => SharePlus.instance.share(
                    ShareParams(
                      subject: 'Consent log',
                      text: const JsonEncoder.withIndent('  ').convert(log.reversed.map((e) => e.toJson()).toList()),
                    ),
                  ),
          ),
        ],
      ),
      body: log.isEmpty
          ? const Center(child: Text('No consents recorded yet.'))
          : ListView.separated(
              itemCount: log.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final e = log[i];
                return ListTile(
                  leading: Icon(
                    e.granted ? Icons.check_circle_outline : Icons.remove_circle_outline,
                    color: e.granted ? cs.primary : cs.error,
                  ),
                  title: Text('${e.granted ? 'Granted' : 'Withdrawn'}: ${e.purpose.label}'),
                  subtitle: Text(
                    '${DateFormat.yMMMd().add_Hms().format(e.at.toLocal())} · v${e.version} · ${e.source}'
                    '${e.subject == null ? '' : ' · ${e.subject}'}',
                  ),
                );
              },
            ),
    );
  }
}
