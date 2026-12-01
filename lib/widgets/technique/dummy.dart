import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A faceless mannequin that demonstrates exercises.
///
/// World units are metres-ish, y points up, the floor is y = 0. In the side
/// view the dummy faces +x. Angles are in degrees:
/// * torso: from vertical-up, positive leaning towards +x;
/// * limbs: from straight-down, positive swinging towards +x.
/// In the front view the "near" limbs hang from the right side (+x) of the
/// body and the "far" ones from the left side (-x).

enum DummyView { side, front }

enum Joint { hip, shoulder, head, nearElbow, nearWrist, farElbow, farWrist, nearKnee, nearAnkle, farKnee, farAnkle }

class Pose {
  final double torso, curve, head, neck;
  final double nThigh, nShin, fThigh, fShin;
  final double nUpper, nFore, fUpper, fFore;

  /// < 1 shortens the thighs, for a thigh pointing at the viewer (front view, seated).
  final double thighScale;

  const Pose({
    this.thighScale = 1,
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
  }) : fThigh = fThigh ?? nThigh,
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

/// Static scenery: bench, box, machine pad, wall.
class Prop {
  final Rect rect; // world coordinates, top > bottom
  final bool dark;
  const Prop(this.rect, {this.dark = false});
}

class Move {
  final DummyView view;
  final List<Pose> keys;
  final Joint anchor;
  final Offset anchorAt;
  final Kit kit;
  final List<Prop> props;

  /// Pulley position for cable exercises.
  final Offset? pulley;
  final int reps;
  final double secondsPerRep;

  /// Holds (planks) breathe gently instead of moving between keys.
  final bool hold;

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
  });

  Duration get duration => Duration(milliseconds: (reps * secondsPerRep * 1000).round());

  /// Pose at time [t] in [0, 1) of the whole clip.
  Pose poseAt(double t) {
    if (keys.length == 1) return keys.first;
    final rep = (t * reps) % 1.0;
    if (hold) {
      final b = (1 - math.cos(rep * 2 * math.pi)) / 2;
      return keys[0].lerp(keys[1], b);
    }
    // There and back: 0 → 1 → … → n-1 → … → 0 with short pauses at the ends.
    final path = [...keys, ...keys.reversed.skip(1)];
    final segs = path.length - 1;
    final phase = rep * segs;
    final i = phase.floor().clamp(0, segs - 1);
    var f = phase - i;
    f = ((f - 0.08) / 0.84).clamp(0.0, 1.0); // brief pause at each key
    f = f < 0.5 ? 2 * f * f : 1 - math.pow(-2 * f + 2, 2) / 2; // ease in-out
    return path[i].lerp(path[i + 1], f);
  }
}

/// Segment lengths.
abstract final class Body {
  static const torso = 0.52, neck = 0.07, headR = 0.1;
  static const upper = 0.29, fore = 0.27, thigh = 0.44, shin = 0.43, foot = 0.13;
  static const shoulderHalf = 0.19, hipHalf = 0.1;
}

Offset _dir(double deg) => Offset(math.sin(deg * math.pi / 180), -math.cos(deg * math.pi / 180));
Offset _up(double deg) => Offset(math.sin(deg * math.pi / 180), math.cos(deg * math.pi / 180));

class Skeleton {
  final Map<Joint, Offset> j;
  final Offset nShoulder, fShoulder, nHip, fHip;
  final Offset nToe, fToe;
  final Offset spineCtrl;
  Skeleton(this.j, this.nShoulder, this.fShoulder, this.nHip, this.fHip, this.nToe, this.fToe, this.spineCtrl);

  Offset operator [](Joint k) => j[k]!;

  static Skeleton solve(Pose p, DummyView view, Joint anchor, Offset anchorAt) {
    var hip = Offset.zero;
    final up = _up(p.torso);
    final shoulder = hip + up * Body.torso;
    final front = view == DummyView.front;
    final across = Offset(math.cos(p.torso * math.pi / 180), -math.sin(p.torso * math.pi / 180));
    final nSh = front ? shoulder + across * Body.shoulderHalf : shoulder;
    final fSh = front ? shoulder - across * Body.shoulderHalf : shoulder;
    final nHip = front ? hip + across * Body.hipHalf : hip;
    final fHip = front ? hip - across * Body.hipHalf : hip;
    final head = shoulder + _up(p.torso + p.neck) * (Body.neck + Body.headR) + across * p.head;
    final nElbow = nSh + _dir(p.nUpper) * Body.upper;
    final nWrist = nElbow + _dir(p.nFore) * Body.fore;
    final fElbow = fSh + _dir(p.fUpper) * Body.upper;
    final fWrist = fElbow + _dir(p.fFore) * Body.fore;
    final nKnee = nHip + _dir(p.nThigh) * Body.thigh * p.thighScale;
    final nAnkle = nKnee + _dir(p.nShin) * Body.shin;
    final fKnee = fHip + _dir(p.fThigh) * Body.thigh * p.thighScale;
    final fAnkle = fKnee + _dir(p.fShin) * Body.shin;
    // Feet point forward, perpendicular to the shin (front view: down/out).
    Offset toe(Offset ankle, double shin, bool near) => front
        ? ankle + Offset(near ? 0.05 : -0.05, -0.02)
        : ankle + Offset(math.cos(shin * math.pi / 180), math.sin(shin * math.pi / 180)) * Body.foot;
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
    final shift = anchorAt - joints[anchor]!;
    joints = joints.map((k, v) => MapEntry(k, v + shift));
    final mid = (hip + shoulder) / 2 + Offset(-up.dy, up.dx) * -p.curve;
    return Skeleton(
      joints,
      nSh + shift,
      fSh + shift,
      nHip + shift,
      fHip + shift,
      toe(nAnkle, p.nShin, true) + shift,
      toe(fAnkle, p.fShin, false) + shift,
      mid + shift,
    );
  }
}

class DummyColors {
  final Color body, bodyFar, joint, kit, kitDark, floor, prop;
  const DummyColors({
    required this.body,
    required this.bodyFar,
    required this.joint,
    required this.kit,
    required this.kitDark,
    required this.floor,
    required this.prop,
  });

  factory DummyColors.of(ThemeData t) {
    final dark = t.brightness == Brightness.dark;
    return DummyColors(
      body: dark ? const Color(0xFFD9DEEA) : const Color(0xFF8A93A8),
      bodyFar: dark ? const Color(0xFF7D869B) : const Color(0xFFC4CAD6),
      joint: dark ? const Color(0xFFB4BCCD) : const Color(0xFF6D768C),
      kit: t.colorScheme.primary,
      kitDark: dark ? const Color(0xFF4A5068) : const Color(0xFF5C6275),
      floor: t.colorScheme.outlineVariant,
      prop: dark ? const Color(0xFF2E3348) : const Color(0xFFD6D9E2),
    );
  }
}

class DummyPainter extends CustomPainter {
  DummyPainter(this.move, this.t, this.colors, this.bounds);

  final Move move;
  final double t;
  final DummyColors colors;
  final Rect bounds;

  /// World-space box that contains the whole clip, for a steady camera.
  static Rect boundsOf(Move m) {
    var r = Rect.fromLTRB(-0.3, 0, 0.3, 0.3);
    for (var i = 0; i <= 40; i++) {
      final s = Skeleton.solve(m.poseAt(i / 40), m.view, m.anchor, m.anchorAt);
      for (final p in [...s.j.values, s.nToe, s.fToe]) {
        r = r.expandToInclude(Rect.fromCircle(center: p, radius: 0.14));
      }
    }
    for (final p in m.props) {
      r = r.expandToInclude(Rect.fromLTRB(p.rect.left, p.rect.top, p.rect.right, p.rect.bottom));
    }
    if (m.pulley != null) r = r.expandToInclude(Rect.fromCircle(center: m.pulley!, radius: 0.08));
    return Rect.fromLTRB(r.left, math.min(r.top, 0), r.right, r.bottom).inflate(0.08);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / bounds.width, size.height / bounds.height);
    final dx = (size.width - bounds.width * scale) / 2, dy = (size.height - bounds.height * scale) / 2;
    Offset w(Offset p) => Offset(dx + (p.dx - bounds.left) * scale, size.height - dy - (p.dy - bounds.top) * scale);
    final unit = scale;

    // Floor
    canvas.drawLine(
      w(Offset(bounds.left, 0)),
      w(Offset(bounds.right, 0)),
      Paint()
        ..color = colors.floor
        ..strokeWidth = 2,
    );
    // Props
    for (final p in move.props) {
      final r = Rect.fromPoints(w(Offset(p.rect.left, p.rect.top)), w(Offset(p.rect.right, p.rect.bottom)));
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(0.03 * unit)),
        Paint()..color = p.dark ? colors.kitDark : colors.prop,
      );
    }

    final s = Skeleton.solve(move.poseAt(t), move.view, move.anchor, move.anchorAt);
    final limb = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void seg(Offset a, Offset b, double width, Color c) => canvas.drawLine(
      w(a),
      w(b),
      limb
        ..color = c
        ..strokeWidth = width * unit,
    );

    // Cable / band / rope behind the body.
    final kitLine = Paint()
      ..color = colors.kitDark
      ..strokeWidth = 0.012 * unit
      ..strokeCap = StrokeCap.round;
    if (move.pulley != null) {
      final to = move.kit == Kit.cableAnkle ? s[Joint.nearAnkle] : s[Joint.nearWrist];
      canvas.drawLine(w(move.pulley!), w(to), kitLine);
      canvas.drawCircle(w(move.pulley!), 0.035 * unit, Paint()..color = colors.kitDark);
    }
    if (move.kit == Kit.rope) {
      final rot = (t * move.reps * 2) % 1.0 * 2 * math.pi;
      final hands = s[Joint.nearWrist];
      final c = Offset(s[Joint.hip].dx, (hands.dy + 0) / 2);
      final ry = (hands.dy - s[Joint.nearAnkle].dy) / 2 + 0.12;
      final path = Path();
      for (var i = 0; i <= 24; i++) {
        final a = i / 24 * math.pi;
        final p = c + Offset(math.cos(rot) * 0.28 * math.sin(a), ry * math.cos(a));
        i == 0 ? path.moveTo(w(p).dx, w(p).dy) : path.lineTo(w(p).dx, w(p).dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = colors.kit
          ..strokeWidth = 0.01 * unit,
      );
    }

    final far = colors.bodyFar, near = colors.body;
    // Far side first.
    seg(s.fHip, s[Joint.farKnee], 0.085, far);
    seg(s[Joint.farKnee], s[Joint.farAnkle], 0.07, far);
    seg(s[Joint.farAnkle], s.fToe, 0.05, far);
    seg(s.fShoulder, s[Joint.farElbow], 0.065, far);
    seg(s[Joint.farElbow], s[Joint.farWrist], 0.055, far);
    _hand(canvas, w, s[Joint.farWrist], unit, far, s[Joint.farElbow]);

    // Torso as a soft capsule along the (possibly curved) spine.
    final spine = Path()
      ..moveTo(w(s[Joint.hip]).dx, w(s[Joint.hip]).dy)
      ..quadraticBezierTo(w(s.spineCtrl).dx, w(s.spineCtrl).dy, w(s[Joint.shoulder]).dx, w(s[Joint.shoulder]).dy);
    if (move.view == DummyView.front) {
      final torso = Path()
        ..moveTo(w(s.nShoulder).dx, w(s.nShoulder).dy)
        ..lineTo(w(s.fShoulder).dx, w(s.fShoulder).dy)
        ..lineTo(w(s.fHip).dx, w(s.fHip).dy)
        ..lineTo(w(s.nHip).dx, w(s.nHip).dy)
        ..close();
      canvas.drawPath(
        torso,
        Paint()
          ..color = near
          ..style = PaintingStyle.fill
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        torso,
        Paint()
          ..color = near
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.08 * unit
          ..strokeJoin = StrokeJoin.round,
      );
    } else {
      canvas.drawPath(
        spine,
        Paint()
          ..color = near
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.17 * unit,
      );
    }
    // Neck + head (no face).
    seg(s[Joint.shoulder], s[Joint.head], 0.06, near);
    canvas.drawOval(
      Rect.fromCenter(center: w(s[Joint.head]), width: Body.headR * 1.75 * unit, height: Body.headR * 2.15 * unit),
      Paint()..color = near,
    );

    // Barbell on the back / dumbbell at the chest sit between far and near arm.
    _kit(canvas, w, s, unit, behind: true);

    // Near side.
    seg(s.nHip, s[Joint.nearKnee], 0.095, near);
    seg(s[Joint.nearKnee], s[Joint.nearAnkle], 0.075, near);
    seg(s[Joint.nearAnkle], s.nToe, 0.055, near);
    seg(s.nShoulder, s[Joint.nearElbow], 0.07, near);
    seg(s[Joint.nearElbow], s[Joint.nearWrist], 0.06, near);
    _hand(canvas, w, s[Joint.nearWrist], unit, near, s[Joint.nearElbow]);
    for (final jt in [Joint.nearKnee, Joint.nearElbow]) {
      canvas.drawCircle(w(s[jt]), 0.028 * unit, Paint()..color = colors.joint);
    }
    _kit(canvas, w, s, unit, behind: false);
  }

  void _hand(Canvas canvas, Offset Function(Offset) w, Offset wrist, double unit, Color c, Offset elbow) {
    final d = wrist - elbow;
    final n = d / d.distance;
    canvas.drawCircle(w(wrist + n * 0.035), 0.04 * unit, Paint()..color = c);
  }

  void _plate(Canvas canvas, Offset center, double unit) {
    canvas.drawCircle(center, 0.17 * unit, Paint()..color = colors.kit);
    canvas.drawCircle(center, 0.05 * unit, Paint()..color = colors.kitDark);
  }

  void _dumbbell(Canvas canvas, Offset Function(Offset) w, Offset at, double unit, {bool vertical = false}) {
    final c = w(at);
    final rect = vertical
        ? Rect.fromCenter(center: c, width: 0.07 * unit, height: 0.2 * unit)
        : Rect.fromCenter(center: c, width: 0.2 * unit, height: 0.07 * unit);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(0.02 * unit)), Paint()..color = colors.kit);
    final bell = Paint()..color = colors.kitDark;
    if (vertical) {
      canvas.drawCircle(c + Offset(0, -0.09 * unit), 0.05 * unit, bell);
      canvas.drawCircle(c + Offset(0, 0.09 * unit), 0.05 * unit, bell);
    } else {
      canvas.drawCircle(c + Offset(-0.09 * unit, 0), 0.05 * unit, bell);
      canvas.drawCircle(c + Offset(0.09 * unit, 0), 0.05 * unit, bell);
    }
  }

  void _kit(Canvas canvas, Offset Function(Offset) w, Skeleton s, double unit, {required bool behind}) {
    final pose = move.poseAt(t);
    final up = _up(pose.torso);
    final back = Offset(-up.dy, up.dx); // towards the dummy's back
    switch (move.kit) {
      case Kit.barbellBack when behind:
        _plate(canvas, w(s[Joint.shoulder] + back * 0.07 + up * -0.02), unit);
      case Kit.barbellHands when !behind:
        _plate(canvas, w(s[Joint.nearWrist] + const Offset(0, -0.02)), unit);
      case Kit.barbellHip when !behind:
        _plate(canvas, w(s[Joint.hip] + up * 0.02 + Offset(up.dy, -up.dx) * -0.12), unit);
      case Kit.dumbbells when !behind:
        _dumbbell(canvas, w, s[Joint.nearWrist], unit, vertical: move.view == DummyView.front);
        if (move.view == DummyView.front) _dumbbell(canvas, w, s[Joint.farWrist], unit, vertical: true);
      case Kit.dumbbellNear when !behind:
        _dumbbell(canvas, w, s[Joint.nearWrist], unit);
      case Kit.dumbbellChest when !behind:
        _dumbbell(canvas, w, s[Joint.nearWrist] + const Offset(0.02, 0.04), unit, vertical: true);
      case Kit.kettlebell when !behind:
        canvas.drawCircle(w(s[Joint.nearWrist] + const Offset(0, -0.1)), 0.08 * unit, Paint()..color = colors.kit);
      case Kit.band when !behind:
        canvas.drawLine(
          w(s[Joint.nearWrist]),
          w(s[Joint.farWrist]),
          Paint()
            ..color = colors.kit
            ..strokeWidth = 0.025 * unit
            ..strokeCap = StrokeCap.round,
        );
      case Kit.latBar when !behind:
        final c = s[Joint.nearWrist];
        canvas.drawLine(
          w(c + const Offset(-0.12, 0.01)),
          w(c + const Offset(0.12, -0.01)),
          Paint()
            ..color = colors.kit
            ..strokeWidth = 0.03 * unit
            ..strokeCap = StrokeCap.round,
        );
      case Kit.cableHands when !behind:
        canvas.drawCircle(w(s[Joint.nearWrist]), 0.03 * unit, Paint()..color = colors.kit);
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(DummyPainter old) => old.t != t || old.move != move || old.colors != colors;
}

/// Loops a [Move] forever.
class DummyPlayer extends StatefulWidget {
  const DummyPlayer({super.key, required this.move, this.playing = true});

  final Move move;
  final bool playing;

  @override
  State<DummyPlayer> createState() => _DummyPlayerState();
}

class _DummyPlayerState extends State<DummyPlayer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.move.duration);
  late Rect _bounds = DummyPainter.boundsOf(widget.move);

  @override
  void initState() {
    super.initState();
    if (widget.playing) _c.repeat();
  }

  @override
  void didUpdateWidget(DummyPlayer old) {
    super.didUpdateWidget(old);
    if (old.move != widget.move) {
      _bounds = DummyPainter.boundsOf(widget.move);
      _c.duration = widget.move.duration;
    }
    widget.playing ? (_c.isAnimating ? null : _c.repeat()) : _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = DummyColors.of(Theme.of(context));
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) =>
          CustomPaint(painter: DummyPainter(widget.move, _c.value, colors, _bounds), size: Size.infinite),
    );
  }
}
