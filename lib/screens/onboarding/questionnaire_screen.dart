import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../models/profile.dart';
import '../../models/progress.dart';
import '../../theme.dart';

/// Onboarding questionnaire: goal, body, lifestyle, training and nutrition.
/// Sets the starting macro goals and the first check-in, and gives the AI
/// coach what it needs to plan workouts and adjust macros.
class QuestionnaireScreen extends ConsumerStatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  ConsumerState<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends ConsumerState<QuestionnaireScreen> {
  final _pages = PageController();
  int _page = 0;
  static const _count = 7;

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
  DietStyle _diet = DietStyle.omnivore;
  int _meals = 3;
  final _allergies = TextEditingController();
  final _injuries = TextEditingController();
  final _notes = TextEditingController();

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
      _diet = p.diet;
      _meals = p.mealsPerDay;
      _allergies.text = p.allergies;
      _injuries.text = p.injuries;
      _notes.text = p.notes;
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
      sleepHours: _sleep,
      stress: _stress,
      diet: _diet,
      mealsPerDay: _meals,
      allergies: _allergies.text.trim(),
      injuries: _injuries.text.trim(),
      notes: _notes.text.trim(),
    );
  }

  String? get _blocker => switch (_page) {
    0 when _goal == null => 'Choose your goal',
    1 when int.tryParse(_age.text) == null || _d(_height) == null || _d(_weight) == null =>
      'Enter your age, height and weight',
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
    _pages.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  void _finish() {
    final p = _profile!;
    ref.read(profileProvider.notifier).set(p);
    ref.read(goalsProvider.notifier).set(p.recommendedGoals());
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
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('About you · ${_page + 1}/$_count'),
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
      body: PageView(
        controller: _pages,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (i) => setState(() => _page = i),
        children: [
          _goalPage(t),
          _bodyPage(),
          _measurementsPage(),
          _lifestylePage(),
          _trainingPage(),
          _nutritionPage(),
          _resultPage(t),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              if (_page > 0)
                TextButton(
                  onPressed: () =>
                      _pages.previousPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic),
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
    );
  }

  Widget _section(String title, String subtitle, List<Widget> children) => ListView(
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

  Widget _chips<T>(List<T> values, T selected, String Function(T) label, ValueChanged<T> onSelected) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in values)
        ChoiceChip(label: Text(label(v)), selected: v == selected, onSelected: (_) => setState(() => onSelected(v))),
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
    _chips(Sex.values, _sex, (s) => s == Sex.female ? 'Female' : 'Male', (v) => _sex = v),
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

  Widget _lifestylePage() =>
      _section('Daily life', 'Recovery and activity outside the gym matter as much as training.', [
        for (final a in ActivityLevel.values) _choice(a, _activity, a.label, a.description, (v) => _activity = v),
        const SizedBox(height: 16),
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
      },
      (v) => _place = v,
    ),
  ]);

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
    final g = p.recommendedGoals();
    Widget macro(String label, String value, Color c) => Expanded(
      child: Column(
        children: [
          Text(value, style: t.textTheme.headlineSmall?.copyWith(color: c)),
          Text(label, style: t.textTheme.labelMedium),
        ],
      ),
    );
    return _section('Your starting plan', '${p.goal.label} · ${p.trainingDaysPerWeek} training days a week', [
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
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'Based on your maintenance of about ${p.tdee.round()} kcal. Your coach reviews this every week from '
        'your check-ins and adjusts it. You can also change it any time in Settings.',
      ),
    ]);
  }
}
