import 'package:material_ui/material_ui.dart';

import 'dummy.dart';

/// Demonstration clips for the exercise library, keyed by exercise id.
/// Each loops ~6 s (3 reps). Exercises without an entry fall back to [idle].
const idle = Move(keys: [Pose(), Pose(nUpper: 4, nFore: 4)], hold: true);

Move? moveFor(String exerciseId) => _moves[exerciseId];

const _bench = Prop(Rect.fromLTRB(-0.62, 0.42, 0.42, 0.0));

final Map<String, Move> _moves = {
  // ---- squats & lunges
  'ex_squat': const Move(
    kit: Kit.barbellBack,
    keys: [Pose(torso: 4, nUpper: -35, nFore: 150), Pose(torso: 42, nThigh: 80, nShin: -32, nUpper: 7, nFore: 192)],
  ),
  'ex_goblet_squat': const Move(
    kit: Kit.dumbbellChest,
    keys: [Pose(torso: 3, nUpper: 20, nFore: 165), Pose(torso: 28, nThigh: 85, nShin: -32, nUpper: 45, nFore: 190)],
  ),
  'ex_lunge': const Move(
    kit: Kit.dumbbells,
    keys: [
      Pose(torso: 2, nThigh: 28, nShin: 16, fThigh: -28, fShin: -34),
      Pose(torso: 4, nThigh: 85, nShin: -5, fThigh: -5, fShin: -80),
    ],
  ),
  'ex_bulgarian': const Move(
    kit: Kit.dumbbells,
    props: [Prop(Rect.fromLTRB(-1.02, 0.42, -0.72, 0))],
    keys: [
      Pose(torso: 12, nThigh: 29, nShin: 16, fThigh: -13, fShin: -101),
      Pose(torso: 20, nThigh: 80, nShin: -8, fThigh: -33, fShin: -147),
    ],
  ),
  'ex_step_up': const Move(
    kit: Kit.dumbbells,
    anchor: Joint.nearAnkle,
    anchorAt: Offset(0.2, 0.4),
    props: [Prop(Rect.fromLTRB(0.05, 0.4, 0.5, 0))],
    keys: [Pose(torso: 20, nThigh: 89, nShin: -34, fThigh: 17, fShin: -40), Pose(torso: 2, fThigh: 30, fShin: -10)],
  ),
  // ---- hinges & glutes
  // Hips back, soft knees, and the bar slides down the thighs to just below
  // the knees: the arms angle back so it never drifts away from the legs.
  'ex_rdl': const Move(
    kit: Kit.barbellHands,
    waypoints: true,
    keys: [
      Pose(torso: 3, nUpper: 8, nFore: 8),
      Pose(torso: 22, nThigh: 6, nShin: -1, nUpper: -8, nFore: -8),
      Pose(torso: 42, nThigh: 12.5, nShin: -2.5, nUpper: -22, nFore: -22),
      Pose(torso: 61, nThigh: 19, nShin: -4, nUpper: -29, nFore: -29),
      Pose(torso: 80, nThigh: 25, nShin: -5, nUpper: -25, nFore: -25),
    ],
  ),
  'ex_sl_rdl': const Move(
    kit: Kit.dumbbellNear,
    keys: [Pose(torso: 3), Pose(torso: 85, nThigh: 12, nShin: -4, fThigh: -85, fShin: -85)],
  ),
  'ex_hip_thrust': const Move(
    kit: Kit.barbellHip,
    props: [Prop(Rect.fromLTRB(-1.32, 0.4, -0.86, 0))],
    keys: [
      Pose(torso: -62, nThigh: 118, nShin: 18, nUpper: 70, nFore: 100),
      Pose(torso: -90, nThigh: 88, nShin: 3, nUpper: 88, nFore: 92),
    ],
  ),
  'ex_glute_bridge': const Move(
    keys: [
      Pose(torso: -93, nThigh: 132, nShin: 14, nUpper: 92, nFore: 90),
      Pose(torso: -127, nThigh: 93, nShin: 13, nUpper: 60, nFore: 70),
    ],
  ),
  'ex_cable_kickback': const Move(
    kit: Kit.cableAnkle,
    anchor: Joint.farAnkle,
    pulley: Offset(0.55, 0.1),
    props: [Prop(Rect.fromLTRB(0.6, 1.7, 0.68, 0), dark: true)],
    keys: [
      Pose(torso: 30, nThigh: 8, nShin: 6, fThigh: 5, fShin: -3, nUpper: 65, nFore: 65),
      Pose(torso: 34, nThigh: -50, nShin: -62, fThigh: 5, fShin: -3, nUpper: 65, nFore: 65),
    ],
  ),
  'ex_abduction': const Move(
    view: DummyView.front,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [Prop(Rect.fromLTRB(-0.32, 0.46, 0.32, 0.3), dark: true)],
    keys: [
      Pose(thighScale: 0.4, nThigh: 15, fThigh: -15, nUpper: 14, nFore: 4, fUpper: -14, fFore: -4),
      Pose(thighScale: 0.4, nThigh: 70, nShin: 8, fThigh: -70, fShin: -8, nUpper: 14, nFore: 4, fUpper: -14, fFore: -4),
    ],
  ),
  'ex_back_ext': const Move(
    anchorAt: Offset(0, 0.12),
    props: [Prop(Rect.fromLTRB(0.46, 0.74, 0.78, 0.56), dark: true)],
    keys: [
      Pose(torso: 150, nThigh: -43, nShin: -43, nUpper: 150, nFore: 210),
      Pose(torso: 48, nThigh: -43, nShin: -43, nUpper: 80, nFore: 150),
    ],
  ),
  // ---- push
  'ex_bench': const Move(
    kit: Kit.barbellHands,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [_bench],
    keys: [
      Pose(torso: -90, nThigh: 80, nShin: -10, nUpper: 45, nFore: 180),
      Pose(torso: -90, nThigh: 80, nShin: -10, nUpper: 178, nFore: 180),
    ],
  ),
  'ex_pushup': const Move(
    anchorAt: Offset(0, 0.08),
    keys: [
      Pose(torso: 67, nThigh: -67, nShin: -67, nUpper: -5, nFore: -5),
      Pose(torso: 82, nThigh: -82, nShin: -82, nUpper: -76, nFore: 49),
    ],
  ),
  'ex_ohp': const Move(
    kit: Kit.dumbbells,
    keys: [Pose(torso: -2, nUpper: 15, nFore: 175), Pose(torso: -3, nUpper: 178, nFore: 180)],
  ),
  'ex_lateral_raise': const Move(
    view: DummyView.front,
    anchorAt: Offset(0.1, 0),
    kit: Kit.dumbbells,
    keys: [Pose(nUpper: 12, nFore: 12, fUpper: -12, fFore: -12), Pose(nUpper: 86, nFore: 84, fUpper: -86, fFore: -84)],
  ),
  'ex_triceps': const Move(
    kit: Kit.cableHands,
    pulley: Offset(0.38, 2.0),
    keys: [
      Pose(torso: 10, nThigh: 6, nShin: -4, nUpper: 2, nFore: 150),
      Pose(torso: 10, nThigh: 6, nShin: -4, nUpper: 0, nFore: 4),
    ],
  ),
  // ---- pull
  'ex_row': const Move(
    kit: Kit.dumbbellNear,
    props: [Prop(Rect.fromLTRB(0.3, 0.6, 0.85, 0))],
    keys: [
      Pose(torso: 72, nThigh: 15, nShin: -10, nUpper: 0, nFore: 0, fUpper: 14, fFore: 14),
      Pose(torso: 72, nThigh: 15, nShin: -10, nUpper: -118, nFore: 0, fUpper: 14, fFore: 14),
    ],
  ),
  'ex_cable_row': const Move(
    kit: Kit.cableHands,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.45),
    pulley: Offset(1.15, 0.45),
    props: [Prop(Rect.fromLTRB(-0.28, 0.42, 0.22, 0)), Prop(Rect.fromLTRB(0.86, 0.5, 0.94, 0), dark: true)],
    keys: [
      Pose(torso: 28, nThigh: 82, nShin: 62, nUpper: 98, nFore: 92),
      Pose(torso: -4, nThigh: 82, nShin: 62, nUpper: -30, nFore: 90),
    ],
  ),
  'ex_lat_pulldown': const Move(
    kit: Kit.latBar,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    pulley: Offset(0.12, 2.25),
    props: [Prop(Rect.fromLTRB(-0.22, 0.47, 0.22, 0)), Prop(Rect.fromLTRB(0.28, 0.66, 0.5, 0.58), dark: true)],
    keys: [Pose(torso: -8, nThigh: 85, nUpper: 170, nFore: 176), Pose(torso: -16, nThigh: 85, nUpper: -12, nFore: 165)],
  ),
  'ex_straight_arm': const Move(
    kit: Kit.cableHands,
    pulley: Offset(0.8, 2.1),
    keys: [
      Pose(torso: 25, nThigh: 10, nShin: -5, nUpper: 150, nFore: 150),
      Pose(torso: 25, nThigh: 10, nShin: -5, nUpper: -8, nFore: -8),
    ],
  ),
  'ex_face_pull': const Move(
    kit: Kit.cableHands,
    pulley: Offset(0.95, 1.55),
    keys: [Pose(torso: -3, nUpper: 92, nFore: 92), Pose(torso: -3, nUpper: 100, nFore: 205)],
  ),
  'ex_curl': const Move(kit: Kit.dumbbells, keys: [Pose(nUpper: 0, nFore: 0), Pose(nUpper: 6, nFore: 150)]),
  // ---- shoulders & posture
  'ex_band_pull_apart': const Move(
    view: DummyView.front,
    anchorAt: Offset(0.1, 0),
    kit: Kit.band,
    keys: [
      Pose(nUpper: -35, nFore: 175, fUpper: 35, fFore: -175),
      Pose(nUpper: 90, nFore: 90, fUpper: -90, fFore: -90),
    ],
  ),
  'ex_wall_angel': const Move(
    view: DummyView.front,
    anchorAt: Offset(0.1, 0),
    keys: [
      Pose(nUpper: 80, nFore: 172, fUpper: -80, fFore: -172),
      Pose(nUpper: 155, nFore: 162, fUpper: -155, fFore: -162),
    ],
  ),
  'ex_chin_tuck': const Move(keys: [Pose(head: 0.04, neck: 6), Pose(head: -0.035, neck: -4)]),
  // ---- core (floor)
  'ex_plank': const Move(
    hold: true,
    anchorAt: Offset(0, 0.07),
    keys: [
      Pose(torso: 80, nThigh: -80, nShin: -80, nUpper: 0, nFore: 90),
      Pose(torso: 79, nThigh: -81, nShin: -81, nUpper: 1, nFore: 91),
    ],
  ),
  'ex_side_plank': const Move(
    hold: true,
    view: DummyView.front,
    anchorAt: Offset(0, 0.05),
    keys: [
      Pose(torso: 72, nThigh: -72, nShin: -72, nUpper: 0, nFore: 90, fUpper: 180, fFore: 180),
      Pose(torso: 69, nThigh: -69, nShin: -69, nUpper: 0, nFore: 90, fUpper: 180, fFore: 180),
    ],
  ),
  'ex_dead_bug': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.1),
    keys: [
      Pose(torso: -90, nThigh: 180, nShin: 90, nUpper: 180, nFore: 180),
      Pose(torso: -90, nThigh: 180, nShin: 90, fThigh: 97, fShin: 95, nUpper: 272, nFore: 272, fUpper: 180, fFore: 180),
    ],
  ),
  'ex_bird_dog': const Move(
    anchor: Joint.nearKnee,
    anchorAt: Offset(0, 0.05),
    keys: [
      Pose(torso: 82, nThigh: 0, nShin: -90, nUpper: 4, nFore: -4),
      Pose(torso: 84, nThigh: 0, nShin: -90, fThigh: -92, fShin: -90, nUpper: 92, nFore: 90, fUpper: 4, fFore: -4),
    ],
  ),
  'ex_cat_cow': const Move(
    anchor: Joint.nearKnee,
    anchorAt: Offset(0, 0.05),
    keys: [
      Pose(torso: 82, curve: 0.13, neck: 50, nThigh: 0, nShin: -90, nUpper: 4, nFore: -4),
      Pose(torso: 82, curve: -0.1, neck: -25, nThigh: 0, nShin: -90, nUpper: 4, nFore: -4),
    ],
  ),
  // ---- cardio
  'ex_jump_rope': const Move(
    kit: Kit.rope,
    reps: 6,
    secondsPerRep: 1,
    keys: [Pose(nThigh: 10, nShin: -8, nUpper: 12, nFore: 40), Pose(nUpper: 12, nFore: 40)],
  ),
  // ================================================================
  // Dedicated demonstrations for the extended library (round 6).
  // ---- legs (machines)
  'ex_leg_press': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.45),
    props: [
      Prop(Rect.fromLTRB(-0.35, 0.4, 0.2, 0.15), dark: true),
      Prop(Rect.fromLTRB(-0.08, 0.15, 0.08, 0), dark: true),
    ],
    keys: [
      Pose(torso: -52, nThigh: 128, nShin: 128, nUpper: 15, nFore: 50),
      Pose(torso: -52, nThigh: 174, nShin: 92, nUpper: 15, nFore: 50),
    ],
  ),
  'ex_leg_extension': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.55),
    props: [
      Prop(Rect.fromLTRB(-0.3, 0.5, 0.36, 0.4), dark: true),
      Prop(Rect.fromLTRB(-0.4, 1.15, -0.28, 0.5), dark: true),
      Prop(Rect.fromLTRB(-0.08, 0.4, 0.08, 0), dark: true),
    ],
    keys: [
      Pose(torso: -6, nThigh: 88, nShin: 6, nUpper: 18, nFore: 18),
      Pose(torso: -6, nThigh: 88, nShin: 84, nUpper: 18, nFore: 18),
    ],
  ),
  'ex_hack_squat': const Move(
    keys: [
      Pose(torso: -7, nThigh: 7, nShin: -2, nLegOut: 22, nUpper: 25, nFore: 170),
      Pose(torso: -18, nThigh: 98, nShin: -36, nLegOut: 22, nUpper: 25, nFore: 170),
    ],
  ),
  'ex_sumo_squat': const Move(
    kit: Kit.dumbbellChest,
    keys: [
      Pose(torso: 3, nLegOut: 38, nUpper: 2, nFore: 2),
      Pose(torso: 18, nThigh: 85, nShin: -22, nLegOut: 38, nUpper: 2, nFore: 2),
    ],
  ),
  'ex_calf_raise': const Move(kit: Kit.dumbbells, keys: [Pose(), Pose(rise: 0.09)]),
  'ex_adduction': const Move(
    view: DummyView.front,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [Prop(Rect.fromLTRB(-0.32, 0.46, 0.32, 0.3), dark: true)],
    keys: [
      Pose(thighScale: 0.4, nThigh: 70, nShin: 8, fThigh: -70, fShin: -8, nUpper: 14, nFore: 4, fUpper: -14, fFore: -4),
      Pose(thighScale: 0.4, nThigh: 12, fThigh: -12, nUpper: 14, nFore: 4, fUpper: -14, fFore: -4),
    ],
  ),
  'ex_lying_leg_curl': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.62),
    props: [
      Prop(Rect.fromLTRB(-0.5, 0.52, 0.78, 0.38), dark: true),
      Prop(Rect.fromLTRB(-0.06, 0.38, 0.06, 0), dark: true),
    ],
    keys: [
      Pose(torso: 92, nThigh: -90, nShin: -92, nUpper: 40, nFore: 40),
      Pose(torso: 92, nThigh: -90, nShin: -200, nUpper: 40, nFore: 40),
    ],
  ),
  'ex_seated_leg_curl': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.55),
    props: [
      Prop(Rect.fromLTRB(-0.3, 0.5, 0.4, 0.4), dark: true),
      Prop(Rect.fromLTRB(-0.4, 1.15, -0.28, 0.5), dark: true),
      Prop(Rect.fromLTRB(-0.08, 0.4, 0.08, 0), dark: true),
    ],
    keys: [
      Pose(torso: -8, nThigh: 88, nShin: 84, nUpper: 18, nFore: 18),
      Pose(torso: -8, nThigh: 88, nShin: -8, nUpper: 18, nFore: 18),
    ],
  ),
  'ex_nordic': const Move(
    anchor: Joint.nearKnee,
    anchorAt: Offset(0, 0.05),
    props: [Prop(Rect.fromLTRB(-0.52, 0.2, -0.36, 0.1), dark: true)],
    keys: [
      Pose(torso: 0, nThigh: 0, nShin: -90, nUpper: 10, nFore: 10),
      Pose(torso: 62, nThigh: -62, nShin: -90, nUpper: 95, nFore: 100),
    ],
  ),
  'ex_lateral_lunge': const Move(
    view: DummyView.front,
    anchor: Joint.farAnkle,
    anchorAt: Offset(-0.58, 0),
    keys: [
      Pose(nThigh: 33, nShin: 33, fThigh: -33, fShin: -33, nUpper: 6, fUpper: -6),
      Pose(torso: 12, nThigh: 55, nShin: 5, fThigh: -38, fShin: -38, nUpper: 30, nFore: -60, fUpper: -10, fFore: 60),
    ],
  ),
  // ---- hinges & glutes
  'ex_deadlift': const Move(
    kit: Kit.barbellHands,
    keys: [Pose(torso: 58, nThigh: 72, nShin: -18, nUpper: -8, nFore: -8), Pose(torso: 2)],
  ),
  'ex_sumo_deadlift': const Move(
    kit: Kit.barbellHands,
    keys: [Pose(torso: 40, nThigh: 76, nShin: -8, nLegOut: 42, nUpper: -2, nFore: -2), Pose(torso: 1, nLegOut: 16)],
  ),
  'ex_good_morning': const Move(
    kit: Kit.barbellBack,
    keys: [Pose(torso: 3, nUpper: -35, nFore: 150), Pose(torso: 75, nThigh: 12, nShin: -5, nUpper: -107, nFore: 78)],
  ),
  'ex_kb_swing': const Move(
    kit: Kit.kettlebell,
    keys: [
      Pose(torso: 62, nThigh: 30, nShin: -12, nLegOut: 12, nUpper: -25, nFore: -25),
      Pose(torso: -3, nLegOut: 12, nUpper: 90, nFore: 90),
    ],
  ),
  'ex_cable_pull_through': const Move(
    kit: Kit.cableHands,
    pulley: Offset(-0.85, 0.2),
    props: [Prop(Rect.fromLTRB(-0.92, 0.3, -0.84, 0), dark: true)],
    keys: [
      Pose(torso: 72, nThigh: 22, nShin: -10, nLegOut: 25, nUpper: -20, nFore: -25),
      Pose(torso: 0, nLegOut: 25, nUpper: 6, nFore: 6),
    ],
  ),
  'ex_frog_pump': const Move(
    keys: [
      Pose(torso: -93, nThigh: 132, nShin: 30, nLegOut: 50, nUpper: 92, nFore: 90),
      Pose(torso: -118, nThigh: 100, nShin: 20, nLegOut: 50, nUpper: 65, nFore: 70),
    ],
  ),
  'ex_donkey_kick': const Move(
    anchor: Joint.nearKnee,
    anchorAt: Offset(0, 0.05),
    keys: [
      Pose(torso: 82, nThigh: 0, nShin: -90, fThigh: 6, fShin: -84, nUpper: 4, nFore: -4),
      Pose(torso: 84, nThigh: 0, nShin: -90, fThigh: -98, fShin: -180, nUpper: 4, nFore: -4),
    ],
  ),
  'ex_fire_hydrant': const Move(
    anchor: Joint.nearKnee,
    anchorAt: Offset(0, 0.05),
    keys: [
      Pose(torso: 82, nThigh: 0, nShin: -90, nUpper: 4, nFore: -4),
      Pose(torso: 82, nThigh: 0, nShin: -90, fLegOut: 70, nUpper: 4, nFore: -4),
    ],
  ),
  'ex_banded_walk': const Move(
    view: DummyView.front,
    anchor: Joint.farAnkle,
    anchorAt: Offset(-0.22, 0),
    reps: 4,
    secondsPerRep: 1.4,
    keys: [
      Pose(nThigh: 7, nShin: 7, fThigh: -7, fShin: -7, nUpper: 20, nFore: -50, fUpper: -20, fFore: 50),
      Pose(nThigh: 24, nShin: 20, fThigh: -7, fShin: -7, nUpper: 20, nFore: -50, fUpper: -20, fFore: 50),
    ],
  ),
  'ex_cable_abduction': const Move(
    view: DummyView.front,
    anchor: Joint.farAnkle,
    anchorAt: Offset(-0.12, 0),
    kit: Kit.cableAnkle,
    pulley: Offset(-0.78, 0.1),
    props: [Prop(Rect.fromLTRB(-0.86, 1.7, -0.78, 0), dark: true)],
    keys: [
      Pose(nThigh: 2, nShin: 2, fThigh: 0, fShin: 0, fUpper: -62, fFore: -62),
      Pose(torso: -4, nThigh: 40, nShin: 40, fThigh: 0, fShin: 0, fUpper: -62, fFore: -62),
    ],
  ),
  'ex_reverse_hyper': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.95),
    props: [Prop(Rect.fromLTRB(-0.04, 0.88, 0.75, 0))],
    keys: [
      Pose(torso: 90, nThigh: 2, nShin: 2, nUpper: 12, nFore: 12),
      Pose(torso: 90, nThigh: -86, nShin: -90, nUpper: 12, nFore: 12),
    ],
  ),
  // Lift the hips once, then hold; down only at the end of the set.
  'ex_copenhagen': const Move(
    hold: true,
    reps: 1,
    secondsPerRep: 7,
    view: DummyView.front,
    anchor: Joint.nearElbow,
    anchorAt: Offset(0.3, 0.05),
    props: [Prop(Rect.fromLTRB(-1.3, 0.5, -0.95, 0))],
    keys: [
      Pose(torso: 88, nThigh: -60, nShin: -60, fThigh: -85, fShin: -85, nUpper: 0, nFore: 90, fUpper: 175, fFore: 178),
      Pose(torso: 88, nThigh: -84, nShin: -84, fThigh: -85, fShin: -85, nUpper: 0, nFore: 90, fUpper: 175, fFore: 178),
      Pose(torso: 87, nThigh: -82, nShin: -82, fThigh: -84, fShin: -84, nUpper: 1, nFore: 91, fUpper: 175, fFore: 178),
    ],
  ),
  // ---- back
  'ex_pullup': const Move(
    kit: Kit.latBar,
    anchor: Joint.nearWrist,
    anchorAt: Offset(0.1, 2.25),
    keys: [
      Pose(nThigh: 8, nShin: -25, nUpper: 178, nFore: 180),
      Pose(torso: -8, nThigh: 12, nShin: -30, nUpper: 10, nFore: 172),
    ],
  ),
  'ex_barbell_row': const Move(
    kit: Kit.barbellHands,
    keys: [
      Pose(torso: 68, nThigh: 16, nShin: -10, nUpper: 0, nFore: 0),
      Pose(torso: 68, nThigh: 16, nShin: -10, nUpper: -62, nFore: 2),
    ],
  ),
  'ex_seated_row_machine': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [
      Prop(Rect.fromLTRB(-0.25, 0.45, 0.2, 0.33), dark: true),
      Prop(Rect.fromLTRB(-0.06, 0.33, 0.06, 0), dark: true),
      Prop(Rect.fromLTRB(0.2, 1.12, 0.3, 0.72), dark: true),
    ],
    keys: [
      Pose(torso: 8, nThigh: 85, nShin: 2, nUpper: 86, nFore: 88),
      Pose(torso: 2, nThigh: 85, nShin: 2, nUpper: -38, nFore: 88),
    ],
  ),
  'ex_high_row': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [
      Prop(Rect.fromLTRB(-0.25, 0.45, 0.2, 0.33), dark: true),
      Prop(Rect.fromLTRB(-0.06, 0.33, 0.06, 0), dark: true),
      Prop(Rect.fromLTRB(0.25, 0.62, 0.5, 0.54), dark: true),
    ],
    keys: [
      Pose(torso: 4, nThigh: 85, nShin: 2, nUpper: 150, nFore: 152),
      Pose(torso: -2, nThigh: 85, nShin: 2, nUpper: -22, nFore: 165),
    ],
  ),
  'ex_pullover': const Move(
    kit: Kit.dumbbellChest,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [_bench],
    keys: [
      Pose(torso: -90, nThigh: 80, nShin: -10, nUpper: 180, nFore: 182),
      Pose(torso: -90, nThigh: 80, nShin: -10, nUpper: 255, nFore: 262),
    ],
  ),
  'ex_shrug': const Move(kit: Kit.dumbbells, keys: [Pose(nUpper: 3, nFore: 3), Pose(shrug: 0.07, nUpper: 3, nFore: 3)]),
  // ---- chest & shoulders
  'ex_incline_db_press': const Move(
    kit: Kit.dumbbells,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [
      Prop(Rect.fromLTRB(-0.2, 0.45, 0.2, 0), dark: true),
      Prop(Rect.fromLTRB(-0.36, 0.56, -0.2, 0), dark: true),
      Prop(Rect.fromLTRB(-0.52, 0.65, -0.36, 0), dark: true),
    ],
    keys: [
      Pose(torso: -60, nThigh: 86, nShin: 0, nUpper: 25, nFore: 180),
      Pose(torso: -60, nThigh: 86, nShin: 0, nUpper: 172, nFore: 178),
    ],
  ),
  'ex_chest_press_machine': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [
      Prop(Rect.fromLTRB(-0.25, 0.45, 0.2, 0.33), dark: true),
      Prop(Rect.fromLTRB(-0.06, 0.33, 0.06, 0), dark: true),
      Prop(Rect.fromLTRB(-0.32, 1.15, -0.2, 0.45), dark: true),
    ],
    keys: [
      Pose(torso: -5, nThigh: 85, nShin: 2, nUpper: -30, nFore: 88),
      Pose(torso: -5, nThigh: 85, nShin: 2, nUpper: 86, nFore: 88),
    ],
  ),
  'ex_machine_shoulder_press': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [
      Prop(Rect.fromLTRB(-0.25, 0.45, 0.2, 0.33), dark: true),
      Prop(Rect.fromLTRB(-0.06, 0.33, 0.06, 0), dark: true),
      Prop(Rect.fromLTRB(-0.32, 1.15, -0.2, 0.45), dark: true),
    ],
    keys: [
      Pose(torso: -4, nThigh: 85, nShin: 2, nUpper: 20, nFore: 172),
      Pose(torso: -4, nThigh: 85, nShin: 2, nUpper: 174, nFore: 178),
    ],
  ),
  'ex_pec_deck': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [
      Prop(Rect.fromLTRB(-0.25, 0.45, 0.2, 0.33), dark: true),
      Prop(Rect.fromLTRB(-0.06, 0.33, 0.06, 0), dark: true),
      Prop(Rect.fromLTRB(-0.32, 1.15, -0.2, 0.45), dark: true),
    ],
    keys: [
      Pose(torso: -3, nThigh: 85, nShin: 2, nUpper: 86, nFore: 95, nArmOut: 82),
      Pose(torso: -3, nThigh: 85, nShin: 2, nUpper: 86, nFore: 95, nArmOut: 8),
    ],
  ),
  'ex_cable_fly': const Move(
    keys: [
      Pose(torso: 12, nThigh: 14, nShin: 0, fThigh: -12, fShin: -12, nUpper: 78, nFore: 92, nArmOut: 80),
      Pose(torso: 12, nThigh: 14, nShin: 0, fThigh: -12, fShin: -12, nUpper: 62, nFore: 72, nArmOut: 4),
    ],
  ),
  'ex_rear_delt_fly': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [
      Prop(Rect.fromLTRB(-0.25, 0.45, 0.2, 0.33), dark: true),
      Prop(Rect.fromLTRB(-0.06, 0.33, 0.06, 0), dark: true),
      Prop(Rect.fromLTRB(0.16, 1.12, 0.28, 0.7), dark: true),
    ],
    keys: [
      Pose(torso: 3, nThigh: 85, nShin: 2, nUpper: 88, nFore: 90, nArmOut: 4),
      Pose(torso: 3, nThigh: 85, nShin: 2, nUpper: 88, nFore: 90, nArmOut: 88),
    ],
  ),
  'ex_bent_rear_delt': const Move(
    kit: Kit.dumbbells,
    keys: [
      Pose(torso: 72, nThigh: 16, nShin: -8, nUpper: 2, nFore: 8),
      Pose(torso: 72, nThigh: 16, nShin: -8, nUpper: 2, nFore: 8, nArmOut: 80),
    ],
  ),
  'ex_front_raise': const Move(kit: Kit.dumbbells, keys: [Pose(nUpper: 6, nFore: 6), Pose(nUpper: 90, nFore: 92)]),
  'ex_upright_row': const Move(
    view: DummyView.front,
    anchorAt: Offset(0.1, 0),
    kit: Kit.barbellHands,
    keys: [Pose(nUpper: 2, nFore: -14, fUpper: -2, fFore: 14), Pose(nUpper: 92, nFore: -105, fUpper: -92, fFore: 105)],
  ),
  // ---- arms
  'ex_barbell_curl': const Move(kit: Kit.barbellHands, keys: [Pose(nUpper: 2, nFore: 2), Pose(nUpper: 8, nFore: 150)]),
  'ex_overhead_triceps': const Move(
    kit: Kit.dumbbellChest,
    keys: [Pose(nUpper: 170, nFore: -30), Pose(nUpper: 172, nFore: -184)],
  ),
  'ex_skull_crusher': const Move(
    kit: Kit.barbellHands,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [_bench],
    keys: [
      Pose(torso: -90, nThigh: 80, nShin: -10, nUpper: 196, nFore: 182),
      Pose(torso: -90, nThigh: 80, nShin: -10, nUpper: 196, nFore: 282),
    ],
  ),
  'ex_kickback_triceps': const Move(
    kit: Kit.dumbbellNear,
    props: [Prop(Rect.fromLTRB(0.3, 0.6, 0.85, 0))],
    keys: [
      Pose(torso: 72, nThigh: 15, nShin: -10, nUpper: -78, nFore: 0, fUpper: 14, fFore: 14),
      Pose(torso: 72, nThigh: 15, nShin: -10, nUpper: -80, nFore: -82, fUpper: 14, fFore: 14),
    ],
  ),
  'ex_dips': const Move(
    anchor: Joint.nearWrist,
    anchorAt: Offset(-0.05, 0.45),
    props: [Prop(Rect.fromLTRB(-0.6, 0.42, -0.02, 0))],
    keys: [
      Pose(torso: 3, nThigh: 64, nShin: 64, nUpper: -12, nFore: -12),
      Pose(torso: 8, nThigh: 72, nShin: 72, nUpper: -75, nFore: 8),
    ],
  ),
  'ex_knee_pushup': const Move(
    anchor: Joint.nearKnee,
    anchorAt: Offset(0, 0.05),
    keys: [
      Pose(torso: 55, nThigh: -55, nShin: -90, nUpper: 0, nFore: 0),
      Pose(torso: 75, nThigh: -75, nShin: -90, nUpper: -70, nFore: 40),
    ],
  ),
  // ---- core
  'ex_crunch': const Move(
    keys: [
      Pose(torso: -93, nThigh: 132, nShin: 14, nUpper: 135, nFore: 135),
      Pose(torso: -62, curve: 0.05, nThigh: 132, nShin: 14, nUpper: 112, nFore: 112),
    ],
  ),
  'ex_ball_crunch': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.56),
    props: [Prop(Rect.fromLTRB(-0.42, 0.5, 0.12, 0), dark: true, depth: 0.27)],
    keys: [
      Pose(torso: -102, nThigh: 80, nShin: -4, nUpper: 230, nFore: 120),
      Pose(torso: -58, curve: 0.05, nThigh: 80, nShin: -4, nUpper: 186, nFore: 76),
    ],
  ),
  'ex_cable_crunch': const Move(
    kit: Kit.cableHands,
    anchor: Joint.nearKnee,
    anchorAt: Offset(0, 0.05),
    pulley: Offset(0.55, 2.2),
    props: [Prop(Rect.fromLTRB(0.55, 2.3, 0.63, 0), dark: true)],
    keys: [
      Pose(torso: 15, nThigh: 0, nShin: -90, nUpper: 150, nFore: -80),
      Pose(torso: 72, curve: 0.08, nThigh: -2, nShin: -90, nUpper: 93, nFore: -137),
    ],
  ),
  'ex_hanging_leg_raise': const Move(
    kit: Kit.latBar,
    anchor: Joint.nearWrist,
    anchorAt: Offset(0, 2.25),
    keys: [
      Pose(nThigh: 2, nShin: 2, nUpper: 178, nFore: 180),
      Pose(torso: -12, nThigh: 95, nShin: 95, nUpper: 176, nFore: 180),
    ],
  ),
  'ex_hanging_knee_raise': const Move(
    kit: Kit.latBar,
    anchor: Joint.nearWrist,
    anchorAt: Offset(0, 2.25),
    keys: [
      Pose(nThigh: 2, nShin: -6, nUpper: 178, nFore: 180),
      Pose(torso: -16, curve: 0.04, nThigh: 118, nShin: 10, nUpper: 176, nFore: 180),
    ],
  ),
  'ex_toes_to_bar': const Move(
    kit: Kit.latBar,
    anchor: Joint.nearWrist,
    anchorAt: Offset(0, 2.25),
    secondsPerRep: 2.3,
    keys: [
      Pose(nThigh: 2, nShin: 2, nUpper: 178, nFore: 180),
      Pose(torso: -38, curve: 0.08, nThigh: 168, nShin: 168, nUpper: 150, nFore: 155),
    ],
  ),
  'ex_bench_leg_raise': const Move(
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.5),
    props: [Prop(Rect.fromLTRB(-1.15, 0.44, 0.08, 0))],
    keys: [
      Pose(torso: -90, nThigh: 96, nShin: 96, nUpper: -80, nFore: -80),
      Pose(torso: -90, nThigh: 178, nShin: 178, nUpper: -80, nFore: -80),
    ],
  ),
  'ex_reverse_crunch': const Move(
    anchor: Joint.shoulder,
    anchorAt: Offset(-0.5, 0.12),
    keys: [
      Pose(torso: -91, nThigh: 178, nShin: 90, nUpper: 88, nFore: 88),
      Pose(torso: -112, curve: 0.04, nThigh: 214, nShin: 128, nUpper: 70, nFore: 88),
    ],
  ),
  'ex_russian_twist': const Move(
    kit: Kit.dumbbellChest,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.1),
    keys: [
      Pose(torso: -40, nThigh: 125, nShin: 78, nUpper: 100, nFore: 100, nArmOut: 38, fArmOut: -38),
      Pose(torso: -40, nThigh: 125, nShin: 78, nUpper: 100, nFore: 100, nArmOut: -38, fArmOut: 38),
    ],
  ),
  'ex_pallof': const Move(
    hold: true,
    keys: [Pose(nThigh: 8, nShin: -6, nUpper: 10, nFore: 150), Pose(nThigh: 8, nShin: -6, nUpper: 88, nFore: 88)],
  ),
  'ex_vacuum': const Move(
    hold: true,
    keys: [Pose(nUpper: 8, nFore: 100), Pose(curve: 0.06, neck: 4, nUpper: 8, nFore: 100)],
  ),
  'ex_hollow_hold': const Move(
    hold: true,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.1),
    keys: [
      Pose(torso: -74, nThigh: 104, nShin: 104, nUpper: 254, nFore: 254),
      Pose(torso: -77, nThigh: 101, nShin: 101, nUpper: 257, nFore: 257),
    ],
  ),
  // ---- conditioning
  'ex_mountain_climber': const Move(
    anchor: Joint.nearWrist,
    anchorAt: Offset(0, 0),
    reps: 5,
    secondsPerRep: 1.2,
    keys: [
      Pose(torso: 66, nThigh: 60, nShin: -70, fThigh: -66, fShin: -66, nUpper: 0, nFore: 0),
      Pose(torso: 66, nThigh: -66, nShin: -66, fThigh: 60, fShin: -70, nUpper: 0, nFore: 0),
    ],
  ),
  'ex_burpee': const Move(
    secondsPerRep: 2.2,
    keys: [
      Pose(rise: 0.2, nUpper: 172, nFore: 176),
      Pose(torso: 75, nThigh: 95, nShin: -35, nUpper: 15, nFore: 15),
      Pose(torso: 66, nThigh: -66, nShin: -66, nUpper: 0, nFore: 0),
    ],
  ),
  'ex_jumping_jack': const Move(
    view: DummyView.front,
    anchor: Joint.hip,
    anchorAt: Offset(0, 0.87),
    reps: 6,
    secondsPerRep: 1,
    keys: [
      Pose(nThigh: 3, nShin: 3, fThigh: -3, fShin: -3, nUpper: 10, nFore: 10, fUpper: -10, fFore: -10),
      Pose(
        rise: 0.05,
        nThigh: 18,
        nShin: 18,
        fThigh: -18,
        fShin: -18,
        nUpper: 165,
        nFore: 172,
        fUpper: -165,
        fFore: -172,
      ),
    ],
  ),
};
