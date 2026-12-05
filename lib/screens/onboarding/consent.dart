import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/account.dart';
import 'legal_texts.dart';

/// What the user has ticked so far. Shared by registration and the consent
/// prompt shown the first time personal data is entered.
class ConsentChoices extends ChangeNotifier {
  ConsentChoices([ConsentRecord? existing, this.needPhotos = true]) {
    if (existing != null && existing.termsCurrent) {
      termsAccepted = privacyRead = true;
      healthData = existing.healthData;
      photos = existing.photos;
    }
    healthConnection = existing?.healthConnection ?? false;
    aiProcessing = existing?.aiProcessing ?? false;
    marketing = existing?.marketing ?? false;
  }

  /// Photo consent is required for an account; logging food or workouts
  /// as a guest doesn't need it.
  final bool needPhotos;

  bool termsAccepted = false;
  bool privacyRead = false;
  bool healthData = false;
  bool photos = false;

  /// Kept as it was: given or withdrawn in Settings → Privacy.
  bool healthConnection = false;
  bool aiProcessing = false;
  bool marketing = false;

  bool get complete => termsAccepted && privacyRead && healthData && (photos || !needPhotos);

  void update(void Function(ConsentChoices c) f) {
    f(this);
    notifyListeners();
  }

  ConsentRecord toRecord() => ConsentRecord(
    termsVersion: termsVersion,
    privacyVersion: privacyVersion,
    acceptedAt: DateTime.now().toUtc(),
    healthData: healthData,
    photos: photos,
    healthConnection: healthConnection,
    aiProcessing: aiProcessing,
    marketing: marketing,
  );
}

/// Terms and privacy as tappable documents, then the mandatory and optional
/// consents. Mandatory items are marked; nothing is pre-ticked.
class ConsentSection extends StatelessWidget {
  const ConsentSection({super.key, required this.choices});

  final ConsentChoices choices;

  Future<void> _open(BuildContext context, String title, String text, void Function() onAccepted) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LegalDocumentScreen(title: title, text: text),
      ),
    );
    if (ok == true) choices.update((_) => onAccepted());
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListenableBuilder(
      listenable: choices,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Legal documents', style: t.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Tap each document, read it to the end and accept.', style: t.textTheme.bodySmall),
          const SizedBox(height: 8),
          _DocTile(
            key: const Key('termsDoc'),
            title: 'Terms and Conditions',
            done: choices.termsAccepted,
            onTap: () => _open(context, 'Terms and Conditions', termsText, () => choices.termsAccepted = true),
          ),
          _DocTile(
            key: const Key('privacyDoc'),
            title: 'Privacy Policy',
            done: choices.privacyRead,
            onTap: () => _open(context, 'Privacy Policy', privacyText, () => choices.privacyRead = true),
          ),
          const SizedBox(height: 16),
          Text('Your consent', style: t.textTheme.titleMedium),
          CheckboxListTile(
            key: const Key('acceptHealth'),
            value: choices.healthData,
            onChanged: (v) => choices.update((c) => c.healthData = v!),
            title: const Text(
              'I consent to the processing of my personal and health data '
              '(body measurements, food, workouts, activity) to provide tracking. Required',
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            key: const Key('acceptPhotos'),
            value: choices.photos,
            onChanged: (v) => choices.update((c) => c.photos = v!),
            title: Text(
              'I consent to the storage and processing of my progress, meal and profile photos. '
              'They stay private and are never shared. ${choices.needPhotos ? 'Required' : 'Needed for photos'}',
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            value: choices.aiProcessing,
            onChanged: (v) => choices.update((c) => c.aiProcessing = v!),
            title: const Text('Send my data and photos to the AI provider for coaching feedback. Optional'),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            value: choices.marketing,
            onChanged: (v) => choices.update((c) => c.marketing = v!),
            title: const Text('Send me tips and offers by email. Optional'),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          Text(
            'Every consent is recorded with date, time and document version. '
            'You can see the log and withdraw optional consents in Settings.',
            style: t.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _DocTile extends StatelessWidget {
  const _DocTile({super.key, required this.title, required this.done, required this.onTap});

  final String title;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          done ? Icons.check_circle : Icons.description_outlined,
          color: done ? cs.primary : cs.onSurfaceVariant,
        ),
        title: Text(title),
        subtitle: Text(done ? 'Read and accepted' : 'Tap to read and accept · required'),
        trailing: done ? null : FilledButton.tonal(onPressed: onTap, child: const Text('Read')),
      ),
    );
  }
}

/// Full-screen reader. The bottom button scrolls a page at a time and turns
/// into "Accept" at the end, so it is obvious what to do.
/// Draws the legal texts' light markup: `## ` headings, `- ` bullets,
/// `**bold**` spans and a whole line in `*italics*`.
class LegalText extends StatelessWidget {
  const LegalText(this.text, {super.key});
  final String text;

  static List<TextSpan> _spans(String line) {
    final parts = line.split('**');
    return [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(
            text: parts[i],
            style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final body = t.textTheme.bodyLarge?.copyWith(height: 1.45);
    final children = <Widget>[];
    for (final raw in text.trim().split('\n')) {
      final line = raw.trimRight();
      if (line.isEmpty) {
        children.add(const SizedBox(height: 10));
      } else if (line.startsWith('## ')) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 2),
            child: Text(line.substring(3), style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
        );
      } else if (line.startsWith('- ')) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 2, bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: body),
                Expanded(
                  child: Text.rich(TextSpan(children: _spans(line.substring(2))), style: body),
                ),
              ],
            ),
          ),
        );
      } else if (line.length > 2 && line.startsWith('*') && line.endsWith('*') && !line.startsWith('**')) {
        children.add(Text(line.substring(1, line.length - 1), style: body?.copyWith(fontStyle: FontStyle.italic)));
      } else {
        children.add(Text.rich(TextSpan(children: _spans(line)), style: body));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

class LegalDocumentScreen extends StatefulWidget {
  const LegalDocumentScreen({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  final _scroll = ScrollController();
  double _progress = 0;
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    final progress = p.maxScrollExtent <= 0 ? 1.0 : (p.pixels / p.maxScrollExtent).clamp(0.0, 1.0);
    final atEnd = _atEnd || p.pixels >= p.maxScrollExtent - 8;
    if (progress != _progress || atEnd != _atEnd) {
      setState(() {
        _progress = progress;
        _atEnd = atEnd;
      });
    }
  }

  void _next() {
    final p = _scroll.position;
    _scroll.animateTo(
      (p.pixels + p.viewportDimension * 0.85).clamp(0, p.maxScrollExtent),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: _atEnd ? 1 : _progress),
        ),
      ),
      body: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          key: const Key('legalScroll'),
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: LegalText(widget.text),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_atEnd)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Read to the end to accept (${(_progress * 100).round()}%)',
                    style: t.textTheme.bodySmall,
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: _atEnd
                    ? FilledButton.icon(
                        key: const Key('acceptDocument'),
                        icon: const Icon(Icons.check),
                        label: const Text('I have read and accept'),
                        onPressed: () => Navigator.of(context).pop(true),
                      )
                    : FilledButton.tonalIcon(
                        key: const Key('scrollDocument'),
                        icon: const Icon(Icons.keyboard_double_arrow_down),
                        label: const Text('Scroll down'),
                        onPressed: _next,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Makes sure the mandatory data-processing consent is in place before the
/// user enters personal data for the first time (guests included). With
/// [photos], the photo consent is needed too. Returns false if the user
/// declines.
Future<bool> ensureDataConsent(
  BuildContext context,
  WidgetRef ref, {
  required String source,
  bool photos = false,
}) async {
  final a = ref.read(accountProvider);
  if (photos ? a.hasDataConsent && a.hasPhotoConsent : a.hasDataConsent) return true;
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => ConsentScreen(source: source, needPhotos: photos),
    ),
  );
  return ok == true;
}

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key, required this.source, this.needPhotos = false});
  final String source;
  final bool needPhotos;

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  late final _choices = ConsentChoices(ref.read(accountProvider).consent, widget.needPhotos);

  @override
  void dispose() {
    _choices.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Before you continue')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'You are about to enter personal data. We need your agreement to the Terms and your consent '
            'to process this data first.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          ConsentSection(choices: _choices),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListenableBuilder(
            listenable: _choices,
            builder: (context, _) => FilledButton(
              key: const Key('agreeConsent'),
              onPressed: _choices.complete
                  ? () {
                      ref.read(accountProvider.notifier).updateConsent(_choices.toRecord(), source: widget.source);
                      Navigator.of(context).pop(true);
                    }
                  : null,
              child: const Text('Agree and continue'),
            ),
          ),
        ),
      ),
    );
  }
}
