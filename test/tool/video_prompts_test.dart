// Writes docs/technique_video_prompts.md: one athlete prompt and one Bonnie
// prompt per movement in the exercise library, with the working muscles.
//
//   flutter test test/tool/video_prompts_test.dart --dart-define=OUT=docs/technique_video_prompts.md
//
// Without OUT it only checks that every movement gets both prompts.
import 'dart:io';

import 'package:fitness_app/data/exercise_catalog.dart';
import 'package:fitness_app/data/seed_data.dart';
import 'package:fitness_app/models/workout.dart';
import 'package:fitness_app/widgets/technique/muscles.dart';
import 'package:flutter_test/flutter_test.dart';

/// Where each muscle is, in words a video model can place.
const _where = <Muscle, String>{
  Muscle.chest: 'chest (pectoral muscles)',
  Muscle.frontDelts: 'front of the shoulders (front deltoids)',
  Muscle.sideDelts: 'outer caps of the shoulders (side deltoids)',
  Muscle.rearDelts: 'back of the shoulders (rear deltoids)',
  Muscle.traps: 'upper back between the neck and shoulders (trapezius)',
  Muscle.upperBack: 'middle of the upper back between the shoulder blades (rhomboids and mid traps)',
  Muscle.lats: 'wide muscles down the sides of the back under the armpits (latissimus dorsi)',
  Muscle.lowerBack: 'two columns along the lower spine (spinal erectors)',
  Muscle.biceps: 'front of the upper arms (biceps)',
  Muscle.triceps: 'back of the upper arms (triceps)',
  Muscle.forearms: 'forearms',
  Muscle.abs: 'front of the belly (rectus abdominis, the six-pack)',
  Muscle.obliques: 'sides of the waist (obliques)',
  Muscle.glutes: 'buttocks (gluteus maximus)',
  Muscle.abductors: 'upper outer hips just below the waistband (gluteus medius)',
  Muscle.adductors: 'inner thighs (adductors)',
  Muscle.quads: 'front of the thighs (quadriceps)',
  Muscle.hamstrings: 'back of the thighs (hamstrings)',
  Muscle.calves: 'calves on the back of the lower legs',
};

String _list(Iterable<Muscle> m) {
  final w = m.map((e) => _where[e]!).toList();
  if (w.length <= 1) return w.join();
  return '${w.sublist(0, w.length - 1).join(', ')} and ${w.last}';
}

String _sentence(String s) {
  final t = s.trim();
  return t.endsWith('.') ? t : '$t.';
}

String _equipmentSet(Exercise e, {bool bonnie = false}) {
  final q = e.equipment.toLowerCase();
  if (q.contains('bodyweight') || q.isEmpty) return 'Bodyweight only, on an exercise mat where needed.';
  return 'Equipment: ${e.equipment.toLowerCase()}, realistic gym equipment${bonnie ? ' scaled to her size' : ''}.';
}

String _motion(Exercise e, {bool bonnie = false}) => e.timed
    ? '${bonnie ? 'She' : 'It'} holds the position steadily for the whole clip, breathing calmly, body perfectly still.'
    : 'Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back '
          'under control. Natural, human weight and speed, no bouncing.';

String _glow(Exercise e, MuscleTargets? m, {required bool bonnie}) {
  if (m == null) return '';
  final on = bonnie ? ', shining softly through the fur' : '';
  final red =
      'Working muscles: ${_list(m.primary)}, highlighted in glowing red (#E0362C) in the exact shape of '
      'the real muscles$on.';
  final orange = m.secondary.isEmpty ? '' : ' Helping muscles: ${_list(m.secondary)}, in a softer orange (#F08A4B).';
  final pulse = e.timed
      ? ' The glow stays steady and strong for the whole hold.'
      : ' The red gets brighter during the effort of each repetition and calmer on the way back.';
  final rest = bonnie ? '' : ' Every other muscle stays plain matte grey.';
  return '$red$orange$pulse$rest';
}

String athletePrompt(Exercise e, MuscleTargets? m) =>
    'Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure '
    'with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly '
    'defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black '
    'gradient background (#16121C) and a subtle magenta rim light (#E84A9A). ${_equipmentSet(e)} '
    'The figure performs the exercise "${e.name}" with perfect technique: '
    '${_sentence(e.instructions)} ${_motion(e)} ${_glow(e, m, bonnie: false)} The camera makes one slow, '
    'smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted '
    'muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, '
    'no text, no labels, no music.';

String bonniePrompt(Exercise e, MuscleTargets? m) =>
    'Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, '
    'apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank '
    'top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, '
    'soft daylight, shallow depth of field). ${_equipmentSet(e, bonnie: true)} She performs the exercise '
    '"${e.name}" with perfect technique: ${_sentence(e.instructions)} ${_motion(e, bonnie: true)} '
    '${_glow(e, m, bonnie: true)} The camera makes one slow, smooth 360° orbit around her at hip height, so '
    'the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, '
    'no cuts, no text, no music.';

const _negativeAthlete =
    'cartoon, low-poly, extra or missing limbs, twisted joints, wrong equipment, rounded back, knees caving '
    'in, bouncing, red on the wrong muscles, blood, gore, skinless horror look, face details, text, labels, '
    'watermark, logo.';

const _negativeBonnie =
    'extra limbs, human hands or face, distorted paws, wrong equipment, rounded back, bouncing, other '
    'animals, people, text, watermark, logo.';

String buildDocument() {
  final b = StringBuffer();
  final own = exerciseLibrary.where((e) => e.demoAs == null).toList()
    ..sort(
      (a, c) => a.muscleGroup == c.muscleGroup ? a.name.compareTo(c.name) : a.muscleGroup.compareTo(c.muscleGroup),
    );
  final variants = <String, List<Exercise>>{};
  for (final e in exerciseLibrary.where((e) => e.demoAs != null)) {
    variants.putIfAbsent(e.demoAs!, () => []).add(e);
  }
  b.writeln('# Technique videos – AI video prompts');
  b.writeln();
  b.writeln(
    'Two clips per movement: an **athlete** with the working muscles lit up in red (helpers in orange), '
    'and **Bonnie** doing the same exercise. The app plays them in the technique viewer, where an athlete '
    'clip replaces the mannequin and a Bonnie clip replaces it entirely; it falls back to the 3D demonstrator while a clip is missing.',
  );
  b.writeln();
  b.writeln(
    '${own.length} movements cover all ${exerciseLibrary.length} exercises in the library '
    '(variants such as dumbbell versions reuse the clip of their main movement).',
  );
  b.writeln();
  b.writeln('## How to produce them');
  b.writeln();
  b.writeln('1. Use a text-to-video or image-to-video model (for example Veo, Kling, Runway or Sora).');
  b.writeln(
    '2. **Athlete:** paste the athlete prompt as it is. For a consistent look across all clips, '
    'generate one still of the grey athlete first and give it as the reference image every time.',
  );
  b.writeln(
    '3. **Bonnie:** give a few real photos of Bonnie (or the app icon) as the reference image, so it is '
    'really her, then paste the Bonnie prompt.',
  );
  b.writeln('4. Add the negative prompt if the tool has a field for it.');
  b.writeln(
    '5. Check the clip: correct technique, red on the right muscles, no extra limbs, smooth loop. '
    'Regenerate anything that looks wrong; technique errors teach users bad habits.',
  );
  b.writeln(
    '6. Export H.264 MP4, 1080×1350 (4:5), 6–10 s, no audio. Name it exactly as listed '
    '(`<id>_athlete.mp4`, `<id>_bonnie.mp4`), put it in `assets/technique/` and rebuild the app.',
  );
  b.writeln();
  b.writeln('**Negative prompt, athlete:** $_negativeAthlete');
  b.writeln();
  b.writeln('**Negative prompt, Bonnie:** $_negativeBonnie');
  b.writeln();
  b.writeln('## Colours');
  b.writeln();
  b.writeln('| What | Colour |');
  b.writeln('|---|---|');
  b.writeln('| Working muscles | red #E0362C |');
  b.writeln('| Helping muscles | orange #F08A4B |');
  b.writeln('| Athlete background | deep plum #16121C with magenta rim light #E84A9A |');
  b.writeln();
  String? group;
  for (final e in own) {
    if (e.muscleGroup != group) {
      group = e.muscleGroup;
      b.writeln('## $group');
      b.writeln();
    }
    final m = musclesFor(e.id, e.demoId);
    b.writeln('### ${e.name}');
    b.writeln();
    b.writeln('Files: `${e.id}_athlete.mp4`, `${e.id}_bonnie.mp4` · Equipment: ${e.equipment}');
    b.writeln();
    if (m != null) {
      b.writeln(
        'Working (red): ${m.primary.map((x) => x.label).join(', ')}'
        '${m.secondary.isEmpty ? '' : ' · Helping (orange): ${m.secondary.map((x) => x.label).join(', ')}'}',
      );
      b.writeln();
    }
    final v = variants[e.id];
    if (v != null && v.isNotEmpty) {
      b.writeln('Also used for: ${v.map((x) => x.name).join(', ')}');
      b.writeln();
    }
    final cues = variationsOf(e);
    if (cues.isNotEmpty) {
      b.writeln('Set-up notes for the reviewer: ${cues.join(' ')}');
      b.writeln();
    }
    b.writeln('**Athlete**');
    b.writeln();
    b.writeln('> ${athletePrompt(e, m)}');
    b.writeln();
    b.writeln('**Bonnie**');
    b.writeln();
    b.writeln('> ${bonniePrompt(e, m)}');
    b.writeln();
  }
  return b.toString();
}

void main() {
  test('every movement gets an athlete and a Bonnie prompt with its muscles', () {
    final doc = buildDocument();
    for (final e in exerciseLibrary.where((e) => e.demoAs == null)) {
      expect(doc, contains('`${e.id}_athlete.mp4`'));
      expect(doc, contains('`${e.id}_bonnie.mp4`'));
    }
    expect(doc, isNot(contains('null')));
    const out = String.fromEnvironment('OUT');
    if (out.isNotEmpty) File(out).writeAsStringSync(doc);
  });
}
