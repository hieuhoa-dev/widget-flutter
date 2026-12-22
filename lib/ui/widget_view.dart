// The widget itself, as it will sit on a home screen — drawn in Butter Hatch.
// Rendered at its native point size and scaled with FittedBox by callers.

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/widget_store.dart';
import '../theme/hatch_tokens.dart';
import 'doodles.dart';
import 'format.dart';
import 'hatch_components.dart';

extension WidgetSizeGeometry on WidgetSize {
  Size get points => switch (this) {
        WidgetSize.small => const Size(158, 158),
        WidgetSize.medium => const Size(338, 158),
        WidgetSize.large => const Size(338, 354),
      };
}

/// Rebuilds on a clock tick.
class NowBuilder extends StatefulWidget {
  const NowBuilder({super.key, required this.builder, this.seconds = false});
  final Widget Function(BuildContext, DateTime) builder;
  final bool seconds;
  @override
  State<NowBuilder> createState() => _NowBuilderState();
}

class _NowBuilderState extends State<NowBuilder> {
  late DateTime _now = DateTime.now();
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(NowBuilder old) {
    super.didUpdateWidget(old);
    if (old.seconds != widget.seconds) _schedule();
  }

  void _schedule() {
    _t?.cancel();
    _t = Timer.periodic(Duration(seconds: widget.seconds ? 1 : 20), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _now);
}

class HatchWidgetView extends StatelessWidget {
  const HatchWidgetView({
    super.key,
    required this.spec,
    this.size,
    this.showSeconds = false,
    this.onBump,
    this.onToggleDay,
    this.shadow = true,
    this.live = true,
  });

  /// When false, the clock does not tick (for one-off snapshots).
  final bool live;

  final WidgetSpec spec;
  final WidgetSize? size;
  final bool showSeconds;
  final ValueChanged<int>? onBump;
  final ValueChanged<int>? onToggleDay;
  final bool shadow;

  WidgetSize get _size => size ?? spec.size;
  Color get _plate => HatchColors.plates[spec.plateIndex % HatchColors.plates.length];

  @override
  Widget build(BuildContext context) {
    final pts = _size.points;
    return SizedBox(
      width: pts.width,
      height: pts.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: HatchColors.sticker,
          borderRadius: BorderRadius.circular(22),
          border: HatchShadow.stickerEdge,
          boxShadow: shadow ? HatchShadow.sticker : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: _maybeLive(
            builder: (context, now) => Padding(
              padding: const EdgeInsets.all(16),
              child: switch (_size) {
                WidgetSize.small => _small(now),
                WidgetSize.medium => _medium(now),
                WidgetSize.large => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SizedBox(height: 126, child: _medium(now)),
                    const SizedBox(height: 14),
                    Expanded(child: _largeExtra(now)),
                  ]),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _maybeLive({required Widget Function(BuildContext, DateTime) builder}) => live
      ? NowBuilder(seconds: showSeconds && spec.kind == WidgetKind.clock, builder: builder)
      : Builder(builder: (context) => builder(context, DateTime.now()));

  String get _title => spec.title.trim().isEmpty ? spec.kind.label : spec.title.trim();

  // ── Small ──
  Widget _small(DateTime now) {
    final doodle = spec.kind.doodle;
    Widget corner = Positioned(right: -4, bottom: -6, child: Doodle(doodle, size: 54, ground: HatchColors.sticker));
    switch (spec.kind) {
      case WidgetKind.clock:
        return Stack(clipBehavior: Clip.none, children: [
          corner,
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Caps('${dayShort(now)} · ${monthShort(now)} ${now.day}'),
            const SizedBox(height: 6),
            _clockFigure(now, 38),
            Text(greeting(now), style: HatchType.asideSmall),
          ]),
        ]);
      case WidgetKind.weather:
        return Stack(clipBehavior: Clip.none, children: [
          corner,
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Caps(spec.city),
            const SizedBox(height: 4),
            Text('24°', style: HatchType.cover.copyWith(fontSize: 44)),
            Text('soft sun, light air', style: HatchType.asideSmall),
          ]),
        ]);
      case WidgetKind.countdown:
        final d = daysUntil(spec.target, now);
        return Stack(clipBehavior: Clip.none, children: [
          corner,
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Caps(d >= 0 ? 'Days until' : 'Days since'),
            const SizedBox(height: 4),
            Text('${d.abs()}', style: HatchType.cover.copyWith(fontSize: 46)),
            SizedBox(width: 86, child: Text(_title, style: HatchType.itemTitle, maxLines: 2, overflow: TextOverflow.ellipsis)),
          ]),
        ]);
      case WidgetKind.counter:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Caps(_title),
          const SizedBox(height: 2),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(child: Text('${spec.count}', style: HatchType.cover.copyWith(fontSize: 48))),
            ),
          ),
          Row(children: [
            RoundKey(icon: Icons.remove_rounded, size: 34, onTap: onBump == null ? null : () => onBump!(-1), semantic: 'Minus one'),
            const SizedBox(width: 10),
            RoundKey(icon: Icons.add_rounded, size: 34, onTap: onBump == null ? null : () => onBump!(1), semantic: 'Plus one'),
          ]),
        ]);
      case WidgetKind.note:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Caps('Note to self'),
          const SizedBox(height: 6),
          Expanded(
            child: Text(spec.note.isEmpty ? 'Write something kind.' : spec.note,
                style: HatchType.hand(18), maxLines: 4, overflow: TextOverflow.fade),
          ),
          const Squiggle(width: 54),
        ]);
      case WidgetKind.habit:
        final done = spec.habitDays.where((x) => x).length;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Caps('This week'),
          const SizedBox(height: 4),
          Text(_title, style: HatchType.rowTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
          const Spacer(),
          _habitRow(now, 14),
          const SizedBox(height: 10),
          ThinBar(value: done / 7, label: '$done of 7'),
        ]);
    }
  }

  // ── Medium (also the top of Large) ──
  Widget _medium(DateTime now) {
    return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(child: Plate(width: 88, ground: _plate, doodle: spec.kind.doodle, serial: spec.serial, tilt: HatchTilt.heroPlate)),
      const SizedBox(width: 16),
      Expanded(child: _mediumBody(now)),
    ]);
  }

  Widget _mediumBody(DateTime now) {
    switch (spec.kind) {
      case WidgetKind.clock:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const LiveLabel('Now'),
          const SizedBox(height: 4),
          _clockFigure(now, 40),
          Text(longDate(now), style: HatchType.asideSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          const Spacer(),
          ThinBar(value: (now.hour * 60 + now.minute) / 1440, label: 'Of the day'),
        ]);
      case WidgetKind.weather:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Caps('${spec.city} · today'),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text('24°', style: HatchType.cover.copyWith(fontSize: 42)),
              const SizedBox(width: 8),
              Text('H 27° · L 19°', style: HatchType.meta),
            ]),
          ),
          Text('Soft sun, a light breeze by four.', style: HatchType.asideSmall, maxLines: 2),
          const Spacer(),
          const ThinBar(value: 0.2, label: 'Chance of rain'),
        ]);
      case WidgetKind.countdown:
        final d = daysUntil(spec.target, now);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Caps(shortDate(spec.target)),
          const SizedBox(height: 4),
          Text(_title, style: HatchType.screenTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(d >= 0 ? '${d.abs()} days to go' : '${d.abs()} days ago', style: HatchType.aside),
          const Spacer(),
          ThinBar(value: d <= 0 ? 1 : (1 - d / 100).clamp(0.0, 1.0), label: 'Of 100 days'),
        ]);
      case WidgetKind.counter:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Caps(_title),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Text('${spec.count}', style: HatchType.cover.copyWith(fontSize: 44)),
                const SizedBox(width: 6),
                Text('today', style: HatchType.aside),
              ]),
            ),
          ),
          Row(children: [
            RoundKey(icon: Icons.remove_rounded, size: 34, onTap: onBump == null ? null : () => onBump!(-1), semantic: 'Minus one'),
            const SizedBox(width: 10),
            RoundKey(icon: Icons.add_rounded, size: 34, onTap: onBump == null ? null : () => onBump!(1), semantic: 'Plus one'),
          ]),
        ]);
      case WidgetKind.note:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Caps(_title),
          const SizedBox(height: 6),
          Expanded(
            child: Text(spec.note.isEmpty ? 'Write something kind.' : spec.note,
                style: HatchType.hand(19), maxLines: 4, overflow: TextOverflow.fade),
          ),
          const Squiggle(width: 60),
        ]);
      case WidgetKind.habit:
        final done = spec.habitDays.where((x) => x).length;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Caps('This week'),
          const SizedBox(height: 4),
          Text(_title, style: HatchType.screenTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          const Spacer(),
          _habitRow(now, 18),
          const SizedBox(height: 10),
          ThinBar(value: done / 7, label: '$done of 7 days'),
        ]);
    }
  }

  // ── Large extra zone ──
  Widget _largeExtra(DateTime now) {
    switch (spec.kind) {
      case WidgetKind.clock:
        final utc = now.toUtc();
        String at(int h) => hhmm(utc.add(Duration(hours: h)));
        return Column(children: [
          FigureStrip(figures: [Figure(at(0), 'London'), Figure(at(9), 'Tokyo'), Figure(at(-5), 'New York')]),
          const SizedBox(height: 14),
          Text('A quiet hour is still an hour.', style: HatchType.aside),
        ]);
      case WidgetKind.weather:
        const temps = [27, 25, 22, 24, 26];
        return Column(children: [
          const Hairline(),
          const SizedBox(height: 14),
          Row(children: [
            for (var i = 0; i < 5; i++)
              Expanded(
                child: Column(children: [
                  Caps(dayShort(now.add(Duration(days: i + 1)))),
                  const SizedBox(height: 6),
                  Doodle(i == 2 ? DoodleKind.weather : DoodleKind.weather, size: 34, garnish: false, spot: i == 0, ground: HatchColors.sticker),
                  const SizedBox(height: 6),
                  Text('${temps[i]}°', style: HatchType.rowTitle),
                ]),
              ),
          ]),
          const Spacer(),
          Caps('Sample forecast', style: HatchType.labelSmall),
        ]);
      case WidgetKind.countdown:
        final d = daysUntil(spec.target, now).abs();
        return Column(children: [
          FigureStrip(figures: [Figure('${d ~/ 7}', 'Weeks'), Figure('$d', 'Days'), Figure('${d * 24}', 'Hours')]),
          const SizedBox(height: 14),
          Text('Marked for ${dayName(spec.target)}, ${shortDate(spec.target)}.', style: HatchType.aside),
        ]);
      case WidgetKind.counter:
        final hist = [for (var i = 6; i >= 1; i--) ((spec.count * 7 + i * 5) % 9)] + [spec.count];
        return Column(children: [
          const Hairline(),
          const SizedBox(height: 14),
          Expanded(child: _PenBars(values: hist, labels: [for (var i = 6; i >= 0; i--) dayShort(now.subtract(Duration(days: i)))[0]])),
        ]);
      case WidgetKind.note:
        return Stack(children: [
          const Hairline(),
          Positioned.fill(
            child: Column(children: [for (var i = 0; i < 5; i++) ...[const Spacer(), const Hairline()]]),
          ),
          Text('Written ${dayName(spec.edited).toLowerCase()}, kept close.', style: HatchType.hand(18, color: HatchColors.secondary)),
        ]);
      case WidgetKind.habit:
        final done = spec.habitDays.where((x) => x).length;
        var streak = 0;
        for (var i = spec.habitDays.length - 1; i >= 0; i--) {
          if (!spec.habitDays[i]) break;
          streak++;
        }
        return Column(children: [
          FigureStrip(figures: [Figure('$done', 'Days done'), Figure('$streak', 'Streak'), Figure('${(done / 7 * 100).round()}%', 'Week')]),
          const SizedBox(height: 14),
          Text('Small boxes, kept daily.', style: HatchType.aside),
        ]);
    }
  }

  Widget _clockFigure(DateTime now, double size) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(hhmm(now), style: HatchType.cover.copyWith(fontSize: size, fontFeatures: const [FontFeature.tabularFigures()])),
          if (showSeconds) ...[
            const SizedBox(width: 3),
            Text(ss(now), style: HatchType.smallFigure.copyWith(color: HatchColors.secondary)),
          ],
        ],
      ));

  Widget _habitRow(DateTime now, double size) {
    final today = now.weekday - 1;
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      for (var i = 0; i < 7; i++)
        GestureDetector(
          onTap: onToggleDay == null ? null : () => onToggleDay!(i),
          child: StepMarker(
            spec.habitDays[i]
                ? MarkerState.done
                : i == today
                    ? MarkerState.current
                    : i > today
                        ? MarkerState.locked
                        : MarkerState.todo,
            size: size,
          ),
        ),
    ]);
  }
}

/// Pen bar chart: 8pt ink bars with round tops; today's has a butter copy.
class _PenBars extends StatelessWidget {
  const _PenBars({required this.values, required this.labels});
  final List<int> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(1, (a, b) => b > a ? b : a);
    return Column(children: [
      Expanded(
        child: LayoutBuilder(builder: (context, c) {
          return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Center(
                  child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
                    if (i == values.length - 1 && values[i] > 0)
                      Positioned(
                        left: 3,
                        top: 2,
                        child: Container(
                          width: 8,
                          height: (c.maxHeight - 6) * values[i] / maxV,
                          decoration: const BoxDecoration(color: HatchColors.butter, borderRadius: BorderRadius.vertical(top: Radius.circular(4))),
                        ),
                      ),
                    Container(
                      width: values[i] == 0 ? 3 : 8,
                      height: values[i] == 0 ? 3 : (c.maxHeight - 6) * values[i] / maxV,
                      decoration: BoxDecoration(
                        color: values[i] == 0 ? HatchColors.hairline : HatchColors.ink,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                  ]),
                ),
              ),
          ]);
        }),
      ),
      const Hairline(),
      const SizedBox(height: 6),
      Row(children: [for (final l in labels) Expanded(child: Caps(l, align: TextAlign.center))]),
    ]);
  }
}
