import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../art/bonnie.dart';
import 'muscles.dart';

/// A 3D, faceless male mannequin (or Bonnie) that demonstrates exercises and
/// can be viewed from any angle.
///
/// Keyframes are written in 2D, in the plane the movement happens in:
/// * [DummyView.side] – sagittal plane, the dummy faces +x; /// * [DummyView.front] – frontal plane (lateral raises, side plank …).
/// Angles are in degrees; torso from vertical-up, limbs from straight-down,
/// positive towards +x of that 2D drawing. World units ≈ metres, y up,
/// floor at y = 0. The joints are solved in 3D and projected through a
/// camera that orbits around the vertical axis.

enum DummyView { side, front }

enum Joint { hip, shoulder, head, nearElbow, nearWrist, farElbow, farWrist, nearKnee, nearAnkle, farKnee, farAnkle }

class Pose {
  final double torso, curve, head, neck;
  final double nThigh, nShin, fThigh, fShin;
  final double nUpper, nFore, fUpper, fFore;

  /// < 1 shortens the thighs (used for seated front-view moves).
  final double thighScale;

  /// Side view only: swings each arm / leg out of the drawing plane, around
  /// the torso's long axis (degrees, positive = away from the body's midline).
  /// Arms at 90° forward with armOut 80 point out to the sides (a fly).
  final double nArmOut, fArmOut, nLegOut, fLegOut;

  /// Shoulder elevation in metres (shrugs).
  final double shrug;

  /// Lifts the whole body (calf raises, jumps), metres.
  final double rise;

  const Pose({
    this.thighScale = 1,
    this.nArmOut = 0,
    double? fArmOut,
    this.nLegOut = 0,
    double? fLegOut,
    this.shrug = 0,
    this.rise = 0,
    this.torso = 0,
    this.curve = 0,
    this.head = 0,
    this.neck = 0,
    this.nThigh = 0,
    this.nShin = 0,
    double? fThigh,
    double? fShin,
    this.nUpper = 0,
    this.nFore = 0,
    double? fUpper,
    double? fFore,
  }) : fArmOut = fArmOut ?? nArmOut,
       fLegOut = fLegOut ?? nLegOut,
       fThigh = fThigh ?? nThigh,
       fShin = fShin ?? nShin,
       fUpper = fUpper ?? nUpper,
       fFore = fFore ?? nFore;

  static double _l(double a, double b, double t) => a + (b - a) * t;

  Pose lerp(Pose o, double t) => Pose(
    torso: _l(torso, o.torso, t),
    curve: _l(curve, o.curve, t),
    head: _l(head, o.head, t),
    neck: _l(neck, o.neck, t),
    nThigh: _l(nThigh, o.nThigh, t),
    nShin: _l(nShin, o.nShin, t),
    fThigh: _l(fThigh, o.fThigh, t),
    fShin: _l(fShin, o.fShin, t),
    nUpper: _l(nUpper, o.nUpper, t),
    nFore: _l(nFore, o.nFore, t),
    fUpper: _l(fUpper, o.fUpper, t),
    fFore: _l(fFore, o.fFore, t),
    thighScale: _l(thighScale, o.thighScale, t),
    nArmOut: _l(nArmOut, o.nArmOut, t),
    fArmOut: _l(fArmOut, o.fArmOut, t),
    nLegOut: _l(nLegOut, o.nLegOut, t),
    fLegOut: _l(fLegOut, o.fLegOut, t),
    shrug: _l(shrug, o.shrug, t),
    rise: _l(rise, o.rise, t),
  );
}

enum Kit {
  none,
  barbellBack,
  barbellHands,
  barbellHip,
  dumbbells,
  dumbbellChest,
  dumbbellNear,
  cableHands,
  cableAnkle,
  band,
  rope,
  latBar,
  kettlebell,
}

/// Static scenery: a box drawn from its 2D rectangle (in the move's plane)
/// and a depth across that plane.
class Prop {
  final Rect rect; // top > bottom, as in the 2D drawing
  final bool dark;
  final double depth; // half-depth across the plane
  const Prop(this.rect, {this.dark = false, this.depth = 0.28});
}

class Move {
  final DummyView view;
  final List<Pose> keys;
  final Joint anchor;
  final Offset anchorAt;
  final Kit kit;
  final List<Prop> props;
  final Offset? pulley;
  final int reps;
  final double secondsPerRep;
  final bool hold;

  /// The keys are points along one smooth path (down through them and back
  /// up), not separate stops: used where a bar must follow the body, like
  /// the Romanian deadlift sliding down the legs.
  final bool waypoints;

  const Move({
    required this.keys,
    this.view = DummyView.side,
    this.anchor = Joint.nearAnkle,
    this.anchorAt = Offset.zero,
    this.kit = Kit.none,
    this.props = const [],
    this.pulley,
    this.reps = 3,
    this.secondsPerRep = 2,
    this.hold = false,
    this.waypoints = false,
  });

  Duration get duration => Duration(milliseconds: (reps * secondsPerRep * 1000).round());

  /// How hard the working muscles are contracting, 0..1: peaks at the top of
  /// each rep (holds stay high and breathe a little).
  double effortAt(double t) {
    final rep = (t * reps) % 1.0;
    if (_liftAndHold) return _holdCurve(rep);
    final wave = (1 - math.cos(rep * 2 * math.pi)) / 2;
    return keys.length == 1 ? 0.75 + 0.25 * wave : wave;
  }

  /// Camera angle that shows the movement best by default.
  double get defaultYaw => view == DummyView.front ? 90 : 30;

  /// A hold with three keys: get into position once (keys 0 → 1), hold
  /// with a little breathing (1 ↔ 2), and come down only at the end.
  bool get _liftAndHold => hold && keys.length >= 3;

  /// 0 → 1 over the first 15 %, 1 while holding, 1 → 0 over the last 12 %.
  static double _holdCurve(double rep) {
    double ease(double f) => f < 0.5 ? 2 * f * f : 1 - math.pow(-2 * f + 2, 2) / 2;
    if (rep < 0.15) return ease(rep / 0.15);
    if (rep > 0.88) return ease((1 - rep) / 0.12);
    return 1;
  }

  Pose poseAt(double t) {
    if (keys.length == 1) return keys.first;
    final rep = (t * reps) % 1.0;
    if (_liftAndHold) {
      final up = _holdCurve(rep);
      if (up < 1) return keys[0].lerp(keys[1], up);
      final breath = (1 - math.cos((rep - 0.15) / 0.73 * 4 * math.pi)) / 2;
      return keys[1].lerp(keys[2], breath);
    }
    if (hold) {
      final b = (1 - math.cos(rep * 2 * math.pi)) / 2;
      return keys[0].lerp(keys[1], b);
    }
    if (waypoints) {
      final along = (1 - math.cos(rep * 2 * math.pi)) / 2 * (keys.length - 1);
      final i = along.floor().clamp(0, keys.length - 2);
      return keys[i].lerp(keys[i + 1], along - i);
    }
    final path = [...keys, ...keys.reversed.skip(1)];
    final segs = path.length - 1;
    final phase = rep * segs;
    final i = phase.floor().clamp(0, segs - 1);
    var f = phase - i;
    f = ((f - 0.08) / 0.84).clamp(0.0, 1.0);
    f = f < 0.5 ? 2 * f * f : 1 - math.pow(-2 * f + 2, 2) / 2;
    return path[i].lerp(path[i + 1], f);
  }
}

// ---------------------------------------------------------------- 3D maths

class V3 {
  final double x, y, z;
  const V3(this.x, this.y, this.z);
  static const zero = V3(0, 0, 0);
  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double k) => V3(x * k, y * k, z * k);
  V3 operator /(double k) => V3(x / k, y / k, z / k);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  V3 get unit => this / (length == 0 ? 1 : length);
}

/// Body measurements (male mannequin).
abstract final class Body {
  static const torso = 0.52, neck = 0.08, headR = 0.105;
  static const upper = 0.29, fore = 0.27, thigh = 0.44, shin = 0.43, foot = 0.14;
  static const shoulderHalf = 0.2, hipHalf = 0.1;
}

double _r(double d) => d * math.pi / 180;

class Skeleton3 {
  final Map<Joint, V3> j;
  final V3 nShoulder, fShoulder, nHip, fHip, nToe, fToe;
  final V3 up, front, lat; // torso axes
  final List<V3> torsoRing; // points of the torso solid, for its outline
  final V3 spineMid;
  Skeleton3(
    this.j,
    this.nShoulder,
    this.fShoulder,
    this.nHip,
    this.fHip,
    this.nToe,
    this.fToe,
    this.up,
    this.front,
    this.lat,
    this.torsoRing,
    this.spineMid,
  );

  V3 operator [](Joint k) => j[k]!;

  static Skeleton3 solve(Pose p, DummyView view, Joint anchor, Offset anchorAt) {
    final frontal = view == DummyView.front;
    // In-plane horizontal axis (2D +x) and the axis across the plane.
    final u = frontal ? const V3(0, 0, 1) : const V3(1, 0, 0);
    final out = frontal ? const V3(1, 0, 0) : const V3(0, 0, 1);
    const y = V3(0, 1, 0);
    V3 dir(double deg) => u * math.sin(_r(deg)) + y * -math.cos(_r(deg));
    V3 upv(double deg) => u * math.sin(_r(deg)) + y * math.cos(_r(deg));

    final up = upv(p.torso);
    // Sagittal: shoulders sit side by side across the plane. Frontal: they
    // lie in the plane, tilting with the torso.
    final across = frontal ? u * math.cos(_r(p.torso)) + y * -math.sin(_r(p.torso)) : out;
    final front = frontal ? out : up.cross(out); // direction the chest faces
    const hip = V3.zero;
    final shoulder = hip + up * Body.torso;
    final lift = up * p.shrug;
    final nSh = shoulder + across * Body.shoulderHalf + lift, fSh = shoulder - across * Body.shoulderHalf + lift;
    final nHip = hip + across * Body.hipHalf, fHip = hip - across * Body.hipHalf;
    final head = shoulder + upv(p.torso + p.neck) * (Body.neck + Body.headR) + (frontal ? across : front) * p.head;
    // Rotation around the torso axis (Rodrigues); near side turns towards +out.
    V3 swing(V3 v, double deg, bool near) {
      if (frontal || deg == 0) return v;
      final a = _r(near ? -deg : deg);
      return v * math.cos(a) + up.cross(v) * math.sin(a) + up * (up.dot(v) * (1 - math.cos(a)));
    }

    final nElbow = nSh + swing(dir(p.nUpper), p.nArmOut, true) * Body.upper;
    final nWrist = nElbow + swing(dir(p.nFore), p.nArmOut, true) * Body.fore;
    final fElbow = fSh + swing(dir(p.fUpper), p.fArmOut, false) * Body.upper;
    final fWrist = fElbow + swing(dir(p.fFore), p.fArmOut, false) * Body.fore;
    final nKnee = nHip + swing(dir(p.nThigh), p.nLegOut, true) * Body.thigh * p.thighScale;
    final nAnkle = nKnee + swing(dir(p.nShin), p.nLegOut, true) * Body.shin;
    final fKnee = fHip + swing(dir(p.fThigh), p.fLegOut, false) * Body.thigh * p.thighScale;
    final fAnkle = fKnee + swing(dir(p.fShin), p.fLegOut, false) * Body.shin;
    // Feet point forward, perpendicular to the shin (frontal: towards the viewer).
    // On tiptoe (rise) the foot points down so the toes stay on the floor.
    final tip = math.min(p.rise, Body.foot * 0.9);
    V3 toe(V3 ankle, double shin) => frontal
        ? ankle + out * Body.foot + y * -0.02
        : tip > 0.005
        ? ankle + u * math.sqrt(Body.foot * Body.foot - tip * tip) + y * -tip
        : ankle + (u * math.cos(_r(shin)) + y * math.sin(_r(shin))) * Body.foot;

    // Torso solid: rings at shoulders, chest, waist and hips (V-taper).
    final curveDir = frontal ? out : up.cross(out);
    final spineMid = hip + up * (Body.torso / 2) + curveDir * -p.curve;
    final ring = <V3>[];
    for (final (h, w, d) in const [
      (1.0, 0.2, 0.09),
      (0.78, 0.19, 0.12),
      (0.45, 0.14, 0.09),
      (0.12, 0.15, 0.1),
      (-0.06, 0.13, 0.09),
    ]) {
      // Follow the spine curve (quadratic through hip, mid, shoulder).
      final t = h.clamp(0.0, 1.0);
      final c =
          hip * ((1 - t) * (1 - t)) + (spineMid * 2 - (hip + shoulder) / 2) * (2 * t * (1 - t)) + shoulder * (t * t);
      final center = h < 0 ? hip + up * (h * Body.torso) : c;
      for (var k = 0; k < 10; k++) {
        final a = k / 10 * 2 * math.pi;
        ring.add(center + across * (math.cos(a) * w) + front * (math.sin(a) * d));
      }
    }

    var joints = {
      Joint.hip: hip,
      Joint.shoulder: shoulder,
      Joint.head: head,
      Joint.nearElbow: nElbow,
      Joint.nearWrist: nWrist,
      Joint.farElbow: fElbow,
      Joint.farWrist: fWrist,
      Joint.nearKnee: nKnee,
      Joint.nearAnkle: nAnkle,
      Joint.farKnee: fKnee,
      Joint.farAnkle: fAnkle,
    };
    // Anchor: the 2D anchor point lies in the move's plane (across = 0).
    final a = joints[anchor]!;
    final target = u * anchorAt.dx + y * (anchorAt.dy + p.rise) + out * a.dot(out);
    final shift = target - a;
    joints = joints.map((k, v) => MapEntry(k, v + shift));
    return Skeleton3(
      joints,
      nSh + shift,
      fSh + shift,
      nHip + shift,
      fHip + shift,
      toe(nAnkle, p.nShin) + shift,
      toe(fAnkle, p.fShin) + shift,
      up,
      front,
      across,
      [for (final r in ring) r + shift],
      spineMid + shift,
    );
  }
}

/// Orbiting camera: yaw 0 looks at the dummy's right side (+z), 90 at its
/// front, 180 at its left side, 270 at its back.
class Camera {
  final double yaw;
  const Camera(this.yaw);
  double get _s => math.sin(_r(yaw));
  double get _c => math.cos(_r(yaw));

  /// Screen x (right) and y (up) in world units, plus depth (larger = closer).
  (double, double, double) project(V3 p) => (p.x * _c - p.z * _s, p.y, p.x * _s + p.z * _c);
}

class DummyColors {
  final Color body, bodyFar, outline, joint, kit, kitDark, floor, prop, outfit;
  const DummyColors({
    required this.outfit,
    required this.body,
    required this.bodyFar,
    required this.outline,
    required this.joint,
    required this.kit,
    required this.kitDark,
    required this.floor,
    required this.prop,
  });

  factory DummyColors.of(ThemeData t, {bool bonnie = false}) {
    final dark = t.brightness == Brightness.dark;
    if (bonnie) {
      return DummyColors(
        outfit: const Color(0xFFF6B3CF),
        body: const Color(0xFFF2D9B6),
        bodyFar: const Color(0xFFD3A47A),
        outline: const Color(0xFFB98557),
        joint: const Color(0xFFE2B184),
        kit: t.colorScheme.primary,
        kitDark: dark ? const Color(0xFF4A5068) : const Color(0xFF5C6275),
        floor: t.colorScheme.outlineVariant,
        prop: dark ? const Color(0xFF2E3348) : const Color(0xFFD6D9E2),
      );
    }
    return DummyColors(
      outfit: dark ? const Color(0xFFD9DEEA) : const Color(0xFF9AA3B8),
      body: dark ? const Color(0xFFD9DEEA) : const Color(0xFF9AA3B8),
      bodyFar: dark ? const Color(0xFF8C95AA) : const Color(0xFFC9CED9),
      outline: dark ? const Color(0xFF9EA7BC) : const Color(0xFF6D768C),
      joint: dark ? const Color(0xFFB4BCCD) : const Color(0xFF7D869B),
      kit: t.colorScheme.primary,
      kitDark: dark ? const Color(0xFF4A5068) : const Color(0xFF5C6275),
      floor: t.colorScheme.outlineVariant,
      prop: dark ? const Color(0xFF2E3348) : const Color(0xFFD6D9E2),
    );
  }
}

/// One thing to draw, sorted far → near.
class _Part {
  final double depth;
  final void Function() draw;
  _Part(this.depth, this.draw);
}

class DummyPainter extends CustomPainter {
  DummyPainter(this.move, this.t, this.colors, this.bounds, {this.yaw, this.bonnie = false, this.muscles});

  final Move move;
  final double t;
  final DummyColors colors;
  final Rect bounds;
  final double? yaw;
  final bool bonnie;
  final MuscleTargets? muscles;

  /// Screen-space box (world units) containing the clip from every camera
  /// angle, so the picture doesn't jump when the view changes.
  static Rect boundsOf(Move m) {
    var r = const Rect.fromLTRB(-0.3, 0, 0.3, 0.3);
    for (var a = 0; a < 360; a += 45) {
      final cam = Camera(a.toDouble());
      for (var i = 0; i <= 24; i++) {
        final s = Skeleton3.solve(m.poseAt(i / 24), m.view, m.anchor, m.anchorAt);
        for (final p in [...s.j.values, s.nToe, s.fToe]) {
          final (x, y, _) = cam.project(p);
          r = r.expandToInclude(Rect.fromCircle(center: Offset(x, y), radius: 0.17));
        }
      }
      for (final p in m.props) {
        for (final c in _boxCorners(m, p)) {
          final (x, y, _) = cam.project(c);
          r = r.expandToInclude(Rect.fromCircle(center: Offset(x, y), radius: 0.01));
        }
      }
    }
    return Rect.fromLTRB(r.left, math.min(r.top, 0), r.right, r.bottom).inflate(0.06);
  }

  static List<V3> _boxCorners(Move m, Prop p) {
    final frontal = m.view == DummyView.front;
    final out = <V3>[];
    for (final x in [p.rect.left, p.rect.right]) {
      for (final yv in [p.rect.top, p.rect.bottom]) {
        for (final d in [-p.depth, p.depth]) {
          out.add(frontal ? V3(d, yv, x) : V3(x, yv, d));
        }
      }
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cam = Camera(yaw ?? move.defaultYaw);
    final scale = math.min(size.width / bounds.width, size.height / bounds.height);
    final dx = (size.width - bounds.width * scale) / 2, dy = (size.height - bounds.height * scale) / 2;
    Offset w(V3 p) {
      final (x, y, _) = cam.project(p);
      return Offset(dx + (x - bounds.left) * scale, size.height - dy - (y - bounds.top) * scale);
    }

    double depth(V3 p) => cam.project(p).$3;
    final unit = scale;
    final pose = move.poseAt(t);
    final s = Skeleton3.solve(pose, move.view, move.anchor, move.anchorAt);

    // Floor: an ellipse "mat" so the angle reads as 3D.
    final c0 = w(V3(s[Joint.hip].x, 0, s[Joint.hip].z));
    canvas.drawOval(
      Rect.fromCenter(center: c0, width: bounds.width * scale * 0.95, height: 0.22 * unit),
      Paint()..color = colors.floor.withValues(alpha: 0.35),
    );

    final parts = <_Part>[];
    final fill = Paint()..style = PaintingStyle.fill;

    // Props (boxes).
    for (final p in move.props) {
      final corners = _boxCorners(move, p);
      final pts = corners.map(w).toList();
      parts.add(
        _Part(corners.map(depth).reduce(math.min) - 0.5, () {
          canvas.drawPath(_hull(pts), fill..color = p.dark ? colors.kitDark : colors.prop);
        }),
      );
    }

    void capsule(V3 a, V3 b, double ra, double rb, Color color, {double bias = 0}) {
      parts.add(
        _Part((depth(a) + depth(b)) / 2 + bias, () {
          final pa = w(a), pb = w(b);
          final d = pb - pa;
          final len = d.distance;
          final n = len == 0 ? const Offset(0, 1) : Offset(-d.dy, d.dx) / len;
          final path = Path()
            ..moveTo(pa.dx + n.dx * ra * unit, pa.dy + n.dy * ra * unit)
            ..lineTo(pb.dx + n.dx * rb * unit, pb.dy + n.dy * rb * unit)
            ..lineTo(pb.dx - n.dx * rb * unit, pb.dy - n.dy * rb * unit)
            ..lineTo(pa.dx - n.dx * ra * unit, pa.dy - n.dy * ra * unit)
            ..close();
          fill.color = color;
          canvas.drawPath(path, fill);
          canvas.drawCircle(pa, ra * unit, fill);
          canvas.drawCircle(pb, rb * unit, fill);
        }),
      );
    }

    final fluff = bonnie ? 1.25 : 1.0;
    // Which side is nearer the camera decides the shade.
    final nearCloser = depth(s.nShoulder) >= depth(s.fShoulder);
    Color shade(bool nearSide) => nearSide == nearCloser ? colors.body : colors.bodyFar;

    for (final near in [true, false]) {
      final c = shade(near);
      final sh = near ? s.nShoulder : s.fShoulder;
      final el = s[near ? Joint.nearElbow : Joint.farElbow], wr = s[near ? Joint.nearWrist : Joint.farWrist];
      final hp = near ? s.nHip : s.fHip;
      final kn = s[near ? Joint.nearKnee : Joint.farKnee], an = s[near ? Joint.nearAnkle : Joint.farAnkle];
      final toe = near ? s.nToe : s.fToe;
      capsule(sh, el, 0.058 * fluff, 0.044 * fluff, c);
      capsule(el, wr, 0.046 * fluff, 0.033 * fluff, c);
      final hand = wr + (wr - el).unit * 0.05;
      capsule(wr, hand, 0.034 * fluff, 0.036 * fluff, c, bias: 0.001);
      capsule(hp, kn, 0.08 * fluff, 0.056 * fluff, c);
      // Bonnie's pink gym shorts.
      if (bonnie) capsule(hp, hp + (kn - hp) * 0.42, 0.088 * fluff, 0.078 * fluff, colors.outfit, bias: 0.002);
      capsule(kn, an, 0.056 * fluff, 0.038 * fluff, c);
      capsule(an, toe, 0.036 * fluff, 0.03 * fluff, c, bias: 0.001);
      // Mannequin ball joints.
      if (!bonnie) {
        for (final jt in [el, kn]) {
          parts.add(_Part(depth(jt) + 0.002, () => canvas.drawCircle(w(jt), 0.03 * unit, fill..color = colors.joint)));
        }
      }
    }

    // Torso: outline of the solid's rings (chest, V-taper, pelvis).
    final torsoPts = s.torsoRing.map(w).toList();
    parts.add(
      _Part(depth(s.spineMid), () {
        final hull = _hull(torsoPts);
        canvas.drawPath(hull, fill..color = colors.outfit);
        canvas.drawPath(
          hull,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.012 * unit
            ..color = colors.outline.withValues(alpha: 0.45),
        );
        // A subtle chest line so the front reads as front.
        final chest = s[Joint.shoulder] - s.up * 0.18 + s.front * 0.11;
        if (depth(chest) > depth(s.spineMid)) {
          canvas.drawArc(
            Rect.fromCenter(center: w(chest), width: 0.22 * unit, height: 0.09 * unit),
            0.2,
            math.pi - 0.4,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.01 * unit
              ..color = colors.outline.withValues(alpha: 0.5),
          );
        }
      }),
    );

    _muscles(canvas, parts, s, w, depth, unit, cam, fluff);

    if (bonnie) {
      // A little fluffy tail, at the back of the hips.
      final tail = s[Joint.hip] - s.front * 0.13 + s.up * 0.06;
      parts.add(
        _Part(depth(tail), () {
          for (var i = 0; i < 5; i++) {
            canvas.drawCircle(
              w(tail) + Offset(math.cos(i * 1.3) * 0.03 * unit, math.sin(i * 1.3) * 0.03 * unit),
              0.035 * unit,
              fill..color = const Color(0xFFE2B184),
            );
          }
        }),
      );
    }

    // Neck + head.
    capsule(s[Joint.shoulder], s[Joint.head], 0.05 * fluff, 0.045, colors.body);
    parts.add(
      _Part(depth(s[Joint.head]) + 0.01, () {
        final h = w(s[Joint.head]);
        // Facing away from the camera: back of the head, no face.
        final away = cam.project(s.front).$3 < -0.35;
        if (bonnie && away) {
          final r = Body.headR * 1.45 * unit;
          for (final dx in [-1.0, 1.0]) {
            canvas.drawOval(
              Rect.fromCenter(center: h + Offset(dx * r * 0.85, r * 0.45), width: r * 0.8, height: r * 1.5),
              fill..color = const Color(0xFFC98E5E),
            );
          }
          canvas.drawCircle(h, r, fill..color = colors.body);
          for (var i = 0; i < 10; i++) {
            canvas.drawCircle(
              h + Offset(math.cos(i * 0.63) * r * 0.85, math.sin(i * 0.63) * r * 0.85),
              r * 0.25,
              fill..color = colors.body,
            );
          }
          paintBow(canvas, h - Offset(0, r * 0.95), r * 1.1);
        } else if (bonnie) {
          final size = Body.headR * 2.9 * unit / 0.6;
          canvas.save();
          canvas.translate(h.dx - size * 0.5, h.dy - size * 0.53);
          paintBonnie(canvas, size, background: false, bow: true);
          canvas.restore();
        } else {
          canvas.drawOval(
            Rect.fromCenter(center: h, width: Body.headR * 1.75 * unit, height: Body.headR * 2.2 * unit),
            fill..color = colors.body,
          );
        }
      }),
    );

    _kit(canvas, parts, s, w, depth, unit, cam);

    parts.sort((a, b) => a.depth.compareTo(b.depth));
    for (final p in parts) {
      p.draw();
    }
  }

  /// Muscle bellies on the body surface. Every muscle gets a faint shape so
  /// the figure reads as anatomy; the ones this exercise works glow red
  /// (helpers orange), brighter as they contract.
  void _muscles(
    Canvas canvas,
    List<_Part> parts,
    Skeleton3 s,
    Offset Function(V3) w,
    double Function(V3) depth,
    double unit,
    Camera cam,
    double fluff,
  ) {
    final targets = muscles;
    final effort = move.effortAt(t);
    const red = Color(0xFFE0362C), orange = Color(0xFFF08A4B);
    Color? colorOf(Muscle m) {
      if (targets != null && targets.primary.contains(m)) {
        return Color.lerp(colors.body, red, 0.78 + 0.22 * effort);
      }
      if (targets != null && targets.secondary.contains(m)) {
        return Color.lerp(colors.body, orange, 0.6 + 0.25 * effort);
      }
      // Bonnie is a soft toy: no anatomy lines, only the working muscles.
      return bonnie ? null : colors.outline.withValues(alpha: 0.16);
    }

    // A spindle (pointed at both ends) from a to b, bulging along the screen
    // normal; [n] is the surface direction it sits on, used to hide it when
    // it faces away and to fade it towards the silhouette.
    void belly(Muscle m, V3 a, V3 b, V3 n, double r, double baseDepth) {
      final c = colorOf(m);
      if (c == null) return;
      final facing = cam.project(n.unit).$3;
      if (facing < -0.35) return;
      final fade = ((facing + 0.35) / 0.45).clamp(0.0, 1.0);
      parts.add(
        _Part(baseDepth + 0.0006, () {
          final pa = w(a), pb = w(b);
          final d = pb - pa;
          final len = d.distance;
          if (len < 0.5) return;
          final nn = Offset(-d.dy, d.dx) / len;
          final mid = (pa + pb) / 2;
          final bulge = r * unit * 2;
          final path = Path()
            ..moveTo(pa.dx, pa.dy)
            ..quadraticBezierTo(mid.dx + nn.dx * bulge, mid.dy + nn.dy * bulge, pb.dx, pb.dy)
            ..quadraticBezierTo(mid.dx - nn.dx * bulge, mid.dy - nn.dy * bulge, pa.dx, pa.dy)
            ..close();
          canvas.drawPath(path, Paint()..color = c.withValues(alpha: c.a * fade));
        }),
      );
    }

    V3 perp(V3 v, V3 bone) => v - bone * v.dot(bone);
    V3 lerp(V3 a, V3 b, double k) => a + (b - a) * k;

    // Limbs: anterior = hinge axis × bone (front of thigh / upper arm).
    void limb(V3 a, V3 b, double ra, double rb, bool near, List<(Muscle, double, double, String)> spec) {
      final bone = (b - a).unit;
      var ant = s.lat.cross(bone);
      if (ant.length < 0.2) ant = perp(s.front, bone);
      ant = ant.unit;
      final lateral = perp(near ? s.lat : s.lat * -1, bone).unit;
      final base = (depth(a) + depth(b)) / 2;
      for (final (m, k0, k1, side) in spec) {
        final n = switch (side) {
          'ant' => ant,
          'post' => ant * -1,
          'lat' => lateral,
          'med' => lateral * -1,
          _ => (ant + lateral).unit,
        };
        final r = (ra + (rb - ra) * (k0 + k1) / 2) * fluff;
        final pa = lerp(a, b, k0) + n * r * 0.3, pb = lerp(a, b, k1) + n * r * 0.3;
        belly(m, pa, pb, n, r * 0.62, base);
      }
    }

    for (final near in [true, false]) {
      final sh = near ? s.nShoulder : s.fShoulder;
      final el = s[near ? Joint.nearElbow : Joint.farElbow], wr = s[near ? Joint.nearWrist : Joint.farWrist];
      final hp = near ? s.nHip : s.fHip;
      final kn = s[near ? Joint.nearKnee : Joint.farKnee], an = s[near ? Joint.nearAnkle : Joint.farAnkle];
      limb(sh, el, 0.058, 0.044, near, [
        (Muscle.frontDelts, -0.05, 0.38, 'ant'),
        (Muscle.sideDelts, -0.08, 0.4, 'lat'),
        (Muscle.rearDelts, -0.05, 0.38, 'post'),
        (Muscle.biceps, 0.4, 0.92, 'ant'),
        (Muscle.triceps, 0.36, 0.92, 'post'),
      ]);
      limb(el, wr, 0.046, 0.033, near, [(Muscle.forearms, 0.06, 0.62, 'post'), (Muscle.forearms, 0.06, 0.62, 'ant')]);
      limb(hp, kn, 0.08, 0.056, near, [
        (Muscle.quads, 0.14, 0.9, 'ant'),
        (Muscle.hamstrings, 0.16, 0.9, 'post'),
        (Muscle.adductors, 0.04, 0.6, 'med'),
        (Muscle.abductors, -0.05, 0.3, 'lat'),
      ]);
      limb(kn, an, 0.056, 0.038, near, [(Muscle.calves, 0.08, 0.6, 'post')]);
    }

    // Torso: points on the spine curve, offset to the surface.
    final hip = s[Joint.hip], top = s[Joint.shoulder];
    final ctrl = s.spineMid * 2 - (hip + top) / 2;
    V3 spine(double k) => hip * ((1 - k) * (1 - k)) + ctrl * (2 * k * (1 - k)) + top * (k * k);
    final f = s.front, l = s.lat, u = s.up;
    final torsoDepth = depth(s.spineMid);
    void torso(Muscle m, V3 a, V3 b, V3 n, double r, {double? over}) =>
        belly(m, a, b, n, r * 1.25, math.max(torsoDepth, over ?? torsoDepth));
    torso(Muscle.abs, spine(0.66) + f * 0.07, spine(0.14) + f * 0.07, f, 0.045);
    torso(Muscle.upperBack, spine(0.95) - f * 0.05, spine(0.6) - f * 0.06, f * -1, 0.055);
    for (final k in [1.0, -1.0]) {
      final side = l * k;
      // Glutes and outer hip sit over the top of the thigh, so they draw
      // above it.
      final hp = k > 0 ? s.nHip : s.fHip, kn = s[k > 0 ? Joint.nearKnee : Joint.farKnee];
      final thighDepth = (depth(hp) + depth(kn)) / 2 + 0.001;
      torso(Muscle.chest, spine(0.8) + f * 0.08 + side * 0.02, spine(0.8) + f * 0.07 + side * 0.16, f, 0.05);
      torso(
        Muscle.obliques,
        spine(0.58) + side * 0.1 + f * 0.03,
        spine(0.12) + side * 0.11 + f * 0.03,
        (f + side).unit,
        0.03,
      );
      torso(
        Muscle.lats,
        spine(0.86) + side * 0.14 - f * 0.03,
        spine(0.36) + side * 0.08 - f * 0.05,
        (f * -0.6 + side * 0.8).unit,
        0.05,
      );
      torso(
        Muscle.traps,
        spine(1.0) + side * 0.02 - f * 0.04 + u * 0.03,
        spine(0.98) + side * 0.15 - f * 0.03,
        (f * -0.5 + u * 0.5).unit,
        0.03,
      );
      torso(
        Muscle.lowerBack,
        spine(0.5) + side * 0.035 - f * 0.06,
        spine(0.08) + side * 0.035 - f * 0.07,
        f * -1,
        0.025,
      );
      torso(
        Muscle.glutes,
        hip + side * 0.07 - f * 0.06 + u * 0.03,
        hip + side * 0.08 - f * 0.05 - u * 0.11,
        (f * -0.85 + side * 0.4).unit,
        0.065,
        over: thighDepth,
      );
      torso(Muscle.abductors, hip + side * 0.13 + u * 0.06, hip + side * 0.13 - u * 0.04, side, 0.03, over: thighDepth);
    }
  }

  void _kit(
    Canvas canvas,
    List<_Part> parts,
    Skeleton3 s,
    Offset Function(V3) w,
    double Function(V3) depth,
    double unit,
    Camera cam,
  ) {
    final lat = move.view == DummyView.front ? const V3(1, 0, 0) : const V3(0, 0, 1);
    final kit = Paint()..color = colors.kit;
    final dark = Paint()..color = colors.kitDark;
    final line = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final mid = (s[Joint.nearWrist] + s[Joint.farWrist]) / 2;
    // How face-on a disk whose normal is [lat] looks.
    final faceOn = cam.project(lat).$3.abs();

    void plate(V3 c, double r) => parts.add(
      _Part(depth(c), () {
        final p = w(c);
        final rect = Rect.fromCenter(center: p, width: r * 2 * math.max(0.18, faceOn) * unit, height: r * 2 * unit);
        canvas.drawOval(rect, kit);
        canvas.drawOval(Rect.fromCenter(center: p, width: rect.width * 0.3, height: rect.height * 0.3), dark);
      }),
    );
    void bar(V3 a, V3 b, double width) => parts.add(
      _Part((depth(a) + depth(b)) / 2, () {
        canvas.drawLine(
          w(a),
          w(b),
          line
            ..color = colors.kitDark
            ..strokeWidth = width * unit,
        );
      }),
    );
    void barbell(V3 c) {
      bar(c + lat * 0.62, c - lat * 0.62, 0.025);
      plate(c + lat * 0.5, 0.17);
      plate(c - lat * 0.5, 0.17);
    }

    void dumbbell(V3 c, {bool vertical = false}) {
      final axis = vertical ? const V3(0, 1, 0) : lat;
      bar(c + axis * 0.1, c - axis * 0.1, 0.03);
      for (final e in [c + axis * 0.09, c - axis * 0.09]) {
        parts.add(_Part(depth(e), () => canvas.drawCircle(w(e), 0.05 * unit, dark)));
      }
    }

    switch (move.kit) {
      case Kit.barbellBack:
        barbell(s[Joint.shoulder] - s.front * 0.08 - s.up * 0.02);
      case Kit.barbellHands || Kit.latBar:
        if (move.kit == Kit.latBar) {
          bar(mid + lat * 0.45, mid - lat * 0.45, 0.03);
        } else {
          barbell(mid);
        }
      case Kit.barbellHip:
        barbell(s[Joint.hip] + s.up * 0.02 + s.front * 0.13);
      case Kit.dumbbells:
        dumbbell(s[Joint.nearWrist]);
        dumbbell(s[Joint.farWrist]);
      case Kit.dumbbellNear:
        dumbbell(s[Joint.nearWrist]);
      case Kit.dumbbellChest:
        dumbbell(mid + s.front * 0.03, vertical: true);
      case Kit.kettlebell:
        parts.add(_Part(depth(mid), () => canvas.drawCircle(w(mid - const V3(0, 0.1, 0)), 0.08 * unit, kit)));
      case Kit.band:
        parts.add(
          _Part(depth(mid) + 0.05, () {
            canvas.drawLine(
              w(s[Joint.nearWrist]),
              w(s[Joint.farWrist]),
              line
                ..color = colors.kit
                ..strokeWidth = 0.025 * unit,
            );
          }),
        );
      case Kit.rope:
        final rot = (t * move.reps * 2) % 1.0 * 2 * math.pi;
        final hw = (s[Joint.nearWrist] - s[Joint.farWrist]).length / 2 + 0.05;
        final radius = (mid.y - s[Joint.nearAnkle].y) + 0.12;
        final down = const V3(0, -1, 0);
        final fwd = lat.cross(down) * -1;
        final pts = <V3>[
          for (var i = 0; i <= 24; i++)
            () {
              final a = i / 24 * math.pi;
              final r = (down * math.cos(rot) + fwd * math.sin(rot)) * (radius * math.sin(a));
              return mid + lat * (hw * math.cos(a)) + r;
            }(),
        ];
        for (var i = 0; i < pts.length - 1; i++) {
          parts.add(
            _Part((depth(pts[i]) + depth(pts[i + 1])) / 2, () {
              canvas.drawLine(
                w(pts[i]),
                w(pts[i + 1]),
                line
                  ..color = colors.kit
                  ..strokeWidth = 0.012 * unit,
              );
            }),
          );
        }
      default:
        break;
    }
    if (move.pulley != null) {
      final pulley = move.view == DummyView.front
          ? V3(0, move.pulley!.dy, move.pulley!.dx)
          : V3(move.pulley!.dx, move.pulley!.dy, 0);
      final to = move.kit == Kit.cableAnkle ? s[Joint.nearAnkle] : mid;
      parts.add(
        _Part(depth(pulley) - 0.3, () {
          canvas.drawLine(
            w(pulley),
            w(to),
            line
              ..color = colors.kitDark
              ..strokeWidth = 0.012 * unit,
          );
          canvas.drawCircle(w(pulley), 0.035 * unit, dark);
          if (move.kit != Kit.cableAnkle) canvas.drawCircle(w(to), 0.03 * unit, kit);
        }),
      );
    }
  }

  /// Convex hull of screen points as a path (monotone chain).
  static Path _hull(List<Offset> pts) {
    final p = [...pts]..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
    double cross(Offset o, Offset a, Offset b) => (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    final lower = <Offset>[], upper = <Offset>[];
    for (final q in p) {
      while (lower.length >= 2 && cross(lower[lower.length - 2], lower.last, q) <= 0) {
        lower.removeLast();
      }
      lower.add(q);
    }
    for (final q in p.reversed) {
      while (upper.length >= 2 && cross(upper[upper.length - 2], upper.last, q) <= 0) {
        upper.removeLast();
      }
      upper.add(q);
    }
    final h = [...lower..removeLast(), ...upper..removeLast()];
    final path = Path();
    for (var i = 0; i < h.length; i++) {
      i == 0 ? path.moveTo(h[i].dx, h[i].dy) : path.lineTo(h[i].dx, h[i].dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(DummyPainter old) =>
      old.t != t ||
      old.move != move ||
      old.colors != colors ||
      old.yaw != yaw ||
      old.bonnie != bonnie ||
      old.muscles != muscles;
}

/// Loops a [Move] in one continuous 360° view: the camera slowly orbits
/// the demonstrator so every angle is covered in a single clip. Drag to turn
/// by hand, tap to pause.
class DummyPlayer extends StatefulWidget {
  const DummyPlayer({
    super.key,
    required this.move,
    this.playing = true,
    this.bonnie = false,
    this.controls = true,
    this.muscles,
  });

  final Move move;
  final MuscleTargets? muscles;
  final bool playing;
  final bool bonnie;
  final bool controls;

  /// One full turn around the demonstrator.
  static const orbit = Duration(seconds: 16);

  @override
  State<DummyPlayer> createState() => _DummyPlayerState();
}

class _DummyPlayerState extends State<DummyPlayer> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.move.duration);
  late final AnimationController _orbit = AnimationController(vsync: this, duration: DummyPlayer.orbit);
  late Rect _bounds = DummyPainter.boundsOf(widget.move);
  double _dragYaw = 0;
  bool _paused = false;

  bool get _running => widget.playing && !_paused;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  void _sync() {
    if (_running) {
      if (!_c.isAnimating) _c.repeat();
      if (widget.controls && !_orbit.isAnimating) _orbit.repeat();
    } else {
      _c.stop();
      _orbit.stop();
    }
  }

  @override
  void didUpdateWidget(DummyPlayer old) {
    super.didUpdateWidget(old);
    if (old.move != widget.move) {
      _bounds = DummyPainter.boundsOf(widget.move);
      _c.duration = widget.move.duration;
    }
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    _orbit.dispose();
    super.dispose();
  }

  // Starts from the angle that shows the movement best, then goes round.
  double get _yaw => widget.move.defaultYaw + _dragYaw + (widget.controls ? _orbit.value * 360 : 0);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final colors = DummyColors.of(t, bonnie: widget.bonnie);
    final player = AnimatedBuilder(
      animation: Listenable.merge([_c, _orbit]),
      builder: (_, _) => CustomPaint(
        painter: DummyPainter(
          widget.move,
          _c.value,
          colors,
          _bounds,
          yaw: _yaw,
          bonnie: widget.bonnie,
          muscles: widget.muscles,
        ),
        size: Size.infinite,
      ),
    );
    if (!widget.controls) return player;
    return GestureDetector(
      key: const Key('player360'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        _paused = !_paused;
        _sync();
      }),
      onHorizontalDragUpdate: (d) => setState(() => _dragYaw -= d.delta.dx * 0.6),
      child: Stack(
        children: [
          Positioned.fill(child: player),
          Positioned(
            left: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: t.colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.threesixty, size: 14, color: t.colorScheme.primary),
                  const SizedBox(width: 4),
                  Text('360°', style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.primary)),
                ],
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 2,
            child: Text(
              _paused ? 'Paused · tap to play' : 'Drag to turn · tap to pause',
              style: t.textTheme.labelSmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
          ),
          if (_paused) Center(child: Icon(Icons.play_circle_fill, size: 56, color: t.colorScheme.primary)),
        ],
      ),
    );
  }
}
