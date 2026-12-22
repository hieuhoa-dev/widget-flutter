// Pen-line drawings for Butter Hatch: round-capped ink lines, hatch shading on
// the shadow side, and a butter spot printed a few points off register.
//
// Each doodle is authored in a 100 × 100 unit box and scaled to fit.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/widget_store.dart';
import '../theme/hatch_tokens.dart';

enum DoodleKind { clock, weather, countdown, counter, note, habit, chick }

extension WidgetKindDoodle on WidgetKind {
  DoodleKind get doodle => switch (this) {
        WidgetKind.clock => DoodleKind.clock,
        WidgetKind.weather => DoodleKind.weather,
        WidgetKind.countdown => DoodleKind.countdown,
        WidgetKind.counter => DoodleKind.counter,
        WidgetKind.note => DoodleKind.note,
        WidgetKind.habit => DoodleKind.habit,
      };
}

/// One drawing pass: optional subject fill, hatch, solid ink, then the line.
class _Layer {
  const _Layer({this.fill, this.hatch, this.solid, this.line, this.hatchAngle = -57});
  final Path? fill;
  final Path? hatch;
  final Path? solid;
  final Path? line;
  final double hatchAngle;
}

class _Doodle {
  const _Doodle({required this.spot, required this.layers, this.spotLayer = 0, this.sparkles = const [], this.dots = const []});
  final Path spot;
  final int spotLayer;
  final List<_Layer> layers;
  final List<Offset> sparkles;
  final List<Offset> dots;
}

Path _circle(double x, double y, double r) => Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
Path _rrect(double l, double t, double r, double b, double rad) =>
    Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(rad)));
Path _lines(List<List<double>> segs) {
  final p = Path();
  for (final s in segs) {
    p
      ..moveTo(s[0], s[1])
      ..lineTo(s[2], s[3]);
  }
  return p;
}

_Doodle _build(DoodleKind kind) {
  switch (kind) {
    case DoodleKind.clock:
      final body = _circle(50, 56, 29);
      final bells = Path()
        ..addArc(Rect.fromCircle(center: const Offset(27, 28), radius: 11), math.pi * 0.75, math.pi * 1.1)
        ..close()
        ..addArc(Rect.fromCircle(center: const Offset(73, 28), radius: 11), -math.pi * 0.85, math.pi * 1.1)
        ..close();
      final line = Path()
        ..addPath(body, Offset.zero)
        ..addPath(_lines([
          [50, 56, 50, 39],
          [50, 56, 62, 62],
          [50, 31, 50, 35],
          [75, 56, 71, 56],
          [50, 81, 50, 77],
          [25, 56, 29, 56],
          [31, 80, 25, 91],
          [69, 80, 75, 91],
          [44, 22, 56, 22],
          [50, 22, 50, 27],
        ]), Offset.zero)
        ..addPath(bells, Offset.zero);
      return _Doodle(
        spot: body,
        spotLayer: 1,
        layers: [
          _Layer(solid: bells),
          _Layer(
            fill: body,
            hatch: Path.combine(PathOperation.difference, body, _circle(41, 51, 29)),
            line: line,
            solid: _circle(50, 56, 2.6),
          ),
        ],
        sparkles: const [Offset(90, 14)],
        dots: const [Offset(8, 60), Offset(5, 67), Offset(11, 69)],
      );

    case DoodleKind.weather:
      final sun = _circle(38, 40, 16);
      final rays = Path();
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        rays
          ..moveTo(38 + math.cos(a) * 22, 40 + math.sin(a) * 22)
          ..lineTo(38 + math.cos(a) * 29, 40 + math.sin(a) * 29);
      }
      var cloud = _circle(52, 68, 13);
      for (final c in [_circle(67, 60, 16), _circle(82, 70, 10), _rrect(40, 66, 92, 82, 8)]) {
        cloud = Path.combine(PathOperation.union, cloud, c);
      }
      return _Doodle(
        spot: sun,
        layers: [
          _Layer(line: Path()..addPath(sun, Offset.zero)..addPath(rays, Offset.zero)),
          _Layer(
            fill: cloud,
            hatch: Path.combine(PathOperation.intersect, cloud, Path()..addRect(const Rect.fromLTRB(0, 74, 100, 100))),
            line: cloud,
            hatchAngle: 90,
          ),
        ],
        sparkles: const [Offset(86, 26)],
        dots: const [Offset(14, 84), Offset(20, 88), Offset(10, 90)],
      );

    case DoodleKind.countdown:
      final glass = Path()
        ..moveTo(34, 20)
        ..cubicTo(34, 36, 47, 44, 47, 52)
        ..cubicTo(47, 60, 34, 68, 34, 84)
        ..lineTo(66, 84)
        ..cubicTo(66, 68, 53, 60, 53, 52)
        ..cubicTo(53, 44, 66, 36, 66, 20)
        ..close();
      final sandLow = Path()
        ..moveTo(37, 84)
        ..cubicTo(39, 74, 45, 69, 50, 67)
        ..cubicTo(55, 69, 61, 74, 63, 84)
        ..close();
      final sandTop = Path()
        ..moveTo(40, 32)
        ..lineTo(60, 32)
        ..cubicTo(58, 38, 53, 43, 50, 47)
        ..cubicTo(47, 43, 42, 38, 40, 32)
        ..close();
      final frame = Path()
        ..addPath(_rrect(26, 13, 74, 20, 2), Offset.zero)
        ..addPath(_rrect(26, 84, 74, 91, 2), Offset.zero);
      return _Doodle(
        spot: Path()..addPath(sandLow, Offset.zero)..addPath(glass, Offset.zero),
        layers: [
          _Layer(fill: glass, line: glass, solid: sandTop),
          _Layer(hatch: sandLow, line: Path()..addPath(sandLow, Offset.zero)..addPath(_lines([[50, 50, 50, 67]]), Offset.zero)),
          _Layer(fill: frame, line: Path()..addPath(frame, Offset.zero)..addPath(_lines([[29, 20, 29, 84], [71, 20, 71, 84]]), Offset.zero)),
        ],
        sparkles: const [Offset(88, 30)],
        dots: const [Offset(12, 40), Offset(8, 46), Offset(14, 49)],
      );

    case DoodleKind.counter:
      final back = _rrect(28, 30, 86, 86, 6);
      final front = _rrect(16, 20, 74, 76, 6);
      final tally = _lines([
        [30, 36, 29, 62],
        [38, 35, 38, 62],
        [46, 36, 47, 62],
        [54, 35, 55, 62],
        [24, 58, 62, 40],
      ]);
      return _Doodle(
        spot: front,
        spotLayer: 1,
        layers: [
          _Layer(fill: back, hatch: back, line: back),
          _Layer(fill: front, line: Path()..addPath(front, Offset.zero)..addPath(tally, Offset.zero)),
        ],
        sparkles: const [Offset(90, 16)],
        dots: const [Offset(8, 86), Offset(14, 90), Offset(6, 93)],
      );

    case DoodleKind.note:
      final paper = Path()
        ..moveTo(18, 16)
        ..lineTo(56, 16)
        ..lineTo(68, 28)
        ..lineTo(68, 86)
        ..lineTo(18, 86)
        ..close();
      final fold = _lines([[56, 16, 56, 28], [56, 28, 68, 28]]);
      final rules = _lines([[26, 40, 60, 40], [26, 50, 58, 50], [26, 60, 52, 60], [26, 70, 46, 70]]);
      final m = Matrix4.identity()
        ..translateByDouble(88, 18, 0, 1)
        ..rotateZ(math.pi * 0.66);
      Path pencilPart(Path p) => p.transform(m.storage);
      final pencilBody = pencilPart(Path()..addRect(const Rect.fromLTRB(0, -5, 46, 5)));
      final pencilTip = pencilPart(Path()
        ..moveTo(46, -5)
        ..lineTo(58, 0)
        ..lineTo(46, 5)
        ..close());
      final lead = pencilPart(Path()
        ..moveTo(54, -1.7)
        ..lineTo(58, 0)
        ..lineTo(54, 1.7)
        ..close());
      final eraser = pencilPart(_rrect(-8, -5, 0, 5, 2));
      final pencilHalf = pencilPart(Path()..addRect(const Rect.fromLTRB(0, 0, 46, 5)));
      return _Doodle(
        spot: paper,
        layers: [
          _Layer(fill: paper, line: Path()..addPath(paper, Offset.zero)..addPath(fold, Offset.zero)..addPath(rules, Offset.zero)),
          _Layer(
            fill: Path()..addPath(pencilBody, Offset.zero)..addPath(pencilTip, Offset.zero),
            hatch: pencilHalf,
            solid: Path()..addPath(lead, Offset.zero)..addPath(eraser, Offset.zero),
            line: Path()..addPath(pencilBody, Offset.zero)..addPath(pencilTip, Offset.zero)..addPath(eraser, Offset.zero),
          ),
        ],
        sparkles: const [Offset(88, 84)],
        dots: const [Offset(8, 94), Offset(14, 96), Offset(4, 99)],
      );

    case DoodleKind.habit:
      final pot = Path()
        ..moveTo(33, 62)
        ..lineTo(67, 62)
        ..lineTo(62, 90)
        ..lineTo(38, 90)
        ..close();
      final rim = _rrect(28, 54, 72, 63, 2.5);
      final leafL = Path()
        ..moveTo(50, 42)
        ..cubicTo(40, 42, 29, 36, 26, 24)
        ..cubicTo(38, 21, 48, 29, 50, 42)
        ..close();
      final leafR = Path()
        ..moveTo(50, 32)
        ..cubicTo(58, 30, 69, 22, 73, 10)
        ..cubicTo(61, 9, 51, 18, 50, 32)
        ..close();
      return _Doodle(
        spot: Path()..addPath(pot, Offset.zero)..addPath(rim, Offset.zero),
        spotLayer: 2,
        layers: [
          _Layer(line: _lines([[50, 54, 50, 22]])),
          _Layer(solid: leafR, line: leafL, fill: leafL),
          _Layer(
            fill: Path()..addPath(pot, Offset.zero)..addPath(rim, Offset.zero),
            hatch: Path.combine(PathOperation.intersect, pot, Path()..addRect(const Rect.fromLTRB(54, 0, 100, 100))),
            line: Path()..addPath(pot, Offset.zero)..addPath(rim, Offset.zero),
            hatchAngle: 90,
          ),
        ],
        sparkles: const [Offset(16, 12)],
        dots: const [Offset(84, 40), Offset(90, 44), Offset(86, 48)],
      );

    case DoodleKind.chick:
      final head = _circle(50, 44, 22);
      final shell = Path()
        ..moveTo(20, 56)
        ..lineTo(29, 48)
        ..lineTo(37, 57)
        ..lineTo(45, 49)
        ..lineTo(53, 58)
        ..lineTo(61, 49)
        ..lineTo(70, 57)
        ..lineTo(80, 48)
        ..lineTo(80, 70)
        ..cubicTo(80, 92, 20, 92, 20, 70)
        ..close();
      final beak = Path()
        ..moveTo(57, 42)
        ..lineTo(68, 45)
        ..lineTo(57, 49)
        ..close();
      final tuft = Path()
        ..moveTo(46, 23)
        ..quadraticBezierTo(44, 14, 50, 12)
        ..moveTo(50, 22)
        ..quadraticBezierTo(54, 15, 58, 16);
      return _Doodle(
        spot: Path()..addPath(head, Offset.zero),
        layers: [
          _Layer(fill: head, line: Path()..addPath(head, Offset.zero)..addPath(tuft, Offset.zero), solid: _circle(49, 39, 2.6)),
          _Layer(fill: beak, line: beak),
          _Layer(fill: shell, hatch: shell, line: shell),
        ],
        sparkles: const [Offset(86, 18)],
        dots: const [Offset(12, 22), Offset(8, 28), Offset(15, 30)],
      );
  }
}

final _cache = <DoodleKind, _Doodle>{};
_Doodle _doodle(DoodleKind k) => _cache.putIfAbsent(k, () => _build(k));

/// Draws a pen-line doodle.
///
/// Free mode (default): butter spot off register, paper subject, garnish.
/// Plate mode ([plate] given): no butter, subject filled with the plate's
/// subject tone, ink line (butter line on the dark plate).
class DoodlePainter extends CustomPainter {
  DoodlePainter(this.kind, {this.plate, this.garnish = true, this.spot = true, this.ground = HatchColors.paper});

  final DoodleKind kind;
  /// What the drawing sits on in free mode; fills occlude with it.
  final Color ground;
  final Color? plate;
  final bool garnish;
  final bool spot;

  @override
  void paint(Canvas canvas, Size size) {
    final d = _doodle(kind);
    final side = math.min(size.width, size.height);
    final s = side / 100;
    final onPlate = plate != null;
    final lineColor = onPlate ? HatchColors.lineOn(plate!) : HatchColors.ink;
    final subject = onPlate ? HatchColors.subjectOn(plate!) : ground;
    final strokePt = (side * 0.024).clamp(1.1, 2.0);

    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(s);

    final stroke = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokePt / s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final ink = Paint()..color = lineColor;

    for (var i = 0; i < d.layers.length; i++) {
      final l = d.layers[i];
      if (l.fill != null) {
        canvas.drawPath(l.fill!, Paint()..color = subject);
      }
      if (!onPlate && spot && i == d.spotLayer) {
        canvas.save();
        canvas.translate(100 * HatchRegister.fraction, 100 * HatchRegister.fraction * 0.75);
        canvas.drawPath(d.spot, Paint()..color = HatchColors.butter);
        canvas.restore();
      }
      if (l.hatch != null) {
        _hatch(canvas, l.hatch!, lineColor, s, l.hatchAngle);
      }
      if (l.solid != null) canvas.drawPath(l.solid!, ink);
      if (l.line != null) {
        canvas.drawPath(l.line!, stroke);
        if (side >= 64) {
          // Hand wobble: a second, lighter pass a point off.
          canvas.save();
          canvas.translate(1 / s, 0.6 / s);
          canvas.drawPath(
            l.line!,
            Paint()
              ..color = lineColor.withValues(alpha: 0.45)
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokePt / s / 2
              ..strokeCap = StrokeCap.round,
          );
          canvas.restore();
        }
      }
    }

    if (garnish && side >= 40) {
      for (final p in d.sparkles) {
        paintSparkle(canvas, p, 5.5, stroke);
      }
      for (final p in d.dots) {
        canvas.drawCircle(p, 1.3 / s * (side / 60).clamp(0.8, 1.4), ink);
      }
    }
    canvas.restore();
  }

  static void _hatch(Canvas canvas, Path region, Color color, double s, double angleDeg) {
    final b = region.getBounds();
    final a = angleDeg * math.pi / 180;
    final dir = Offset(math.cos(a), math.sin(a));
    final normal = Offset(-dir.dy, dir.dx);
    final spacing = 3.8 / s;
    final reach = b.longestSide + 20;
    final p = Paint()
      ..color = color
      ..strokeWidth = HatchStroke.hatch / s
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.clipPath(region);
    for (var t = -reach; t <= reach; t += spacing) {
      final c = b.center + normal * t;
      canvas.drawLine(c - dir * reach, c + dir * reach, p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(DoodlePainter old) =>
      old.kind != kind || old.plate != plate || old.garnish != garnish || old.spot != spot || old.ground != ground;
}

/// Eight-point pen asterisk.
void paintSparkle(Canvas canvas, Offset c, double r, Paint stroke) {
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 4;
    final len = i.isEven ? r : r * 0.62;
    final d = Offset(math.cos(a), math.sin(a)) * len;
    canvas.drawLine(c - d, c + d, stroke);
  }
}

class Doodle extends StatelessWidget {
  const Doodle(this.kind, {super.key, required this.size, this.plate, this.garnish = true, this.spot = true, this.ground = HatchColors.paper});

  final DoodleKind kind;
  final Color ground;
  final double size;
  final Color? plate;
  final bool garnish;
  final bool spot;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: DoodlePainter(kind, plate: plate, garnish: garnish, spot: spot, ground: ground)),
      );
}

/// The cover drawing: a phone of widgets on a striped table, a hatchling in
/// its shell and a solid-black cat who wants to help. Runs off both edges.
class CoverScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = HatchColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final thin = Paint()
      ..color = HatchColors.ink
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final ink = Paint()..color = HatchColors.ink;
    final butter = Paint()..color = HatchColors.butter;
    final paper = Paint()..color = HatchColors.paper;

    final tableY = h * 0.74;

    // Tablecloth: a top edge and vertical stripes, running off both sides.
    canvas.drawLine(Offset(-4, tableY), Offset(w + 4, tableY), stroke);
    final hem = Path()..moveTo(-4, tableY + 16);
    for (var x = -4.0; x < w + 8; x += 14) {
      hem.quadraticBezierTo(x + 3.5, tableY + 22, x + 7, tableY + 16);
      hem.quadraticBezierTo(x + 10.5, tableY + 10, x + 14, tableY + 16);
    }
    canvas.drawPath(hem, stroke);
    for (var x = 4.0; x < w; x += 9) {
      canvas.drawLine(Offset(x, tableY + 22), Offset(x - 2, h + 4), thin);
    }

    // Phone, tilted, standing on the table.
    canvas.save();
    canvas.translate(w * 0.42, tableY - 6);
    canvas.rotate(HatchTilt.deg(-9));
    const pw = 104.0, ph = 176.0;
    final body = RRect.fromLTRBR(-pw / 2, -ph, pw / 2, 0, const Radius.circular(18));
    canvas.save();
    canvas.translate(4, 3);
    canvas.drawRRect(body, butter);
    canvas.restore();
    canvas.drawRRect(body, Paint()..color = HatchColors.sticker);
    // hatch on the right edge (shadow side)
    canvas.save();
    canvas.clipRRect(body);
    for (var t = -40.0; t < 220; t += 4) {
      canvas.drawLine(Offset(pw / 2 - 10 + t * 0.0, -ph + t), Offset(pw / 2 + 10, -ph + t - 14), thin);
    }
    canvas.restore();
    canvas.drawRRect(body, stroke);
    canvas.drawRRect(RRect.fromLTRBR(-12, -ph + 9, 12, -ph + 15, const Radius.circular(3)), ink);
    // widgets on the phone
    final wA = RRect.fromLTRBR(-pw / 2 + 10, -ph + 26, -3, -ph + 70, const Radius.circular(8));
    final wB = RRect.fromLTRBR(3, -ph + 26, pw / 2 - 10, -ph + 70, const Radius.circular(8));
    final wC = RRect.fromLTRBR(-pw / 2 + 10, -ph + 78, pw / 2 - 10, -ph + 118, const Radius.circular(8));
    canvas.drawRRect(wA.shift(const Offset(2.5, 2)), butter);
    canvas.drawRRect(wA, stroke);
    canvas.drawRRect(wB, Paint()..color = HatchColors.ink);
    canvas.drawRRect(wC, stroke);
    canvas.drawCircle(Offset(wA.center.dx, wA.center.dy), 11, stroke);
    canvas.drawLine(wA.center, wA.center + const Offset(0, -7), stroke);
    canvas.drawLine(wA.center, wA.center + const Offset(5, 3), stroke);
    canvas.drawCircle(wB.center + const Offset(-4, -4), 8, Paint()..color = HatchColors.butter);
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(Offset(wC.left + 10 + i * 15.0, wC.bottom - 10), Offset(wC.left + 10 + i * 15.0, wC.bottom - 14 - (i * 7 % 18)), stroke);
    }
    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 4; c++) {
        canvas.drawRRect(
          RRect.fromLTRBR(-pw / 2 + 12 + c * 21.0, -ph + 128 + r * 20.0, -pw / 2 + 26 + c * 21.0, -ph + 142 + r * 20.0, const Radius.circular(4)),
          stroke,
        );
      }
    }
    canvas.restore();

    // Hatchling on the left, sitting on the table.
    canvas.save();
    canvas.translate(w * 0.02, tableY - 92);
    DoodlePainter(DoodleKind.chick, ground: HatchColors.paper).paint(canvas, const Size(96, 96));
    canvas.restore();

    // Steam-like wiggles over the chick: it is very new.
    for (var i = 0; i < 3; i++) {
      final x = w * 0.02 + 36 + i * 12.0;
      final p = Path()..moveTo(x, tableY - 96);
      for (var k = 0; k < 3; k++) {
        p.relativeQuadraticBezierTo(5, -5, 0, -10);
        p.relativeQuadraticBezierTo(-5, -5, 0, -10);
      }
      canvas.drawPath(p, thin..strokeWidth = 1.4);
    }

    // The cat — solid ink, runs off the right edge.
    final cx = w * 0.86;
    final cat = Path()
      ..addOval(Rect.fromCenter(center: Offset(cx + 16, tableY - 34), width: 98, height: 84))
      ..addOval(Rect.fromCircle(center: Offset(cx - 18, tableY - 92), radius: 30));
    final ears = Path()
      ..moveTo(cx - 44, tableY - 104)
      ..lineTo(cx - 42, tableY - 138)
      ..lineTo(cx - 22, tableY - 118)
      ..close()
      ..moveTo(cx - 10, tableY - 120)
      ..lineTo(cx + 6, tableY - 140)
      ..lineTo(cx + 10, tableY - 106)
      ..close();
    canvas.drawPath(cat, ink);
    canvas.drawPath(ears, ink);
    // paw reaching toward the phone
    canvas.drawRRect(RRect.fromLTRBR(cx - 74, tableY - 22, cx - 20, tableY - 6, const Radius.circular(8)), ink);
    // tail curling off the edge
    final tail = Path()
      ..moveTo(cx + 56, tableY - 20)
      ..cubicTo(cx + 92, tableY - 26, cx + 96, tableY - 70, cx + 74, tableY - 86);
    canvas.drawPath(
      tail,
      Paint()
        ..color = HatchColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round,
    );
    // butter eyes with ink slits
    for (final ex in [cx - 32.0, cx - 8.0]) {
      final eye = Rect.fromCenter(center: Offset(ex, tableY - 94), width: 12, height: 8);
      canvas.drawOval(eye, butter);
      canvas.drawLine(eye.center + const Offset(0, -3), eye.center + const Offset(0, 3), Paint()..color = HatchColors.ink..strokeWidth = 2);
    }
    // whiskers in paper colour
    final wh = Paint()
      ..color = paper.color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 34, tableY - 82), Offset(cx - 52, tableY - 78), wh);
    canvas.drawLine(Offset(cx - 34, tableY - 79), Offset(cx - 50, tableY - 72), wh);

    // garnish
    paintSparkle(canvas, Offset(w * 0.25, tableY - 150), 6, stroke);
    paintSparkle(canvas, Offset(w * 0.64, tableY - 176), 5, stroke);
    for (final o in [const Offset(0, 0), const Offset(6, 4), const Offset(-3, 7)]) {
      canvas.drawCircle(Offset(w * 0.62, tableY - 40) + o, 1.5, ink);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
