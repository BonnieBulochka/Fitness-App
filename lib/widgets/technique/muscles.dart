// Which muscles each technique demo works, so the mannequin can light them
// up: primary movers in red, helpers in orange.

enum Muscle {
  chest('Chest'),
  frontDelts('Front delts'),
  sideDelts('Side delts'),
  rearDelts('Rear delts'),
  traps('Traps'),
  upperBack('Upper back'),
  lats('Lats'),
  lowerBack('Lower back'),
  biceps('Biceps'),
  triceps('Triceps'),
  forearms('Forearms'),
  abs('Abs'),
  obliques('Obliques'),
  glutes('Glutes'),
  abductors('Outer glutes'),
  adductors('Inner thighs'),
  quads('Quads'),
  hamstrings('Hamstrings'),
  calves('Calves');

  const Muscle(this.label);
  final String label;
}

class MuscleTargets {
  final Set<Muscle> primary;
  final Set<Muscle> secondary;
  const MuscleTargets(this.primary, [this.secondary = const {}]);
}

MuscleTargets _t(Set<Muscle> p, [Set<Muscle> s = const {}]) => MuscleTargets(p, s);

final Map<String, MuscleTargets> _targets = {
  // Legs and glutes
  'ex_squat': _t({Muscle.quads, Muscle.glutes}, {Muscle.adductors, Muscle.lowerBack, Muscle.abs}),
  'ex_goblet_squat': _t({Muscle.quads, Muscle.glutes}, {Muscle.adductors, Muscle.abs, Muscle.upperBack}),
  'ex_lunge': _t({Muscle.quads, Muscle.glutes}, {Muscle.hamstrings, Muscle.adductors}),
  'ex_bulgarian': _t({Muscle.glutes, Muscle.quads}, {Muscle.adductors, Muscle.hamstrings}),
  'ex_step_up': _t({Muscle.glutes, Muscle.quads}, {Muscle.hamstrings, Muscle.calves}),
  'ex_lateral_lunge': _t({Muscle.adductors, Muscle.glutes, Muscle.quads}, {Muscle.hamstrings}),
  'ex_leg_press': _t({Muscle.quads, Muscle.glutes}, {Muscle.adductors, Muscle.hamstrings}),
  'ex_hack_squat': _t({Muscle.quads, Muscle.glutes}, {Muscle.adductors}),
  'ex_sumo_squat': _t({Muscle.adductors, Muscle.glutes, Muscle.quads}, {Muscle.hamstrings}),
  'ex_leg_extension': _t({Muscle.quads}),
  'ex_calf_raise': _t({Muscle.calves}),
  'ex_adduction': _t({Muscle.adductors}),
  'ex_abduction': _t({Muscle.abductors, Muscle.glutes}),
  'ex_cable_abduction': _t({Muscle.abductors, Muscle.glutes}),
  'ex_standing_abduction': _t({Muscle.abductors, Muscle.glutes}),
  'ex_banded_walk': _t({Muscle.abductors, Muscle.glutes}, {Muscle.quads}),
  'ex_fire_hydrant': _t({Muscle.abductors, Muscle.glutes}, {Muscle.abs}),
  'ex_lying_leg_curl': _t({Muscle.hamstrings}, {Muscle.calves}),
  'ex_seated_leg_curl': _t({Muscle.hamstrings}, {Muscle.calves}),
  'ex_nordic': _t({Muscle.hamstrings}, {Muscle.glutes, Muscle.calves}),
  'ex_rdl': _t({Muscle.hamstrings, Muscle.glutes}, {Muscle.lowerBack, Muscle.forearms, Muscle.upperBack}),
  'ex_sl_rdl': _t({Muscle.hamstrings, Muscle.glutes}, {Muscle.abductors, Muscle.lowerBack}),
  'ex_deadlift': _t(
    {Muscle.glutes, Muscle.hamstrings, Muscle.lowerBack},
    {Muscle.quads, Muscle.traps, Muscle.forearms, Muscle.lats},
  ),
  'ex_sumo_deadlift': _t(
    {Muscle.glutes, Muscle.adductors, Muscle.quads},
    {Muscle.hamstrings, Muscle.lowerBack, Muscle.traps, Muscle.forearms},
  ),
  'ex_good_morning': _t({Muscle.hamstrings, Muscle.lowerBack}, {Muscle.glutes}),
  'ex_kb_swing': _t({Muscle.glutes, Muscle.hamstrings}, {Muscle.lowerBack, Muscle.frontDelts, Muscle.abs}),
  'ex_cable_pull_through': _t({Muscle.glutes, Muscle.hamstrings}, {Muscle.lowerBack}),
  'ex_hip_thrust': _t({Muscle.glutes}, {Muscle.hamstrings, Muscle.quads}),
  'ex_glute_bridge': _t({Muscle.glutes}, {Muscle.hamstrings}),
  'ex_frog_pump': _t({Muscle.glutes}, {Muscle.adductors}),
  'ex_cable_kickback': _t({Muscle.glutes}, {Muscle.hamstrings}),
  'ex_donkey_kick': _t({Muscle.glutes}, {Muscle.hamstrings, Muscle.abs}),
  'ex_reverse_hyper': _t({Muscle.glutes, Muscle.hamstrings}, {Muscle.lowerBack}),
  'ex_back_ext': _t({Muscle.lowerBack, Muscle.glutes}, {Muscle.hamstrings}),
  'ex_copenhagen': _t({Muscle.adductors, Muscle.obliques}, {Muscle.abs}),
  // Chest and shoulders
  'ex_bench': _t({Muscle.chest}, {Muscle.frontDelts, Muscle.triceps}),
  'ex_incline_db_press': _t({Muscle.chest, Muscle.frontDelts}, {Muscle.triceps}),
  'ex_chest_press_machine': _t({Muscle.chest}, {Muscle.frontDelts, Muscle.triceps}),
  'ex_pushup': _t({Muscle.chest, Muscle.triceps}, {Muscle.frontDelts, Muscle.abs}),
  'ex_knee_pushup': _t({Muscle.chest, Muscle.triceps}, {Muscle.frontDelts, Muscle.abs}),
  'ex_dips': _t({Muscle.triceps, Muscle.chest}, {Muscle.frontDelts}),
  'ex_pec_deck': _t({Muscle.chest}, {Muscle.frontDelts}),
  'ex_cable_fly': _t({Muscle.chest}, {Muscle.frontDelts}),
  'ex_ohp': _t({Muscle.frontDelts, Muscle.sideDelts}, {Muscle.triceps, Muscle.traps, Muscle.abs}),
  'ex_machine_shoulder_press': _t({Muscle.frontDelts, Muscle.sideDelts}, {Muscle.triceps}),
  'ex_lateral_raise': _t({Muscle.sideDelts}, {Muscle.traps}),
  'ex_front_raise': _t({Muscle.frontDelts}, {Muscle.sideDelts}),
  'ex_upright_row': _t({Muscle.sideDelts, Muscle.traps}, {Muscle.biceps}),
  'ex_rear_delt_fly': _t({Muscle.rearDelts}, {Muscle.upperBack}),
  'ex_bent_rear_delt': _t({Muscle.rearDelts}, {Muscle.upperBack}),
  'ex_face_pull': _t({Muscle.rearDelts, Muscle.upperBack}, {Muscle.traps}),
  'ex_band_pull_apart': _t({Muscle.rearDelts, Muscle.upperBack}),
  'ex_wall_angel': _t({Muscle.upperBack, Muscle.traps}, {Muscle.rearDelts}),
  'ex_shrug': _t({Muscle.traps}, {Muscle.forearms}),
  'ex_chin_tuck': _t({Muscle.traps}),
  // Back
  'ex_row': _t({Muscle.lats, Muscle.upperBack}, {Muscle.rearDelts, Muscle.biceps}),
  'ex_barbell_row': _t({Muscle.lats, Muscle.upperBack}, {Muscle.rearDelts, Muscle.biceps, Muscle.lowerBack}),
  'ex_cable_row': _t({Muscle.lats, Muscle.upperBack}, {Muscle.rearDelts, Muscle.biceps}),
  'ex_seated_row_machine': _t({Muscle.upperBack, Muscle.lats}, {Muscle.rearDelts, Muscle.biceps}),
  'ex_high_row': _t({Muscle.upperBack, Muscle.lats}, {Muscle.rearDelts, Muscle.biceps}),
  'ex_lat_pulldown': _t({Muscle.lats}, {Muscle.biceps, Muscle.upperBack}),
  'ex_close_pulldown': _t({Muscle.lats}, {Muscle.biceps, Muscle.upperBack}),
  'ex_pullup': _t({Muscle.lats}, {Muscle.biceps, Muscle.upperBack, Muscle.forearms}),
  'ex_straight_arm': _t({Muscle.lats}, {Muscle.triceps}),
  'ex_pullover': _t({Muscle.lats, Muscle.chest}, {Muscle.triceps}),
  // Arms
  'ex_curl': _t({Muscle.biceps}, {Muscle.forearms}),
  'ex_barbell_curl': _t({Muscle.biceps}, {Muscle.forearms}),
  'ex_hammer_curl': _t({Muscle.biceps, Muscle.forearms}),
  'ex_triceps': _t({Muscle.triceps}),
  'ex_overhead_triceps': _t({Muscle.triceps}),
  'ex_skull_crusher': _t({Muscle.triceps}),
  'ex_kickback_triceps': _t({Muscle.triceps}, {Muscle.rearDelts}),
  // Core
  'ex_plank': _t({Muscle.abs}, {Muscle.obliques, Muscle.frontDelts, Muscle.glutes}),
  'ex_side_plank': _t({Muscle.obliques}, {Muscle.abductors, Muscle.abs}),
  'ex_dead_bug': _t({Muscle.abs}, {Muscle.obliques}),
  'ex_bird_dog': _t({Muscle.lowerBack, Muscle.glutes}, {Muscle.abs, Muscle.rearDelts}),
  'ex_cat_cow': _t({Muscle.lowerBack}, {Muscle.abs}),
  'ex_crunch': _t({Muscle.abs}),
  'ex_ball_crunch': _t({Muscle.abs}, {Muscle.obliques}),
  'ex_cable_crunch': _t({Muscle.abs}, {Muscle.obliques}),
  'ex_reverse_crunch': _t({Muscle.abs}),
  'ex_hanging_leg_raise': _t({Muscle.abs}, {Muscle.forearms, Muscle.lats}),
  'ex_hanging_knee_raise': _t({Muscle.abs}, {Muscle.forearms}),
  'ex_toes_to_bar': _t({Muscle.abs}, {Muscle.lats, Muscle.forearms}),
  'ex_bench_leg_raise': _t({Muscle.abs}),
  'ex_russian_twist': _t({Muscle.obliques}, {Muscle.abs}),
  'ex_pallof': _t({Muscle.obliques, Muscle.abs}),
  'ex_vacuum': _t({Muscle.abs}),
  'ex_hollow_hold': _t({Muscle.abs}),
  // Conditioning
  'ex_mountain_climber': _t({Muscle.abs}, {Muscle.quads, Muscle.frontDelts}),
  'ex_burpee': _t({Muscle.quads, Muscle.chest}, {Muscle.glutes, Muscle.triceps, Muscle.abs}),
  'ex_jumping_jack': _t({Muscle.calves, Muscle.sideDelts}, {Muscle.abductors}),
  'ex_jump_rope': _t({Muscle.calves}, {Muscle.quads, Muscle.forearms}),
};

/// The exercise's own entry wins, then that of the demo it borrows.
MuscleTargets? musclesFor(String exerciseId, [String? demoId]) =>
    _targets[exerciseId] ?? (demoId == null ? null : _targets[demoId]);

/// Every demo id that has an entry (for tests).
Iterable<String> get musclesMapped => _targets.keys;
