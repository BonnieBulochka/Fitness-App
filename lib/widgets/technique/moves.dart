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
    kit: Kit.dumbbellNear,
    keys: [
      Pose(torso: 2, nThigh: 28, nShin: 16, fThigh: -28, fShin: -34),
      Pose(torso: 4, nThigh: 85, nShin: -5, fThigh: -5, fShin: -80),
    ],
  ),
  'ex_bulgarian': const Move(
    kit: Kit.dumbbellNear,
    props: [Prop(Rect.fromLTRB(-1.02, 0.42, -0.72, 0))],
    keys: [
      Pose(torso: 12, nThigh: 29, nShin: 16, fThigh: -13, fShin: -101),
      Pose(torso: 20, nThigh: 80, nShin: -8, fThigh: -33, fShin: -147),
    ],
  ),
  'ex_step_up': const Move(
    kit: Kit.dumbbellNear,
    anchor: Joint.nearAnkle,
    anchorAt: Offset(0.2, 0.4),
    props: [Prop(Rect.fromLTRB(0.05, 0.4, 0.5, 0))],
    keys: [Pose(torso: 20, nThigh: 89, nShin: -34, fThigh: 17, fShin: -40), Pose(torso: 2, fThigh: 30, fShin: -10)],
  ),
  // ---- hinges & glutes
  'ex_rdl': const Move(kit: Kit.barbellHands, keys: [Pose(torso: 3), Pose(torso: 78, nThigh: 20, nShin: -6)]),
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
    kit: Kit.dumbbellNear,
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
  'ex_curl': const Move(kit: Kit.dumbbellNear, keys: [Pose(nUpper: 0, nFore: 0), Pose(nUpper: 6, nFore: 150)]),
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
};
