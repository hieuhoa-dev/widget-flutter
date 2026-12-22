// Butter Hatch component kit. Everything reads from hatch_tokens.dart.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/hatch_tokens.dart';
import 'doodles.dart';

// ───────────────────────────── Lines ─────────────────────────────

/// The style's only "selected" indicator: a small sine line.
class Squiggle extends StatelessWidget {
  const Squiggle({super.key, required this.width, this.color = HatchColors.ink, this.strokeWidth = HatchStroke.squiggle});
  final double width;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: HatchSquiggle.amplitude * 2 + strokeWidth + 1,
        child: CustomPaint(painter: _WavePainter(color, strokeWidth, HatchSquiggle.amplitude, HatchSquiggle.wavelength)),
      );
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.color, this.width, this.amp, this.wavelength);
  final Color color;
  final double width;
  final double amp;
  final double wavelength;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final p = Path()..moveTo(width / 2, mid);
    for (double x = width / 2; x <= size.width - width / 2; x += 0.5) {
      p.lineTo(x, mid + math.sin((x / wavelength) * 2 * math.pi) * amp);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_WavePainter o) => o.color != color || o.amp != amp;
}

/// 1pt hairline, margin to margin.
class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0});
  final double indent;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(left: indent),
        child: const SizedBox(height: HatchStroke.hairline, width: double.infinity, child: ColoredBox(color: HatchColors.hairline)),
      );
}

// ───────────────────────────── Buttons ─────────────────────────────

/// The one committing action of a screen.
class PrimaryCapsule extends StatelessWidget {
  const PrimaryCapsule({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: _Pressable(
          onTap: onPressed,
          child: Container(
            height: HatchSize.capsuleHeight,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: onPressed == null ? HatchColors.faint : HatchColors.ink,
              borderRadius: BorderRadius.circular(HatchRadius.full),
            ),
            child: Text(label, style: HatchType.button),
          ),
        ),
      );
}

/// Italic link with a squiggle underline — the alternative action.
class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, required this.onPressed, this.color = HatchColors.warmInk});
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = HatchType.link.copyWith(color: color);
    final tp = TextPainter(text: TextSpan(text: label, style: style), textDirection: TextDirection.ltr)..layout();
    return Semantics(
      button: true,
      child: _Pressable(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: style),
            const SizedBox(height: 2),
            Squiggle(width: tp.width, color: color, strokeWidth: 1.1),
          ]),
        ),
      ),
    );
  }
}

/// 38pt circle, sticker fill, ink outline, line glyph.
class RoundKey extends StatelessWidget {
  const RoundKey({super.key, required this.icon, required this.onTap, this.semantic, this.size = HatchSize.roundKey});
  final IconData icon;
  final VoidCallback? onTap;
  final String? semantic;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: semantic,
        child: _Pressable(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: HatchColors.sticker,
              shape: BoxShape.circle,
              border: Border.all(color: onTap == null ? HatchColors.faint : HatchColors.ink, width: HatchStroke.outline),
            ),
            child: Icon(icon, size: size * 0.42, color: onTap == null ? HatchColors.faint : HatchColors.ink),
          ),
        ),
      );
}

/// Round key with a caps label beneath — for a row of quick actions.
class LabeledKey extends StatelessWidget {
  const LabeledKey({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        RoundKey(icon: icon, onTap: onTap, semantic: label),
        const SizedBox(height: HatchSpace.s7),
        Text(label.toUpperCase(), style: HatchType.labelSmall),
      ]);
}

/// The one live fact of a screen.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        height: HatchSize.pill,
        padding: const EdgeInsets.symmetric(horizontal: HatchSpace.s12),
        decoration: BoxDecoration(color: HatchColors.green, borderRadius: BorderRadius.circular(HatchRadius.full)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: HatchColors.sticker),
          const SizedBox(width: 6),
          Text(label, style: HatchType.pill),
        ]),
      );
}

/// 7pt green dot + green caps label.
class LiveLabel extends StatelessWidget {
  const LiveLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: HatchSize.statusDot,
          height: HatchSize.statusDot,
          decoration: const BoxDecoration(color: HatchColors.green, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text.toUpperCase(), style: HatchType.caps(9.5, color: HatchColors.green)),
      ]);
}

/// Caps label helper.
class Caps extends StatelessWidget {
  const Caps(this.text, {super.key, this.style, this.align});
  final String text;
  final TextStyle? style;
  final TextAlign? align;
  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: style ?? HatchType.label, textAlign: align, maxLines: 1, overflow: TextOverflow.ellipsis);
}

// ───────────────────────────── Atoms ─────────────────────────────

/// 4pt thin bar with caps label left and bold percentage right.
class ThinBar extends StatelessWidget {
  const ThinBar({super.key, required this.value, this.label, this.showPercent = true});
  final double value;
  final String? label;
  final bool showPercent;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        if (label != null || showPercent)
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (label != null) Expanded(child: Caps(label!, style: HatchType.labelSmall)) else const Spacer(),
            if (showPercent) Text('${(value * 100).round()}%', style: HatchType.smallFigure),
          ]),
        const SizedBox(height: 6),
        Stack(children: [
          Container(
            height: HatchSize.thinBar,
            decoration: BoxDecoration(color: HatchColors.hairline, borderRadius: BorderRadius.circular(HatchRadius.full)),
          ),
          AnimatedFractionallySizedBox(
            duration: HatchMotion.settle,
            curve: HatchMotion.curve,
            alignment: Alignment.centerLeft,
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(
              height: HatchSize.thinBar,
              decoration: BoxDecoration(color: HatchColors.ink, borderRadius: BorderRadius.circular(HatchRadius.full)),
            ),
          ),
        ]),
      ]);
}

enum MarkerState { done, current, todo, locked }

/// Circle marker: done = ink + paper check; current = butter; todo = paper.
class StepMarker extends StatelessWidget {
  const StepMarker(this.state, {super.key, this.size = HatchSize.stepMarker});
  final MarkerState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = switch (state) {
      MarkerState.done => HatchColors.ink,
      MarkerState.current => HatchColors.butter,
      _ => HatchColors.paper,
    };
    final edge = state == MarkerState.locked ? HatchColors.faint : HatchColors.ink;
    return AnimatedContainer(
      duration: HatchMotion.quick,
      width: size,
      height: size,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle, border: Border.all(color: edge, width: HatchStroke.outline)),
      child: state == MarkerState.done ? Icon(Icons.check_rounded, size: size * 0.7, color: HatchColors.paper, weight: 800) : null,
    );
  }
}

/// A tappable check marker for checkbox use.
class CheckMarker extends StatelessWidget {
  const CheckMarker({super.key, required this.value, required this.onChanged, this.semantic});
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semantic;

  @override
  Widget build(BuildContext context) => Semantics(
        checked: value,
        label: semantic,
        child: _Pressable(
          onTap: () => onChanged(!value),
          child: StepMarker(value ? MarkerState.done : MarkerState.todo, size: HatchSize.checkMarker),
        ),
      );
}

/// Bookmark ribbon with a V notch, butter fill off register.
class BookmarkRibbon extends StatelessWidget {
  const BookmarkRibbon({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: HatchSize.ribbon.width + HatchRegister.ribbon.dx + 2,
        height: HatchSize.ribbon.height + HatchRegister.ribbon.dy + 2,
        child: CustomPaint(painter: _RibbonPainter()),
      );
}

class _RibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const w = 20.0, h = 38.0;
    Path shape() => Path()
      ..moveTo(1, 1)
      ..lineTo(w - 1, 1)
      ..lineTo(w - 1, h - 1)
      ..lineTo(w / 2, h - 9)
      ..lineTo(1, h - 1)
      ..close();
    canvas.save();
    canvas.translate(HatchRegister.ribbon.dx, HatchRegister.ribbon.dy);
    canvas.drawPath(shape(), Paint()..color = HatchColors.butter);
    canvas.restore();
    canvas.drawPath(
      shape(),
      Paint()
        ..color = HatchColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Picture plate: 3:4 flat muted ground with a pen drawing.
class Plate extends StatelessWidget {
  const Plate({
    super.key,
    required this.width,
    required this.ground,
    required this.doodle,
    this.serial,
    this.tilt = 0,
    this.selected = false,
  });

  final double width;
  final Color ground;
  final DoodleKind doodle;
  final int? serial;
  final double tilt;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final height = width / HatchSize.plateAspect;
    final radius = width < 45
        ? HatchRadius.rowPlate
        : width >= 130
            ? HatchRadius.heroPlate
            : HatchRadius.plate;
    final shadow = width < 45
        ? HatchShadow.plateSmall
        : width >= 130
            ? HatchShadow.plateHero
            : HatchShadow.plate;
    final framed = width >= 80;
    final lineColor = HatchColors.lineOn(ground);

    Widget plate = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(radius),
        border: HatchShadow.plateEdge,
        boxShadow: shadow,
      ),
      child: Stack(children: [
        if (framed)
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius - 3),
                  border: Border.all(color: lineColor.withValues(alpha: 0.55), width: HatchStroke.keyline),
                ),
              ),
            ),
          ),
        if (framed && serial != null)
          Positioned(
            top: 13,
            left: 0,
            right: 0,
            child: Text('No. ${serial!.toString().padLeft(2, '0')}',
                textAlign: TextAlign.center, style: HatchType.serial.copyWith(color: lineColor)),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: framed ? height * 0.08 : (height - width * 0.82) / 2,
          child: Center(
            child: Doodle(doodle, size: framed ? width * 0.78 : width * 0.82, plate: ground, garnish: framed),
          ),
        ),
      ]),
    );

    if (selected) {
      plate = Column(mainAxisSize: MainAxisSize.min, children: [
        plate,
        const SizedBox(height: 6),
        Squiggle(width: math.min(22, width)),
      ]);
    }
    return tilt == 0 ? plate : Transform.rotate(angle: tilt, child: plate);
  }
}

/// Round line-drawn avatar: the hatchling over a butter disc off register.
class HatchAvatar extends StatelessWidget {
  const HatchAvatar({super.key});
  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: HatchSize.avatar + 3,
        child: Stack(children: [
          Positioned(
            left: 3,
            top: 2.5,
            child: Container(
              width: HatchSize.avatar,
              height: HatchSize.avatar,
              decoration: const BoxDecoration(color: HatchColors.butter, shape: BoxShape.circle),
            ),
          ),
          Container(
            width: HatchSize.avatar,
            height: HatchSize.avatar,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: HatchColors.ink, width: 1.4),
            ),
            padding: const EdgeInsets.all(5),
            child: const Doodle(DoodleKind.chick, size: 28, spot: false, garnish: false, ground: Colors.transparent),
          ),
        ]),
      );
}

// ───────────────────────────── Surfaces ─────────────────────────────

/// Near-white sticker card with one soft warm shadow. May tilt.
class Sticker extends StatelessWidget {
  const Sticker({
    super.key,
    required this.child,
    this.radius = HatchRadius.hero,
    this.padding = const EdgeInsets.all(HatchSpace.s16),
    this.tilt = 0,
    this.width,
    this.height,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double tilt;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: HatchColors.sticker,
        borderRadius: BorderRadius.circular(radius),
        border: HatchShadow.stickerEdge,
        boxShadow: HatchShadow.sticker,
      ),
      child: child,
    );
    return tilt == 0 ? card : Transform.rotate(angle: tilt, child: card);
  }
}

/// The large flat panel: one step lighter than paper, hairline edge, no shadow.
class HatchSheet extends StatelessWidget {
  const HatchSheet({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 10)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: HatchColors.sheet,
          borderRadius: BorderRadius.circular(HatchRadius.sheet),
          border: Border.all(color: HatchColors.hairline, width: HatchStroke.hairline),
        ),
        child: child,
      );
}

/// Sticker note with handwriting, a squiggle and a pencil hanging off it.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.label, required this.text, this.pencil = true});
  final String label;
  final String text;
  final bool pencil;

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        Sticker(
          radius: HatchRadius.note,
          tilt: HatchTilt.note,
          padding: const EdgeInsets.fromLTRB(18, 16, 40, 16),
          child: SizedBox(
            width: double.infinity,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Caps(label),
              const SizedBox(height: 8),
              Text(text, style: HatchType.hand(20)),
              const SizedBox(height: 8),
              const Squiggle(width: HatchSquiggle.flourishWidth),
            ]),
          ),
        ),
        if (pencil)
          Positioned(
            right: -6,
            top: -34,
            child: Transform.rotate(angle: HatchTilt.deg(38), child: const _PencilDoodle()),
          ),
      ]);
}

class _PencilDoodle extends StatelessWidget {
  const _PencilDoodle();
  @override
  Widget build(BuildContext context) => SizedBox(width: 22, height: 84, child: CustomPaint(painter: _PencilPainter()));
}

class _PencilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final body = Path()
      ..moveTo(3, 10)
      ..lineTo(w - 3, 10)
      ..lineTo(w - 3, h - 18)
      ..lineTo(w / 2, h - 2)
      ..lineTo(3, h - 18)
      ..close();
    canvas.save();
    canvas.translate(3, 2.5);
    canvas.drawPath(body, Paint()..color = HatchColors.butter);
    canvas.restore();
    final stroke = Paint()
      ..color = HatchColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    // hatch the shadow side
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(w / 2 + 2, 10, w - 3, h - 18));
    for (var y = 6.0; y < h; y += 4) {
      canvas.drawLine(Offset(w / 2, y + 6), Offset(w, y), Paint()..color = HatchColors.ink..strokeWidth = 0.95);
    }
    canvas.restore();
    canvas.drawPath(body, stroke);
    canvas.drawLine(Offset(3, h - 18), Offset(w - 3, h - 18), stroke);
    canvas.drawPath(
      Path()
        ..moveTo(w / 2 - 3, h - 7)
        ..lineTo(w / 2, h - 2)
        ..lineTo(w / 2 + 3, h - 7)
        ..close(),
      Paint()..color = HatchColors.ink,
    );
    canvas.drawRRect(RRect.fromLTRBR(3, 1, w - 3, 10, const Radius.circular(3)), Paint()..color = HatchColors.ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Badge pill sticker: green circle glyph, bold serif over italic.
class BadgePill extends StatelessWidget {
  const BadgePill({super.key, required this.icon, required this.title, required this.aside, this.tilt = 0});
  final IconData icon;
  final String title;
  final String aside;
  final double tilt;

  @override
  Widget build(BuildContext context) => Sticker(
        tilt: tilt,
        radius: HatchRadius.full,
        padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(color: HatchColors.green, shape: BoxShape.circle),
            child: Icon(icon, size: 17, color: HatchColors.sticker),
          ),
          const SizedBox(width: 10),
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: HatchType.rowTitle),
            Text(aside, style: HatchType.asideSmall),
          ]),
        ]),
      );
}

/// Gauge sticker: green half-gauge with a bold serif number in its mouth.
class GaugeSticker extends StatelessWidget {
  const GaugeSticker({super.key, required this.value, required this.figure, required this.title, required this.caption, this.tilt = 0});
  final double value;
  final String figure;
  final String title;
  final String caption;
  final double tilt;

  @override
  Widget build(BuildContext context) => Sticker(
        tilt: tilt,
        radius: HatchRadius.sheet,
        width: 160,
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 124,
            height: 66,
            child: CustomPaint(
              painter: _GaugePainter(value),
              child: Align(alignment: Alignment.bottomCenter, child: Text(figure, style: HatchType.gaugeFigure)),
            ),
          ),
          const SizedBox(height: 10),
          Text(title, style: HatchType.smallFigure, textAlign: TextAlign.center),
          const SizedBox(height: 3),
          Caps(caption, style: HatchType.labelSmall, align: TextAlign.center),
        ]),
      );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value);
  final double value;
  @override
  void paint(Canvas canvas, Size size) {
    const sw = 7.0;
    final rect = Rect.fromLTWH(sw / 2, sw / 2, size.width - sw, (size.width - sw));
    final track = Paint()
      ..color = HatchColors.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, track);
    canvas.drawArc(rect, math.pi, math.pi * value.clamp(0.0, 1.0), false, track..color = HatchColors.green);
  }

  @override
  bool shouldRepaint(_GaugePainter o) => o.value != value;
}

// ───────────────────────────── Data ─────────────────────────────

class Figure {
  const Figure(this.value, this.label);
  final String value;
  final String label;
}

/// Hairline, three equal columns of bold serif figures, hairline.
class FigureStrip extends StatelessWidget {
  const FigureStrip({super.key, required this.figures, this.compact = false});
  final List<Figure> figures;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cells = <Widget>[];
    for (var i = 0; i < figures.length; i++) {
      if (i > 0) cells.add(const SizedBox(width: 1, height: 36, child: ColoredBox(color: HatchColors.hairline)));
      cells.add(Expanded(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(figures[i].value, style: compact ? HatchType.rowTitle : HatchType.figure)),
          const SizedBox(height: 5),
          Caps(figures[i].label, style: HatchType.caps(compact ? 8 : 9), align: TextAlign.center),
        ]),
      ));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const Hairline(),
      Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 9 : 13.5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: cells),
      ),
      const Hairline(),
    ]);
  }
}

// ───────────────────────────── Navigation ─────────────────────────────

/// Avatar, caps context over a serif title, one round key.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.caps, required this.title, this.action});
  final String caps;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(HatchSpace.margin, 6, HatchSpace.margin, 12),
        child: Row(children: [
          const HatchAvatar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Caps(caps),
              const SizedBox(height: 2),
              Text(title, style: HatchType.screenTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          ?action,
        ]),
      );
}

/// Back key, centred caps label, more key.
class DetailHeader extends StatelessWidget {
  const DetailHeader({super.key, required this.caps, required this.onBack, this.trailing});
  final String caps;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(HatchSpace.margin, 6, HatchSpace.margin, 12),
        child: Row(children: [
          RoundKey(icon: Icons.chevron_left_rounded, onTap: onBack, semantic: 'Back'),
          Expanded(child: Caps(caps, style: HatchType.labelLarge, align: TextAlign.center)),
          trailing ?? const SizedBox(width: HatchSize.roundKey),
        ]),
      );
}

/// Plain words in a row; active is bold + squiggle, others italic.
class TextTabs extends StatelessWidget {
  const TextTabs({super.key, required this.options, required this.selected, required this.onChanged, this.trailing, this.padding = const EdgeInsets.symmetric(horizontal: HatchSpace.margin)});
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (var i = 0; i < options.length; i++) ...[
                  if (i > 0) const SizedBox(width: HatchSpace.tabGap),
                  _TextTab(label: options[i], active: i == selected, onTap: () => onChanged(i)),
                ],
              ]),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ]),
      );
}

class _TextTab extends StatelessWidget {
  const _TextTab({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = active ? HatchType.tabActive : HatchType.tabInactive;
    final tp = TextPainter(text: TextSpan(text: label, style: HatchType.tabActive), textDirection: TextDirection.ltr)..layout();
    return Semantics(
      selected: active,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: style),
          const SizedBox(height: 4),
          AnimatedOpacity(
            duration: HatchMotion.quick,
            opacity: active ? 1 : 0,
            child: Squiggle(width: tp.width),
          ),
        ]),
      ),
    );
  }
}

/// Serif section head with a caps summary on the same baseline.
class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.title, this.caps, this.top = HatchSpace.section});
  final String title;
  final String? caps;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(HatchSpace.margin, top, HatchSpace.margin, HatchSpace.sectionHeadGap),
        child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Text(title, style: HatchType.sectionHead)),
          if (caps != null) Caps(caps!),
        ]),
      );
}

class TabItem {
  const TabItem(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Paper tab bar with a slow wavy ink line on top and a squiggle under the active item.
class HatchTabBar extends StatelessWidget {
  const HatchTabBar({super.key, required this.items, required this.index, required this.onTap});
  final List<TabItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: HatchColors.paper,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          height: 8,
          width: double.infinity,
          child: CustomPaint(painter: _WavePainter(HatchColors.ink, HatchStroke.tabBarWave, 1.8, 120)),
        ),
        Padding(
          padding: EdgeInsets.only(top: 4, bottom: math.max(bottom, 8)),
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: items[i].label,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(i == index ? items[i].activeIcon : items[i].icon,
                          size: HatchSize.tabGlyph, color: i == index ? HatchColors.ink : HatchColors.secondary),
                      const SizedBox(height: 4),
                      Text(items[i].label, style: HatchType.tabBar(active: i == index)),
                      const SizedBox(height: 3),
                      Opacity(opacity: i == index ? 1 : 0, child: const Squiggle(width: HatchSquiggle.tabWidth)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

// ───────────────────────────── Inputs ─────────────────────────────

/// A field is a line, not a box.
class LineField extends StatefulWidget {
  const LineField({super.key, required this.label, required this.controller, this.placeholder = '', this.hand = false, this.maxLines = 1, this.onChanged});
  final String label;
  final TextEditingController controller;
  final String placeholder;
  final bool hand;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  State<LineField> createState() => _LineFieldState();
}

class _LineFieldState extends State<LineField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final empty = widget.controller.text.isEmpty;
    final style = widget.hand ? HatchType.hand(20) : HatchType.field;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Caps(widget.label),
      TextField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        maxLines: widget.maxLines,
        minLines: 1,
        style: style,
        cursorColor: HatchColors.ink,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.only(top: 6, bottom: 8),
          hintText: widget.placeholder,
          hintStyle: widget.hand ? HatchType.hand(20, color: HatchColors.faint) : HatchType.placeholder,
          border: InputBorder.none,
        ),
      ),
      AnimatedContainer(
        duration: HatchMotion.quick,
        height: empty ? HatchStroke.hairline : HatchStroke.outline,
        color: empty ? HatchColors.hairline : HatchColors.ink,
      ),
    ]);
  }
}

/// A value row that behaves like a line field but opens a picker.
class LineValue extends StatelessWidget {
  const LineValue({super.key, required this.label, required this.value, required this.onTap, this.trailing});
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Caps(label),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Row(children: [
              Expanded(child: Text(value, style: HatchType.field)),
              trailing ?? const Icon(Icons.edit_calendar_outlined, size: 18, color: HatchColors.ink),
            ]),
          ),
          const SizedBox(height: HatchStroke.outline, width: double.infinity, child: ColoredBox(color: HatchColors.ink)),
        ]),
      );
}

// ───────────────────────────── Behaviour ─────────────────────────────

/// Press feedback without Material ink: a slight sink.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(scale: _down ? 0.96 : 1, duration: HatchMotion.quick, child: widget.child),
      );
}

/// Public pressable for screens.
class Pressable extends StatelessWidget {
  const Pressable({super.key, required this.child, required this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => _Pressable(onTap: onTap, child: child);
}
