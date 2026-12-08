import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/profile.dart';
import '../../models/progress.dart';
import '../../data/seed_data.dart';
import '../../services/plan_generator.dart';
import '../../theme.dart';
import '../../widgets/technique_button.dart';
import '../coach/coach_screen.dart' show AiPaywallScreen;
import '../settings/check_in_day.dart';
import '../../services/subscription.dart';

enum _Step {
  goal,
  body,
  measurements,
  activity,
  safety,
  basicsResult,
  targets,
  recovery,
  training,
  workouts,
  nutrition,
  meals,
  plan,
}

/// Two questionnaires in one screen:
/// * basics (at registration): goal, body, measurements, activity – what
///   self-tracking needs; ends with calorie, macro, step and water targets;
///   and offers the AI coach for a personal meal and training plan;
/// * coach intake (after subscribing to the AI coach): focus areas,
///   recovery, training, workout preferences, nutrition, meals – then the
///   coach analyses everything and presents a personal plan.
class QuestionnaireScreen extends ConsumerStatefulWidget {
  const QuestionnaireScreen({super.key, this.coach = false});

  final bool coach;

  @override
  ConsumerState<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends ConsumerState<QuestionnaireScreen> {
  final _pages = PageController();
  int _page = 0;
  late final List<_Step> _steps = widget.coach
      ? [
          if (ref.read(profileProvider) == null) ...[_Step.goal, _Step.body, _Step.measurements, _Step.activity],
          _Step.targets,
          _Step.recovery,
          _Step.training,
          _Step.workouts,
          _Step.nutrition,
          _Step.meals,
          _Step.safety,
          _Step.plan,
        ]
      : const [_Step.goal, _Step.body, _Step.measurements, _Step.activity, _Step.safety, _Step.basicsResult];
  int get _count => _steps.length;
  _Step get _step => _steps[_page];
  final _sexOther = TextEditingController();
  final _targetOther = TextEditingController();
  bool _coachDone = false;

  FitnessGoal? _goal;
  Sex _sex = Sex.female;
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _target = TextEditingController();
  final _waist = TextEditingController();
  final _hips = TextEditingController();
  final _arm = TextEditingController();
  final _thigh = TextEditingController();
  ActivityLevel _activity = ActivityLevel.light;
  double _sleep = 7;
  int _stress = 3;
  Experience _experience = Experience.beginner;
  int _days = 3;
  TrainingPlace _place = TrainingPlace.gym;
  final _placeOther = TextEditingController();
  final _targets = <String>{};
  bool _analysing = false;
  int _analysisStep = 0;
  int _checkInDay = DateTime.sunday;
  DietStyle _diet = DietStyle.omnivore;
  int _meals = 3;
  final _allergies = TextEditingController();
  final _injuries = TextEditingController();
  final _notes = TextEditingController();
  final _trainingTypes = <String>{};
  final _trainingGoals = <String>{};
  String _workoutTime = '';
  int _sessionMinutes = 60;
  final _equipment = <String>{};
  final _avoidExercises = TextEditingController();
  String _firstMeal = '';
  String _lastMeal = '';
  String _hungriest = '';
  final _favourites = TextEditingController();
  String _cooking = '';

  // Safety screening: unanswered until the user chooses.
  Pregnancy? _pregnancy;
  bool? _edHistory;
  final _conditions = <Condition>{};
  bool? _hasConditions;
  final _conditionsOther = TextEditingController();

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    if (p != null) {
      String n(double? v) => v == null ? '' : (v == v.roundToDouble() ? '${v.round()}' : '$v');
      _goal = p.goal;
      _sex = p.sex;
      _age.text = '${p.age}';
      _height.text = n(p.heightCm);
      _weight.text = n(p.weightKg);
      _target.text = n(p.targetWeightKg);
      _activity = p.activity;
      _sleep = p.sleepHours;
      _stress = p.stress;
      _experience = p.experience;
      _days = p.trainingDaysPerWeek;
      _place = p.place;
      _placeOther.text = p.placeOther;
      _targets.addAll(p.targetAreas.where((a) => !a.startsWith('Other: ')));
      final other = p.targetAreas.where((a) => a.startsWith('Other: '));
      if (other.isNotEmpty) {
        _targets.add('Other');
        _targetOther.text = other.first.substring(7);
      }
      _sexOther.text = p.sexOther;
      _coachDone = p.coachIntakeDone;
      _diet = p.diet;
      _meals = p.mealsPerDay;
      _allergies.text = p.allergies;
      _injuries.text = p.injuries;
      _notes.text = p.notes;
      _trainingTypes.addAll(p.trainingTypes);
      _trainingGoals.addAll(p.trainingGoals);
      _workoutTime = p.workoutTime;
      _sessionMinutes = p.sessionMinutes;
      _equipment.addAll(p.equipment);
      _avoidExercises.text = p.exercisesToAvoid;
      _firstMeal = p.firstMealTime;
      _lastMeal = p.lastMealTime;
      _hungriest = p.hungriestTime;
      _favourites.text = p.favouriteFoods;
      _cooking = p.cookingTime;
      if (p.screened) {
        _pregnancy = p.pregnancy;
        _edHistory = p.eatingDisorderHistory;
        _conditions.addAll(p.conditions);
        _hasConditions = p.conditions.isNotEmpty;
        _conditionsOther.text = p.conditionsOther;
      }
    }
  }

  double? _d(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  UserProfile? get _profile {
    final age = int.tryParse(_age.text), h = _d(_height), w = _d(_weight);
    if (_goal == null || age == null || h == null || w == null) return null;
    return UserProfile(
      goal: _goal!,
      sex: _sex,
      age: age,
      heightCm: h,
      weightKg: w,
      targetWeightKg: _d(_target),
      activity: _activity,
      experience: _experience,
      trainingDaysPerWeek: _days,
      place: _place,
      placeOther: _placeOther.text.trim(),
      targetAreas: [
        for (final a in _targets)
          if (a != 'Other') a,
        if (_targets.contains('Other') && _targetOther.text.trim().isNotEmpty) 'Other: ${_targetOther.text.trim()}',
      ],
      sexOther: _sex == Sex.other ? _sexOther.text.trim() : '',
      coachIntakeDone: _coachDone || widget.coach,
      sleepHours: _sleep,
      stress: _stress,
      diet: _diet,
      mealsPerDay: _meals,
      allergies: _allergies.text.trim(),
      injuries: _injuries.text.trim(),
      notes: _notes.text.trim(),
      screened: _screened,
      pregnancy: _sex == Sex.male ? Pregnancy.no : _pregnancy ?? Pregnancy.no,
      eatingDisorderHistory: _edHistory ?? false,
      conditions: _hasConditions == true ? _conditions.toList() : const [],
      conditionsOther: _conditions.contains(Condition.other) ? _conditionsOther.text.trim() : '',
      trainingTypes: _trainingTypes.toList(),
      trainingGoals: _trainingGoals.toList(),
      workoutTime: _workoutTime,
      sessionMinutes: _sessionMinutes,
      // Equipment only matters away from a full gym.
      equipment: _place == TrainingPlace.gym ? const [] : _equipment.toList(),
      exercisesToAvoid: _avoidExercises.text.trim(),
      firstMealTime: _firstMeal,
      lastMealTime: _lastMeal,
      hungriestTime: _hungriest,
      favouriteFoods: _favourites.text.trim(),
      cookingTime: _cooking,
    );
  }

  bool get _screened =>
      (_sex == Sex.male || _pregnancy != null) &&
      _edHistory != null &&
      (_hasConditions == false || (_hasConditions == true && _conditions.isNotEmpty));

  String? get _blocker => switch (_step) {
    _Step.goal when _goal == null => 'Choose your goal',
    _Step.body when int.tryParse(_age.text) == null || _d(_height) == null || _d(_weight) == null =>
      'Enter your age, height and weight',
    _Step.safety when !_screened => 'Please answer each question – it keeps your plan safe',
    _ => null,
  };

  void _next() {
    final b = _blocker;
    if (b != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(b)));
      return;
    }
    FocusScope.of(context).unfocus();
    if (_page == _count - 1) return _finish();
    if (_steps[_page + 1] == _Step.plan) {
      _analyse();
      return;
    }
    _pages.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  static const _analysisSteps = [
    'Calculating your energy needs…',
    'Matching calories and macros to your goal…',
    'Choosing exercises for your target areas…',
    'Building your weekly training split…',
    'Planning cardio and daily steps…',
    'Writing your strategy…',
  ];

  /// The "coach is analysing" moment between the questions and the plan.
  /// Production: this is where the backend AI writes the plan.
  Future<void> _analyse() async {
    setState(() {
      _analysing = true;
      _analysisStep = 0;
    });
    for (var i = 1; i <= _analysisSteps.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      setState(() => _analysisStep = i);
    }
    _checkInDay = ref.read(checkInReminderProvider).weekday;
    // The page view stays mounted under the animation, so it can jump.
    _pages.jumpToPage(_count - 1);
    setState(() => _analysing = false);
  }

  void _finish() {
    _save();
    Navigator.of(context).pop();
  }

  /// End of the basics: save them, then the AI coach – the paywall, or the
  /// coach questions straight away if already subscribed.
  void _toCoach() {
    _save();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            ref.read(accountProvider).premium ? const QuestionnaireScreen(coach: true) : const AiPaywallScreen(),
      ),
    );
  }

  void _save() {
    final p = _profile!;
    final plan = generatePlan(p);
    ref.read(profileProvider.notifier).set(p);
    ref.read(goalsProvider.notifier).set(plan.goals);
    ref
        .read(activityGoalsProvider.notifier)
        .set(
          ActivityGoals(
            steps: plan.steps,
            waterMl: plan.waterMl,
            workoutsPerWeek: widget.coach ? p.trainingDaysPerWeek : ref.read(activityGoalsProvider).workoutsPerWeek,
            cardioMinutesPerWeek: widget.coach
                ? plan.cardioMinutesPerWeek
                : ref.read(activityGoalsProvider).cardioMinutesPerWeek,
          ),
        );
    if (widget.coach) {
      final r = ref.read(checkInReminderProvider);
      ref
          .read(checkInReminderProvider.notifier)
          .set(CheckInReminder(enabled: true, weekday: _checkInDay, hour: r.hour, minute: r.minute));
    }
    final today = dateOnly(DateTime.now());
    final checkIns = ref.read(checkInsProvider.notifier);
    if (!ref.read(checkInsProvider).any((c) => c.date == today)) {
      checkIns.upsert(
        CheckIn(
          id: newId('checkin'),
          date: today,
          weightKg: p.weightKg,
          waistCm: _d(_waist),
          hipsCm: _d(_hips),
          armCm: _d(_arm),
          thighCm: _d(_thigh),
          sleep: (_sleep / 2).round().clamp(1, 5),
          stress: _stress,
          notes: 'Starting point (from the questionnaire)',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _page == _count - 1
              ? (widget.coach ? 'Your plan' : 'Your targets')
              : '${widget.coach ? 'Coach' : 'About you'} · ${_page + 1}/${_count - 1}',
        ),
        actions: [
          TextButton(
            key: const Key('skipQuestionnaire'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Skip for now'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (_page + 1) / _count),
        ),
      ),
      // The action bar sits in the body so it rides above the keyboard
      // (number pads on iOS have no return key).
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final st in _steps)
                      switch (st) {
                        _Step.goal => _goalPage(t),
                        _Step.body => _bodyPage(),
                        _Step.measurements => _measurementsPage(),
                        _Step.activity => _activityPage(),
                        _Step.safety => _safetyPage(),
                        _Step.basicsResult => _basicsResultPage(t),
                        _Step.targets => _targetsPage(),
                        _Step.recovery => _recoveryPage(),
                        _Step.training => _trainingPage(),
                        _Step.workouts => _workoutsPage(),
                        _Step.nutrition => _nutritionPage(),
                        _Step.meals => _mealsPage(),
                        _Step.plan => _resultPage(t),
                      },
                  ],
                ),
                if (_analysing)
                  Positioned.fill(
                    child: ColoredBox(color: t.colorScheme.surface, child: _analysisView(t)),
                  ),
              ],
            ),
          ),
          _analysing
              ? const SizedBox.shrink()
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Row(
                      children: [
                        if (_page > 0 && _page < _count - 1)
                          TextButton(
                            onPressed: () => _pages.previousPage(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                            ),
                            child: const Text('Back'),
                          ),
                        const Spacer(),
                        FilledButton(
                          key: const Key('questionnaireNext'),
                          onPressed: _next,
                          child: Text(_page == _count - 1 ? 'Save and start 🚀' : 'Next'),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _section(String title, String subtitle, List<Widget> children) => ListView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.all(20),
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 4),
      Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 20),
      ...children,
    ],
  );

  Widget _num(TextEditingController c, String label, String unit, {bool integer = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c,
      keyboardType: TextInputType.numberWithOptions(decimal: !integer),
      decoration: InputDecoration(labelText: label, suffixText: unit),
    ),
  );

  Widget _choice<T>(T value, T group, String title, String? subtitle, ValueChanged<T> onTap, {IconData? icon}) {
    final selected = value == group;
    final cs = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? cs.primary : Colors.transparent, width: 2),
      ),
      child: ListTile(
        leading: icon == null ? null : Icon(icon, color: selected ? cs.primary : null),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: selected ? Icon(Icons.check_circle, color: cs.primary) : null,
        onTap: () => setState(() => onTap(value)),
      ),
    );
  }

  /// [selectedOverride] lets nothing be selected yet (unanswered questions).
  Widget _chips<T>(
    List<T> values,
    T selected,
    String Function(T) label,
    ValueChanged<T> onSelected, {
    T? selectedOverride,
    String? keyPrefix,
  }) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in values)
        ChoiceChip(
          key: keyPrefix == null ? null : Key('${keyPrefix}_$v'),
          label: Text(label(v)),
          selected: keyPrefix == null ? v == selected : v == selectedOverride,
          onSelected: (_) => setState(() => onSelected(v)),
        ),
    ],
  );

  Widget _goalPage(ThemeData t) => _section('What\'s your goal?', 'Your coach builds your plan and macros around it.', [
    for (final g in FitnessGoal.values)
      _choice(
        g,
        _goal,
        g.label,
        g.description,
        (v) => _goal = v,
        icon: switch (g) {
          FitnessGoal.loseFat => Icons.local_fire_department,
          FitnessGoal.recomposition => Icons.autorenew,
          FitnessGoal.leanGain => Icons.trending_up,
          FitnessGoal.bulk => Icons.fitness_center,
          FitnessGoal.maintain => Icons.balance,
          FitnessGoal.competitionPrep => Icons.emoji_events,
        },
      ),
  ]);

  Widget _bodyPage() => _section('Your body today', 'Used to calculate your energy needs.', [
    _chips(
      Sex.values,
      _sex,
      (s) => switch (s) {
        Sex.female => 'Female',
        Sex.male => 'Male',
        Sex.other => 'Other',
      },
      (v) => _sex = v,
    ),
    if (_sex == Sex.other) ...[
      const SizedBox(height: 12),
      TextField(
        key: const Key('sexOther'),
        controller: _sexOther,
        decoration: const InputDecoration(labelText: 'How do you describe yourself? (optional)'),
      ),
    ],
    const SizedBox(height: 16),
    _num(_age, 'Age', 'years', integer: true),
    _num(_height, 'Height', 'cm'),
    _num(_weight, 'Current weight', 'kg'),
    _num(_target, 'Target weight (optional)', 'kg'),
  ]);

  Widget _measurementsPage() => _section(
    'Measurements',
    'Optional, but the best way to see fat loss and muscle gain. Measure at the widest point, relaxed.',
    [
      _num(_waist, 'Waist (at the navel)', 'cm'),
      _num(_hips, 'Hips (widest point of the glutes)', 'cm'),
      _num(_arm, 'Upper arm (relaxed)', 'cm'),
      _num(_thigh, 'Thigh (widest point)', 'cm'),
    ],
  );

  Widget _activityPage() => _section('Daily activity', 'Outside of workouts – used for your calorie target.', [
    for (final a in ActivityLevel.values) _choice(a, _activity, a.label, a.description, (v) => _activity = v),
  ]);

  Widget _recoveryPage() => _section('Recovery', 'Sleep and stress change how your coach plans training and food.', [
    Text('Sleep: ${_sleep.toStringAsFixed(1)} h per night', style: Theme.of(context).textTheme.titleSmall),
    Slider(value: _sleep, min: 4, max: 10, divisions: 12, onChanged: (v) => setState(() => _sleep = v)),
    Text('Stress level: $_stress / 5', style: Theme.of(context).textTheme.titleSmall),
    Slider(
      value: _stress.toDouble(),
      min: 1,
      max: 5,
      divisions: 4,
      onChanged: (v) => setState(() => _stress = v.round()),
    ),
  ]);

  Widget _yesNo(Key key, bool? value, ValueChanged<bool> onChanged) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: SegmentedButton<bool>(
      key: key,
      emptySelectionAllowed: true,
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: false, label: Text('No')),
        ButtonSegment(value: true, label: Text('Yes')),
      ],
      selected: {?value},
      onSelectionChanged: (v) {
        if (v.isNotEmpty) setState(() => onChanged(v.first));
      },
    ),
  );

  Widget _safetyPage() {
    final t = Theme.of(context).textTheme;
    return _section(
      'Your health and safety',
      'A few private questions so we never suggest a plan that could harm you. Your answers stay on this phone '
          'unless you have cloud backup.',
      [
        if (_sex != Sex.male) ...[
          Text('Are you pregnant, breastfeeding or trying to conceive?', style: t.titleSmall),
          const SizedBox(height: 8),
          _chips(
            Pregnancy.values,
            _pregnancy ?? Pregnancy.values.first,
            (p) => p.label,
            (v) => _pregnancy = v,
            selectedOverride: _pregnancy,
            keyPrefix: 'preg',
          ),
          const SizedBox(height: 16),
        ],
        Text('Have you ever had an eating disorder (e.g. anorexia, bulimia, binge eating)?', style: t.titleSmall),
        const SizedBox(height: 8),
        _yesNo(const Key('edHistory'), _edHistory, (v) => _edHistory = v),
        Text('Do you have a medical condition that affects diet or exercise?', style: t.titleSmall),
        const SizedBox(height: 8),
        _yesNo(const Key('hasConditions'), _hasConditions, (v) {
          _hasConditions = v;
          if (!v) _conditions.clear();
        }),
        if (_hasConditions == true) ...[
          for (final c in Condition.values)
            CheckboxListTile(
              key: Key('cond_${c.name}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _conditions.contains(c),
              title: Text(c.label),
              onChanged: (v) => setState(() => v! ? _conditions.add(c) : _conditions.remove(c)),
            ),
          if (_conditions.contains(Condition.other))
            TextField(
              controller: _conditionsOther,
              decoration: const InputDecoration(labelText: 'Which condition?'),
            ),
        ],
        const SizedBox(height: 8),
        Text(
          'This app gives general fitness guidance, not medical advice. If anything here applies to you, check your '
          'plan with a doctor or dietitian.',
          style: t.bodySmall,
        ),
      ],
    );
  }

  /// The safety notes on top of a plan.
  Widget _safetyNotes(StarterPlan plan, ThemeData t) {
    if (!plan.safety.limited) return const SizedBox.shrink();
    return Card(
      key: const Key('safetyNotes'),
      color: t.colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.health_and_safety, color: t.colorScheme.onTertiaryContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    plan.safety.seeProfessional
                        ? 'Please check this plan with your doctor'
                        : 'Adjusted for your safety',
                    style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.onTertiaryContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final n in plan.safety.notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $n', style: TextStyle(color: t.colorScheme.onTertiaryContainer)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _basicsResultPage(ThemeData t) {
    final p = _profile;
    if (p == null) return const SizedBox();
    final plan = generatePlan(p);
    final g = plan.goals;
    Widget macro(String label, String value, Color c) => Expanded(
      child: Column(
        children: [
          Text(value, style: t.textTheme.headlineSmall?.copyWith(color: c)),
          Text(label, style: t.textTheme.labelMedium),
        ],
      ),
    );
    return _section('Your daily targets', '${p.goal.label} · maintenance ≈ ${p.tdee.round()} kcal', [
      _safetyNotes(plan, t),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('${g.kcal.round()}', style: t.textTheme.headlineLarge?.copyWith(color: AppColors.pink)),
              const Text('kcal per day'),
              const SizedBox(height: 16),
              Row(
                children: [
                  macro('protein', '${g.protein.round()} g', AppColors.protein),
                  macro('carbs', '${g.carbs.round()} g', AppColors.carbs),
                  macro('fat', '${g.fat.round()} g', AppColors.fat),
                ],
              ),
              const SizedBox(height: 12),
              Text('${plan.steps} steps · ${(plan.waterMl / 1000).toStringAsFixed(1)} L water a day'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'You can now log food, train, do weekly check-ins and export progress reports. '
        'Change these targets any time in Settings.',
      ),
      const SizedBox(height: 12),
      if (!(ref.watch(profileProvider)?.coachIntakeDone ?? false)) _coachOffer(t),
    ]);
  }

  /// The AI coach offer at the end of the basics.
  Widget _coachOffer(ThemeData t) {
    final premium = ref.watch(accountProvider).premium;
    return Card(
      key: const Key('coachOffer'),
      color: t.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text('Want a plan built around you?', style: t.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'With the AI coach you answer a few more questions – your workouts, schedule, meal times and favourite '
              'foods – and get a starting plan made for you. Then the coach reviews every check-in and adjusts it.',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('toAiCoach'),
              icon: const Icon(Icons.auto_awesome),
              label: Text(
                premium
                    ? 'Continue with my coach questions'
                    : 'Get my AI plan – ${ref.watch(subscriptionProvider).displayPrice} / month',
              ),
              onPressed: _toCoach,
            ),
          ],
        ),
      ),
    );
  }

  Widget _trainingPage() => _section('Training', 'So your programme fits your level and schedule.', [
    for (final e in Experience.values) _choice(e, _experience, e.label, e.description, (v) => _experience = v),
    const SizedBox(height: 16),
    Text('Training days per week: $_days', style: Theme.of(context).textTheme.titleSmall),
    Slider(value: _days.toDouble(), min: 1, max: 7, divisions: 6, onChanged: (v) => setState(() => _days = v.round())),
    Text('Where do you train?', style: Theme.of(context).textTheme.titleSmall),
    const SizedBox(height: 8),
    _chips(
      TrainingPlace.values,
      _place,
      (p) => switch (p) {
        TrainingPlace.gym => 'Gym',
        TrainingPlace.home => 'Home',
        TrainingPlace.both => 'Both',
        TrainingPlace.other => 'Other',
      },
      (v) => _place = v,
    ),
    if (_place == TrainingPlace.other) ...[
      const SizedBox(height: 12),
      TextField(
        key: const Key('placeOther'),
        controller: _placeOther,
        decoration: const InputDecoration(labelText: 'Where? (e.g. outdoors, studio classes, hotel gyms)'),
      ),
    ],
  ]);

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _multi(List<String> options, Set<String> selected, String keyPrefix) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final o in options)
        FilterChip(
          key: Key('${keyPrefix}_$o'),
          label: Text(o),
          selected: selected.contains(o),
          onSelected: (on) => setState(() => on ? selected.add(o) : selected.remove(o)),
        ),
    ],
  );

  /// One answer or none; tapping the chosen one again clears it.
  Widget _single(List<String> options, String selected, ValueChanged<String> onChanged, String keyPrefix) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final o in options)
        ChoiceChip(
          key: Key('${keyPrefix}_$o'),
          label: Text(o),
          selected: selected == o,
          onSelected: (on) => setState(() => onChanged(on ? o : '')),
        ),
    ],
  );

  Widget _workoutsPage() {
    final weekly = _days * _sessionMinutes;
    final hours = weekly ~/ 60, mins = weekly % 60;
    return _section('Your workouts', 'So your coach builds sessions you enjoy and can fit into your week.', [
      _label('What kind of training do you like? (choose any)'),
      _multi(trainingTypeOptions, _trainingTypes, 'type'),
      _label('What do you want to achieve with training? (choose any)'),
      _multi(trainingGoalOptions, _trainingGoals, 'aim'),
      _label('When do you usually work out?'),
      _single(workoutTimeOptions, _workoutTime, (v) => _workoutTime = v, 'when'),
      _label('Time per workout: $_sessionMinutes min'),
      Slider(
        key: const Key('sessionMinutes'),
        value: _sessionMinutes.toDouble(),
        min: 15,
        max: 120,
        divisions: 7,
        label: '$_sessionMinutes min',
        onChanged: (v) => setState(() => _sessionMinutes = v.round()),
      ),
      Text(
        'That\'s about ${hours > 0 ? '$hours h ' : ''}${mins > 0 ? '$mins min ' : ''}a week over $_days '
        '${_days == 1 ? 'day' : 'days'} (change days on the previous page).',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (_place != TrainingPlace.gym) ...[
        _label('What equipment do you have? (choose any)'),
        _multi(equipmentOptions, _equipment, 'kit'),
      ],
      const SizedBox(height: 16),
      TextField(
        key: const Key('avoidExercises'),
        controller: _avoidExercises,
        decoration: const InputDecoration(
          labelText: 'Exercises to avoid (optional)',
          hintText: 'Ones you can\'t do or don\'t like',
        ),
      ),
    ]);
  }

  Widget _timeTile(String title, String value, ValueChanged<String> onChanged, String key, TimeOfDay initial) {
    String fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return ListTile(
      key: Key(key),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.schedule),
      title: Text(title),
      trailing: Text(
        value.isEmpty
            ? 'Set'
            : TimeOfDay(hour: int.parse(value.split(':')[0]), minute: int.parse(value.split(':')[1])).format(context),
        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
      ),
      onTap: () async {
        final parts = value.split(':');
        final now = value.isEmpty ? initial : TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        final picked = await showTimePicker(context: context, initialTime: now);
        if (picked != null) setState(() => onChanged(fmt(picked)));
      },
    );
  }

  Widget _mealsPage() => _section('Your meals', 'So your coach\'s food advice fits your day and the food you love.', [
    Text('You eat $_meals meals a day (change it on the previous page).', style: Theme.of(context).textTheme.bodySmall),
    _label('When do you usually eat?'),
    _timeTile('First meal', _firstMeal, (v) => _firstMeal = v, 'firstMeal', const TimeOfDay(hour: 8, minute: 0)),
    _timeTile('Last meal', _lastMeal, (v) => _lastMeal = v, 'lastMeal', const TimeOfDay(hour: 20, minute: 0)),
    _label('When are you hungriest?'),
    _single(hungriestOptions, _hungriest, (v) => _hungriest = v, 'hungry'),
    _label('How much time do you have to cook?'),
    _single(cookingTimeOptions, _cooking, (v) => _cooking = v, 'cook'),
    const SizedBox(height: 16),
    TextField(
      key: const Key('favouriteFoods'),
      controller: _favourites,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Favourite foods to include',
        hintText: 'e.g. salmon, Greek yoghurt, rice, berries, dark chocolate',
      ),
    ),
  ]);

  Widget _targetsPage() =>
      _section('Your focus areas', 'Pick everything you want to work on – your coach prioritises them.', [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in [...targetAreaOptions, 'Other'])
              FilterChip(
                label: Text(a),
                selected: _targets.contains(a),
                onSelected: (on) => setState(() => on ? _targets.add(a) : _targets.remove(a)),
              ),
          ],
        ),
        if (_targets.contains('Other')) ...[
          const SizedBox(height: 12),
          TextField(
            key: const Key('targetOther'),
            controller: _targetOther,
            decoration: const InputDecoration(labelText: 'What else do you want to work on?'),
          ),
        ],
      ]);

  Widget _analysisView(ThemeData t) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (final (i, c) in [AppColors.pink, AppColors.lime, AppColors.blue].indexed)
                  SizedBox(
                    width: 120 - i * 28.0,
                    height: 120 - i * 28.0,
                    child: CircularProgressIndicator(strokeWidth: 8, color: c, strokeCap: StrokeCap.round),
                  ),
                Icon(Icons.auto_awesome, color: t.colorScheme.primary),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Your coach is building your plan', style: t.textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          for (var i = 0; i < _analysisSteps.length; i++)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: i <= _analysisStep ? 1 : 0.25,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      i < _analysisStep ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 18,
                      color: i < _analysisStep ? t.colorScheme.secondary : null,
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: Text(_analysisSteps[i])),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _nutritionPage() => _section('Nutrition & health', 'Anything your coach should know.', [
    Text('Eating style', style: Theme.of(context).textTheme.titleSmall),
    const SizedBox(height: 8),
    _chips(DietStyle.values, _diet, (d) => '${d.name[0].toUpperCase()}${d.name.substring(1)}', (v) => _diet = v),
    const SizedBox(height: 16),
    Text('Meals per day: $_meals', style: Theme.of(context).textTheme.titleSmall),
    Slider(
      value: _meals.toDouble(),
      min: 2,
      max: 7,
      divisions: 5,
      onChanged: (v) => setState(() => _meals = v.round()),
    ),
    TextField(
      controller: _allergies,
      decoration: const InputDecoration(labelText: 'Allergies or foods you avoid'),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _injuries,
      decoration: const InputDecoration(labelText: 'Injuries, pain or medical conditions'),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _notes,
      maxLines: 3,
      decoration: const InputDecoration(labelText: 'Anything else? (e.g. competition date, past diets)'),
    ),
  ]);

  Widget _resultPage(ThemeData t) {
    final p = _profile;
    if (p == null) return const SizedBox();
    final plan = generatePlan(p);
    final g = plan.goals;
    Widget macro(String label, String value, Color c) => Expanded(
      child: Column(
        children: [
          Text(value, style: t.textTheme.headlineSmall?.copyWith(color: c)),
          Text(label, style: t.textTheme.labelMedium),
        ],
      ),
    );
    Widget card(IconData icon, String title, List<Widget> children) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: t.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: t.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
    final routines = ref.watch(routinesProvider);
    return _section('Your starting plan', '${p.goal.label} · ${p.trainingDaysPerWeek} training days a week', [
      _safetyNotes(plan, t),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('${g.kcal.round()}', style: t.textTheme.headlineLarge?.copyWith(color: AppColors.pink)),
              const Text('kcal per day'),
              const SizedBox(height: 16),
              Row(
                children: [
                  macro('protein', '${g.protein.round()} g', AppColors.protein),
                  macro('carbs', '${g.carbs.round()} g', AppColors.carbs),
                  macro('fat', '${g.fat.round()} g', AppColors.fat),
                ],
              ),
              const SizedBox(height: 8),
              Text('Maintenance ≈ ${p.tdee.round()} kcal', style: t.textTheme.labelSmall),
            ],
          ),
        ),
      ),
      card(Icons.today, 'Daily targets', [
        Text('${plan.steps} steps · ${(plan.waterMl / 1000).toStringAsFixed(1)} L water'),
      ]),
      card(Icons.directions_run, 'Cardio', [Text(plan.cardio)]),
      card(Icons.fitness_center, 'Training', [
        Text(plan.split),
        const SizedBox(height: 8),
        Text('Key exercises for you', style: t.textTheme.labelLarge),
        for (final id in plan.focusExercises)
          Row(
            children: [
              TechniqueButton(exercise: exerciseById(id), compact: true),
              Expanded(child: Text(exerciseById(id).name)),
            ],
          ),
        for (final progId in plan.programmes)
          () {
            final prog = freeProgrammes.firstWhere((x) => x.id == progId);
            final added = prog.workouts.every((w) => routines.any((r) => r.id == w.id));
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton.icon(
                icon: Icon(added ? Icons.check : Icons.add),
                label: Text(added ? '${prog.title} added' : 'Add free programme: ${prog.title}'),
                onPressed: added
                    ? null
                    : () {
                        for (final w in prog.workouts) {
                          ref.read(routinesProvider.notifier).upsert(w);
                        }
                      },
              ),
            );
          }(),
      ]),
      card(Icons.flag, 'Strategy', [
        for (final line in plan.strategy)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.bolt, size: 18, color: t.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(child: Text(line)),
              ],
            ),
          ),
      ]),
      card(Icons.event_repeat, 'Weekly check-in day', [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var d = 1; d <= 7; d++)
              ChoiceChip(
                label: Text(weekdays[d - 1].substring(0, 3)),
                selected: _checkInDay == d,
                onSelected: (_) => setState(() => _checkInDay = d),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'You get a reminder that day. With the AI coach subscription, your coach reviews your check-in automatically once it\'s complete.',
          style: t.textTheme.bodySmall,
        ),
      ]),
      const SizedBox(height: 8),
      Text(
        'Your coach reviews this every week from your check-ins and adjusts it. You can change targets any time in Settings.',
        style: t.textTheme.bodySmall,
      ),
    ]);
  }
}
