import 'package:flutter/material.dart';

import '../models/widget_store.dart';
import '../services/home_screen_sync.dart';
import '../theme/hatch_tokens.dart';
import '../ui/doodles.dart';
import '../ui/format.dart';
import '../ui/hatch_components.dart';
import '../ui/widget_view.dart';

Future<void> openEditor(BuildContext context, WidgetSpec spec) => Navigator.of(context).push(editorRoute(spec));

Route<void> editorRoute(WidgetSpec spec) {
  return PageRouteBuilder(
    transitionDuration: HatchMotion.settle,
    reverseTransitionDuration: HatchMotion.quick,
    pageBuilder: (_, _, _) => EditorScreen(specId: spec.id),
    transitionsBuilder: (_, a, _, child) {
      final c = CurvedAnimation(parent: a, curve: HatchMotion.curve);
      return FadeTransition(
        opacity: c,
        child: SlideTransition(position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(c), child: child),
      );
    },
  );
}

/// Detail screen: live preview on a sheet, then every property as a line.
class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.specId});
  final String specId;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  late final TextEditingController _city;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final spec = WidgetStoreScope.of(context).byId(widget.specId);
    _title = TextEditingController(text: spec?.title ?? '');
    _note = TextEditingController(text: spec?.note ?? '');
    _city = TextEditingController(text: spec?.city ?? '');
    _ready = true;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = WidgetStoreScope.of(context);
    final spec = store.byId(widget.specId);
    if (spec == null) return const Scaffold();
    void edit(void Function(WidgetSpec w) f) => store.update(spec, f);

    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: DetailHeader(
                caps: 'Widget No. ${spec.serial.toString().padLeft(2, '0')} · ${spec.kind.label}',
                onBack: () => Navigator.pop(context),
                trailing: _MoreKey(
                  onDuplicate: () {
                    final copy = store.duplicate(spec);
                    Navigator.of(context).pushReplacement(editorRoute(copy));
                  },
                  onDelete: () {
                    Navigator.pop(context);
                    store.remove(spec);
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 14),
                child: TextTabs(
                  options: [for (final s in WidgetSize.values) s.label],
                  selected: spec.size.index,
                  onChanged: (i) => edit((w) {
                    w.size = WidgetSize.values[i];
                    w.sizeChosen = true;
                  }),
                  trailing: Padding(padding: const EdgeInsets.only(top: 3), child: Caps(spec.size.grid)),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _PreviewSheet(spec: spec, store: store)),
            SliverToBoxAdapter(child: SectionHead(title: 'Details', caps: 'Edited ${monthShort(spec.edited)} ${spec.edited.day}')),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: HatchSpace.margin),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  LineField(label: 'Name', controller: _title, placeholder: 'Give it a name', onChanged: (v) => edit((w) => w.title = v)),
                  const SizedBox(height: 20),
                  ..._kindFields(spec, store, edit),
                ]),
              ),
            ),
            SliverToBoxAdapter(child: SectionHead(title: 'Kind', caps: spec.kind.label)),
            SliverToBoxAdapter(
              child: _PlateRow(
                count: WidgetKind.values.length,
                selected: spec.kind.index,
                builder: (i, sel) => Plate(width: 40, ground: HatchColors.plates[spec.plateIndex], doodle: WidgetKind.values[i].doodle, selected: sel),
                label: (i) => WidgetKind.values[i].label,
                onTap: (i) => edit((w) => w.kind = WidgetKind.values[i]),
              ),
            ),
            SliverToBoxAdapter(child: SectionHead(title: 'Ground', caps: HatchColors.plateNames[spec.plateIndex])),
            SliverToBoxAdapter(
              child: _PlateRow(
                count: HatchColors.plates.length,
                selected: spec.plateIndex,
                builder: (i, sel) => Plate(width: 40, ground: HatchColors.plates[i], doodle: spec.kind.doodle, selected: sel),
                label: (i) => HatchColors.plateNames[i],
                onTap: (i) => edit((w) => w.plateIndex = i),
              ),
            ),
            SliverToBoxAdapter(child: SectionHead(title: 'Setup', caps: 'Step ${(spec.stepsDone + 1).clamp(1, 4)} of 4')),
            SliverToBoxAdapter(child: _StepList(spec: spec)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(HatchSpace.coverMargin, 30, HatchSpace.coverMargin, 8),
                child: Column(children: [
                  PrimaryCapsule(
                    label: spec.onHomeScreen ? 'Done' : 'Place on home screen',
                    onPressed: () async {
                      final placing = !spec.onHomeScreen;
                      final messenger = ScaffoldMessenger.of(context);
                      final nav = Navigator.of(context);
                      edit((w) {
                        w.onHomeScreen = true;
                        w.sizeChosen = true;
                      });
                      if (!placing) {
                        nav.pop();
                        return;
                      }
                      final message = await _pin(spec);
                      nav.pop();
                      messenger.showSnackBar(SnackBar(content: Text(message)));
                    },
                  ),
                  const SizedBox(height: 8),
                  if (spec.onHomeScreen && HomeScreenSync.supported)
                    TextLink(
                      label: 'Add it to the launcher again',
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final message = await _pin(spec);
                        messenger.showSnackBar(SnackBar(content: Text(message)));
                      },
                    ),
                  TextLink(
                    label: spec.onHomeScreen ? 'Take it off the screen' : 'Keep it on the shelf',
                    onPressed: () {
                      if (spec.onHomeScreen) {
                        edit((w) => w.onHomeScreen = false);
                      } else {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  /// Asks the launcher to add the widget; returns what to tell the user.
  Future<String> _pin(WidgetSpec spec) async {
    final name = spec.title.trim().isEmpty ? 'Your widget' : spec.title.trim();
    final sync = HomeScreenSyncScope.maybeOf(context);
    if (sync == null || !HomeScreenSync.supported) return '$name is in your screen preview.';
    final picker = 'long-press your home screen, open Widgets and pick Hatch · ${spec.size.label}';
    return switch (await sync.pin(spec)) {
      PinResult.requested => 'Confirm in the dialog to add $name. No dialog? $picker.',
      PinResult.unsupported => 'This launcher cannot add it for you: $picker.',
      PinResult.failed => 'Could not reach the launcher. Instead, $picker.',
    };
  }

  List<Widget> _kindFields(WidgetSpec spec, WidgetStore store, void Function(void Function(WidgetSpec)) edit) {
    switch (spec.kind) {
      case WidgetKind.clock:
        return [
          LineValue(
            label: 'Seconds',
            value: store.showSeconds ? 'Shown' : 'Hidden',
            trailing: CheckMarker(value: store.showSeconds, onChanged: store.setShowSeconds, semantic: 'Show seconds'),
            onTap: () => store.setShowSeconds(!store.showSeconds),
          ),
        ];
      case WidgetKind.weather:
        return [LineField(label: 'Place', controller: _city, placeholder: 'A city', onChanged: (v) => edit((w) => w.city = v))];
      case WidgetKind.countdown:
        return [
          LineValue(
            label: 'The day',
            value: '${dayShort(spec.target)}, ${shortDate(spec.target)}',
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: spec.target,
                firstDate: DateTime(now.year - 5),
                lastDate: DateTime(now.year + 10),
              );
              if (picked != null) edit((w) => w.target = picked);
            },
          ),
        ];
      case WidgetKind.counter:
        return [
          LineValue(
            label: 'Count',
            value: '${spec.count}',
            onTap: () {},
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              RoundKey(icon: Icons.remove_rounded, size: 32, onTap: () => store.bump(spec, -1), semantic: 'Minus one'),
              const SizedBox(width: 10),
              RoundKey(icon: Icons.add_rounded, size: 32, onTap: () => store.bump(spec, 1), semantic: 'Plus one'),
              const SizedBox(width: 10),
              RoundKey(icon: Icons.restart_alt_rounded, size: 32, onTap: () => store.bump(spec, -spec.count), semantic: 'Reset'),
            ]),
          ),
        ];
      case WidgetKind.note:
        return [LineField(label: 'Your words', controller: _note, hand: true, maxLines: 4, placeholder: 'Write something kind', onChanged: (v) => edit((w) => w.note = v))];
      case WidgetKind.habit:
        const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
        return [
          const Caps('This week'),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var i = 0; i < 7; i++)
              Column(children: [
                CheckMarker(value: spec.habitDays[i], onChanged: (_) => store.toggleHabitDay(spec, i), semantic: 'Day ${i + 1}'),
                const SizedBox(height: 6),
                Caps(days[i], style: HatchType.labelSmall),
              ]),
          ]),
        ];
    }
  }
}

class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.spec, required this.store});
  final WidgetSpec spec;
  final WidgetStore store;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HatchSpace.sheetMargin),
      child: HatchSheet(
        padding: const EdgeInsets.fromLTRB(16, 26, 16, 26),
        child: LayoutBuilder(builder: (context, c) {
          final s = (c.maxWidth - 8) / WidgetSize.medium.points.width;
          final pts = spec.size.points;
          return AnimatedSize(
            duration: HatchMotion.settle,
            curve: HatchMotion.curve,
            child: Center(
              child: Transform.rotate(
                angle: HatchTilt.preview,
                child: SizedBox(
                  width: pts.width * s,
                  height: pts.height * s,
                  child: FittedBox(
                    child: HatchWidgetView(
                      spec: spec,
                      showSeconds: store.showSeconds,
                      onBump: (d) => store.bump(spec, d),
                      onToggleDay: (d) => store.toggleHabitDay(spec, d),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _PlateRow extends StatelessWidget {
  const _PlateRow({required this.count, required this.selected, required this.builder, required this.label, required this.onTap});
  final int count;
  final int selected;
  final Widget Function(int i, bool selected) builder;
  final String Function(int i) label;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 72,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: HatchSpace.margin),
          itemCount: count,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, i) => Semantics(
            button: true,
            selected: i == selected,
            label: label(i),
            child: Pressable(onTap: () => onTap(i), child: Align(alignment: Alignment.topCenter, child: builder(i, i == selected))),
          ),
        ),
      );
}

class _StepList extends StatelessWidget {
  const _StepList({required this.spec});
  final WidgetSpec spec;

  @override
  Widget build(BuildContext context) {
    const names = ['Pick a template', 'Give it a name', 'Choose a size', 'Place on screen'];
    const asides = ['Started from the gallery', 'Something you will recognise', 'Use the tabs above the preview', 'The big button below'];
    final steps = spec.steps;
    final current = steps.indexWhere((s) => !s);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HatchSpace.margin),
      child: Column(children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                width: HatchSize.stepMarker,
                child: Column(children: [
                  StepMarker(steps[i]
                      ? MarkerState.done
                      : i == current
                          ? MarkerState.current
                          : MarkerState.locked),
                  if (i < steps.length - 1)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        color: steps[i] && steps[i + 1] ? HatchColors.ink : HatchColors.hairline,
                      ),
                    ),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(names[i], style: HatchType.rowTitle.copyWith(color: steps[i] || i == current ? HatchColors.ink : HatchColors.secondary)),
                    if (i == current) ...[
                      const SizedBox(height: 10),
                      ThinBar(value: spec.setupProgress, showPercent: false),
                      const SizedBox(height: 6),
                      Row(children: [
                        Expanded(child: Text(asides[i], style: HatchType.asideRow)),
                        Text('${(spec.setupProgress * 100).round()}%', style: HatchType.smallFigure),
                      ]),
                    ],
                  ]),
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}

class _MoreKey extends StatelessWidget {
  const _MoreKey({required this.onDuplicate, required this.onDelete});
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => PopupMenuButton<int>(
        tooltip: 'More',
        offset: const Offset(0, 44),
        onSelected: (v) => v == 0 ? onDuplicate() : onDelete(),
        itemBuilder: (_) => [
          PopupMenuItem(value: 0, child: Text('Duplicate', style: HatchType.rowTitle)),
          PopupMenuItem(value: 1, child: Text('Delete', style: HatchType.rowTitle.copyWith(color: HatchColors.brick))),
        ],
        child: IgnorePointer(child: RoundKey(icon: Icons.more_horiz_rounded, onTap: () {}, semantic: 'More')),
      );
}
