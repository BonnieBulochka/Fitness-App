import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../models/trainer.dart';
import '../../widgets/requires_registration.dart';

/// Browse personal trainers who offer online coaching, filter by what the
/// client needs, open their coach page and send a request. Trainers can
/// create their own page from here.
class FindCoachView extends ConsumerStatefulWidget {
  const FindCoachView({super.key});

  @override
  ConsumerState<FindCoachView> createState() => _FindCoachViewState();
}

enum _Sort { match, rating, price, experience }

class _FindCoachViewState extends ConsumerState<FindCoachView> {
  final Set<String> _needs = {};
  String? _language;
  String? _gender;
  double _maxPrice = 200;
  bool _acceptingOnly = true;
  _Sort _sort = _Sort.match;

  int _score(TrainerProfile t) => t.specialties.where(_needs.contains).length;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final all = ref.watch(trainersProvider);
    final mine = all.where((c) => c.mine).firstOrNull;
    final list = all.where((c) {
      if (c.mine) return false;
      if (_acceptingOnly && !c.acceptingClients) return false;
      if (c.pricePerMonth > _maxPrice) return false;
      if (_language != null && !c.languages.contains(_language)) return false;
      if (_gender != null && c.gender != _gender) return false;
      if (_needs.isNotEmpty && _score(c) == 0) return false;
      return true;
    }).toList();
    list.sort(
      (a, b) => switch (_sort) {
        _Sort.match => (_score(b) - _score(a)) != 0 ? _score(b) - _score(a) : b.rating.compareTo(a.rating),
        _Sort.rating => b.rating.compareTo(a.rating),
        _Sort.price => a.pricePerMonth.compareTo(b.pricePerMonth),
        _Sort.experience => b.yearsExperience.compareTo(a.yearsExperience),
      },
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          color: t.colorScheme.primaryContainer,
          child: ListTile(
            key: const Key('becomeCoach'),
            leading: Icon(mine == null ? Icons.badge_outlined : Icons.storefront, color: t.colorScheme.primary),
            title: Text(mine == null ? 'Are you a personal trainer?' : 'My coach page'),
            subtitle: Text(
              mine == null
                  ? 'Create your coach page and get clients for online coaching.'
                  : '${mine.posts.length} posts · ${mine.acceptingClients ? 'accepting clients' : 'not accepting clients'}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => mine == null
                    ? const RequiresRegistrationPage(child: TrainerEditorScreen())
                    : TrainerPageScreen(trainerId: mine.id),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('What do you need help with?', style: t.textTheme.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in trainerSpecialties)
              FilterChip(
                label: Text(s),
                selected: _needs.contains(s),
                onSelected: (v) => setState(() => v ? _needs.add(s) : _needs.remove(s)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String?>(
                initialValue: _language,
                decoration: const InputDecoration(labelText: 'Language', isDense: true),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Any')),
                  for (final l in trainerLanguages) DropdownMenuItem(value: l, child: Text(l)),
                ],
                onChanged: (v) => setState(() => _language = v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String?>(
                initialValue: _gender,
                decoration: const InputDecoration(labelText: 'Coach', isDense: true),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Any')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                ],
                onChanged: (v) => setState(() => _gender = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Up to €${_maxPrice.round()} / month', style: t.textTheme.bodySmall),
        Slider(value: _maxPrice, min: 30, max: 200, divisions: 17, onChanged: (v) => setState(() => _maxPrice = v)),
        Row(
          children: [
            Expanded(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Accepting clients'),
                value: _acceptingOnly,
                onChanged: (v) => setState(() => _acceptingOnly = v),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<_Sort>(
              value: _sort,
              onChanged: (v) => setState(() => _sort = v!),
              items: const [
                DropdownMenuItem(value: _Sort.match, child: Text('Best match')),
                DropdownMenuItem(value: _Sort.rating, child: Text('Top rated')),
                DropdownMenuItem(value: _Sort.price, child: Text('Lowest price')),
                DropdownMenuItem(value: _Sort.experience, child: Text('Most experience')),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No coach matches all filters. Try removing one.', textAlign: TextAlign.center),
          ),
        for (final c in list) _TrainerCard(trainer: c, matched: _needs.isEmpty ? null : _score(c)),
      ],
    );
  }
}

class TrainerAvatar extends StatelessWidget {
  const TrainerAvatar({super.key, required this.trainer, this.radius = 26});
  final TrainerProfile trainer;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final palette = [cs.primary, cs.secondary, cs.tertiary];
    final color = palette[trainer.id.hashCode.abs() % palette.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(
        trainer.initials,
        style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w800, fontSize: radius * 0.7),
      ),
    );
  }
}

class _TrainerCard extends StatelessWidget {
  const _TrainerCard({required this.trainer, this.matched});
  final TrainerProfile trainer;
  final int? matched;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = trainer;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        key: Key('trainer_${c.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TrainerPageScreen(trainerId: c.id))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrainerAvatar(trainer: c),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(c.name, style: t.textTheme.titleMedium)),
                        if (c.verified) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.verified, size: 18, color: t.colorScheme.primary),
                        ],
                      ],
                    ),
                    Text(c.headline, style: t.textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (c.reviews > 0) '★ ${c.rating.toStringAsFixed(1)} (${c.reviews})',
                        '${c.yearsExperience} yrs',
                        '€${c.pricePerMonth}/month',
                        c.languages.join(', '),
                      ].join(' · '),
                      style: t.textTheme.bodySmall,
                    ),
                    if (matched != null && matched! > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Matches $matched of your needs',
                          style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary),
                        ),
                      ),
                    if (!c.acceptingClients)
                      Text('Waiting list only', style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.error)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A coach's personal page: everything a client needs to decide.
class TrainerPageScreen extends ConsumerWidget {
  const TrainerPageScreen({super.key, required this.trainerId});
  final String trainerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(trainersProvider).where((x) => x.id == trainerId).firstOrNull;
    if (c == null) return Scaffold(appBar: AppBar());
    final t = Theme.of(context);
    final requested = ref.watch(coachingRequestsProvider).any((r) => r.trainerId == c.id);
    final date = DateFormat.yMMMd();
    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.textTheme.titleMedium),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(c.mine ? 'My coach page' : c.name),
        actions: [
          if (c.mine)
            IconButton(
              key: const Key('editCoachPage'),
              tooltip: 'Edit page',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => TrainerEditorScreen(existing: c))),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Row(
            children: [
              TrainerAvatar(trainer: c, radius: 38),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(c.name, style: t.textTheme.headlineSmall)),
                        if (c.verified) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.verified, color: t.colorScheme.primary),
                        ],
                      ],
                    ),
                    Text(c.headline),
                    if (c.location.isNotEmpty) Text(c.location, style: t.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(c.reviews > 0 ? '★ ${c.rating.toStringAsFixed(1)}' : 'New', '${c.reviews} reviews'),
              _Stat('${c.yearsExperience}', 'years'),
              _Stat('${c.clientsCoached}', 'clients'),
              _Stat('€${c.pricePerMonth}', 'per month'),
            ],
          ),
          section('About', [Text(c.bio)]),
          section('Specialties', [
            Wrap(spacing: 6, runSpacing: 6, children: [for (final s in c.specialties) Chip(label: Text(s))]),
          ]),
          section('How coaching works', [
            for (final f in c.formats)
              ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.check), title: Text(f)),
            Text('Languages: ${c.languages.join(', ')}', style: t.textTheme.bodySmall),
          ]),
          section('Certifications', [
            for (final cert in c.certifications)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  cert.verified ? Icons.verified : Icons.hourglass_top,
                  color: cert.verified ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant,
                ),
                title: Text(cert.name),
                subtitle: Text(
                  '${cert.issuer} · ${cert.year} · ${cert.verified ? 'verified by BonniFit' : 'verification pending'}',
                ),
              ),
          ]),
          if (c.results.isNotEmpty)
            section('Client results', [
              for (final r in c.results)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: Text(r),
                ),
            ]),
          section('Posts', [
            if (c.mine)
              OutlinedButton.icon(
                key: const Key('newCoachPost'),
                icon: const Icon(Icons.add_comment_outlined),
                label: const Text('New post'),
                onPressed: () => _newPost(context, ref, c),
              ),
            if (c.posts.isEmpty) Text('No posts yet.', style: t.textTheme.bodySmall),
            for (final p in c.posts)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text(p.text),
                  subtitle: Text(date.format(p.at.toLocal())),
                  trailing: c.mine
                      ? IconButton(
                          tooltip: 'Delete post',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => ref.read(trainersProvider.notifier).removePost(c, p.id),
                        )
                      : null,
                ),
              ),
          ]),
        ],
      ),
      bottomNavigationBar: c.mine
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  key: const Key('requestCoaching'),
                  icon: Icon(requested ? Icons.check : Icons.send),
                  label: Text(
                    requested
                        ? 'Request sent'
                        : c.acceptingClients
                        ? 'Request coaching · €${c.pricePerMonth}/month'
                        : 'Join the waiting list',
                  ),
                  onPressed: requested ? null : () => _request(context, ref, c),
                ),
              ),
            ),
    );
  }

  Future<void> _newPost(BuildContext context, WidgetRef ref, TrainerProfile c) async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New post'),
        content: TextField(
          key: const Key('coachPostText'),
          controller: ctrl,
          autofocus: true,
          maxLines: 5,
          minLines: 3,
          decoration: const InputDecoration(hintText: 'A tip, an offer, free spots, a client story…'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            key: const Key('publishCoachPost'),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Post'),
          ),
        ],
      ),
    );
    if (text != null && text.isNotEmpty) ref.read(trainersProvider.notifier).addPost(c, text);
  }

  Future<void> _request(BuildContext context, WidgetRef ref, TrainerProfile c) async {
    if (!ref.read(accountProvider).canTrack) {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const RequiresRegistrationPage(child: _Registered())));
      if (!context.mounted || !ref.read(accountProvider).canTrack) return;
    }
    String goal = c.specialties.first;
    final msg = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(ctx).bottom + 16),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Request coaching with ${c.name}', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: goal,
                decoration: const InputDecoration(labelText: 'Main goal'),
                items: [for (final s in c.specialties) DropdownMenuItem(value: s, child: Text(s))],
                onChanged: (v) => setSheet(() => goal = v!),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('requestMessage'),
                controller: msg,
                maxLines: 4,
                minLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  hintText: 'Your experience, schedule, injuries, what you want to achieve…',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your coach sees your name and this message. You choose later whether to share your diary, '
                'check-ins and photos.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('sendRequest'),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Send request'),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    ref
        .read(coachingRequestsProvider.notifier)
        .upsert(
          CoachingRequest(
            id: 'req_${DateTime.now().microsecondsSinceEpoch}',
            trainerId: c.id,
            at: DateTime.now().toUtc(),
            goal: goal,
            message: msg.text.trim(),
          ),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request sent. ${c.name.split(' ').first} usually replies within 24 hours.')),
      );
    }
  }
}

/// Closes the registration page as soon as the account is ready.
class _Registered extends StatelessWidget {
  const _Registered();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) Navigator.of(context).maybePop();
    });
    return const Scaffold();
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          Text(label, style: t.textTheme.labelSmall),
        ],
      ),
    );
  }
}

/// Shows [child] once the user is registered; until then the usual
/// "create an account" prompt, as a page with an app bar.
class RequiresRegistrationPage extends ConsumerWidget {
  const RequiresRegistrationPage({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(accountProvider).canTrack) return child;
    return Scaffold(
      appBar: AppBar(),
      body: const RequiresRegistration(feature: 'coaching', child: SizedBox.shrink()),
    );
  }
}

/// Create or edit the user's own coach page.
class TrainerEditorScreen extends ConsumerStatefulWidget {
  const TrainerEditorScreen({super.key, this.existing});
  final TrainerProfile? existing;

  @override
  ConsumerState<TrainerEditorScreen> createState() => _TrainerEditorScreenState();
}

class _TrainerEditorScreenState extends ConsumerState<TrainerEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final TrainerProfile? e = widget.existing;
  late final _name = TextEditingController(text: e?.name ?? ref.read(accountProvider).displayName);
  late final _headline = TextEditingController(text: e?.headline);
  late final _bio = TextEditingController(text: e?.bio);
  late final _location = TextEditingController(text: e?.location);
  late final _years = TextEditingController(text: e == null ? '' : '${e!.yearsExperience}');
  late final _price = TextEditingController(text: e == null ? '' : '${e!.pricePerMonth}');
  late final _results = TextEditingController(text: e?.results.join('\n'));
  late final Set<String> _specialties = {...?e?.specialties};
  late final Set<String> _languages = {...?e?.languages};
  late final Set<String> _formats = {...?e?.formats};
  late final List<Certification> _certs = [...?e?.certifications];
  late String _gender = e?.gender ?? 'female';
  late bool _accepting = e?.acceptingClients ?? true;
  late bool _confirmed = e != null;

  Future<void> _addCert() async {
    final name = TextEditingController(), issuer = TextEditingController(), year = TextEditingController();
    final cert = await showDialog<Certification>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add certification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('certName'),
              controller: name,
              decoration: const InputDecoration(labelText: 'Certificate, e.g. Personal Trainer L3'),
            ),
            TextField(
              key: const Key('certIssuer'),
              controller: issuer,
              decoration: const InputDecoration(labelText: 'Issued by, e.g. ISSA, NASM, ACE'),
            ),
            TextField(
              key: const Key('certYear'),
              controller: year,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Year'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            key: const Key('saveCert'),
            onPressed: () => name.text.trim().isEmpty
                ? null
                : Navigator.pop(
                    ctx,
                    Certification(
                      name: name.text.trim(),
                      issuer: issuer.text.trim(),
                      year: int.tryParse(year.text) ?? DateTime.now().year,
                    ),
                  ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (cert != null) setState(() => _certs.add(cert));
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    String? missing;
    if (_specialties.isEmpty) missing = 'Choose at least one specialty.';
    if (_languages.isEmpty) missing = 'Choose at least one language.';
    if (_certs.isEmpty) missing = 'Add at least one certification.';
    if (!_confirmed) missing = 'Please confirm the declaration at the bottom.';
    if (missing != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(missing)));
      return;
    }
    ref
        .read(trainersProvider.notifier)
        .upsert(
          TrainerProfile(
            id: e?.id ?? 'tr_me',
            name: _name.text.trim(),
            headline: _headline.text.trim(),
            bio: _bio.text.trim(),
            location: _location.text.trim(),
            gender: _gender,
            yearsExperience: int.tryParse(_years.text) ?? 0,
            pricePerMonth: int.tryParse(_price.text) ?? 0,
            specialties: trainerSpecialties.where(_specialties.contains).toList(),
            languages: trainerLanguages.where(_languages.contains).toList(),
            formats: trainerFormats.where(_formats.contains).toList(),
            certifications: _certs,
            results: _results.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
            posts: e?.posts ?? const [],
            acceptingClients: _accepting,
            rating: e?.rating ?? 0,
            reviews: e?.reviews ?? 0,
            clientsCoached: e?.clientsCoached ?? 0,
            mine: true,
          ),
        );
    final nav = Navigator.of(context);
    if (e == null) {
      nav.pushReplacement(MaterialPageRoute(builder: (_) => const TrainerPageScreen(trainerId: 'tr_me')));
    } else {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    String? req(String? v) => (v ?? '').trim().isEmpty ? 'Required' : null;
    Widget chips(Set<String> selected, List<String> options) => Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final o in options)
          FilterChip(
            label: Text(o),
            selected: selected.contains(o),
            onSelected: (v) => setState(() => v ? selected.add(o) : selected.remove(o)),
          ),
      ],
    );
    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(s, style: t.textTheme.titleSmall),
    );
    return Scaffold(
      appBar: AppBar(title: Text(e == null ? 'Become a coach' : 'Edit coach page')),
      body: Form(
        key: _form,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (e == null)
              Text(
                'Your coach page is public: clients see it when they look for online coaching. '
                'We check certificates before the "verified" badge appears.',
                style: t.textTheme.bodySmall,
              ),
            TextFormField(
              key: const Key('coachName'),
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name shown to clients'),
              validator: req,
            ),
            TextFormField(
              key: const Key('coachHeadline'),
              controller: _headline,
              maxLength: 70,
              decoration: const InputDecoration(
                labelText: 'Headline',
                hintText: 'e.g. Glute & fat-loss coach for women',
              ),
              validator: req,
            ),
            TextFormField(
              key: const Key('coachBio'),
              controller: _bio,
              maxLines: 6,
              minLines: 3,
              decoration: const InputDecoration(
                labelText: 'About you',
                hintText: 'Your story, coaching approach, who you work best with',
              ),
              validator: req,
            ),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'City or time zone'),
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('coachYears'),
                    controller: _years,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Years coaching'),
                    validator: req,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: const Key('coachPrice'),
                    controller: _price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Price', suffixText: '€ / month'),
                    validator: req,
                  ),
                ),
              ],
            ),
            label('Gender'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'female', label: Text('Female')),
                ButtonSegment(value: 'male', label: Text('Male')),
                ButtonSegment(value: 'other', label: Text('Other')),
              ],
              selected: {_gender},
              onSelectionChanged: (s) => setState(() => _gender = s.first),
            ),
            label('Specialties'),
            chips(_specialties, trainerSpecialties),
            label('Languages'),
            chips(_languages, trainerLanguages),
            label('What clients get'),
            chips(_formats, trainerFormats),
            label('Certifications'),
            for (final c in _certs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(c.verified ? Icons.verified : Icons.hourglass_top),
                title: Text(c.name),
                subtitle: Text('${c.issuer} · ${c.year}${c.verified ? '' : ' · verification pending'}'),
                trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _certs.remove(c))),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('addCert'),
                icon: const Icon(Icons.add),
                label: const Text('Add certification'),
                onPressed: _addCert,
              ),
            ),
            label('Client results (one per line)'),
            TextFormField(
              controller: _results,
              maxLines: 4,
              minLines: 2,
              decoration: const InputDecoration(hintText: 'e.g. 50+ clients lost 5 kg in 12 weeks'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Accepting new clients'),
              value: _accepting,
              onChanged: (v) => setState(() => _accepting = v),
            ),
            CheckboxListTile(
              key: const Key('coachDeclaration'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _confirmed,
              onChanged: (v) => setState(() => _confirmed = v!),
              title: const Text(
                'I confirm my certifications are genuine, I agree to their verification and to the Coach Terms.',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('publishCoachPage'),
              onPressed: _save,
              child: Text(e == null ? 'Publish my coach page' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
