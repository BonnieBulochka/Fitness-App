import 'package:material_ui/material_ui.dart';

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
    _scroll.animateTo(p.maxScrollExtent, duration: const Duration(milliseconds: 900), curve: Curves.easeOut);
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
                        label: const Text('Scroll to the end'),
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
