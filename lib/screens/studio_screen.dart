import 'package:flutter/material.dart';

import '../models/widget_store.dart';
import '../theme/hatch_tokens.dart';
import '../ui/doodles.dart';
import '../ui/format.dart';
import '../ui/hatch_components.dart';
import 'editor_screen.dart';

/// Home: header, the widget in progress, the totals, filters and the shelf.
class StudioScreen extends StatefulWidget {
  const StudioScreen({super.key, required this.onOpenGallery});
  final VoidCallback onOpenGallery;

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  int _filter = 0; // 0 all, 1..3 sizes
  bool _newestFirst = true;

  @override
  Widget build(BuildContext context) {
    final store = WidgetStoreScope.of(context);
    final now = DateTime.now();
    final current = store.current;
    var items = store.widgets.where((w) => _filter == 0 || w.size.index == _filter - 1).toList()
      ..sort((a, b) => _newestFirst ? b.serial.compareTo(a.serial) : a.serial.compareTo(b.serial));

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: ScreenHeader(
          caps: longDate(now),
          title: 'Widget studio',
          action: RoundKey(icon: Icons.add_rounded, onTap: widget.onOpenGallery, semantic: 'New widget'),
        ),
      ),
      if (current != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(HatchSpace.margin, 8, HatchSpace.margin, 0),
            child: _HeroSticker(spec: current, onTap: () => openEditor(context, current)),
          ),
        ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(HatchSpace.margin, 22, HatchSpace.margin, 0),
          child: FigureStrip(figures: [
            Figure('${store.widgets.length}', 'Widgets'),
            Figure('${store.onScreenCount}', 'On screen'),
            Figure('${store.kindsUsed.length} / ${WidgetKind.values.length}', 'Kinds tried'),
          ]),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 22),
          child: TextTabs(
            options: const ['All', 'Small', 'Medium', 'Large'],
            selected: _filter,
            onChanged: (i) => setState(() => _filter = i),
            trailing: Semantics(
              button: true,
              label: _newestFirst ? 'Sorted newest first' : 'Sorted oldest first',
              child: GestureDetector(
                onTap: () => setState(() => _newestFirst = !_newestFirst),
                child: const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.swap_vert_rounded, size: 18, color: HatchColors.ink),
                ),
              ),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SectionHead(
          title: 'Your widgets',
          caps: '${items.length} kept · ${items.where((w) => w.onHomeScreen).length} on screen',
          top: 20,
        ),
      ),
      if (items.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(HatchSpace.margin + 4, 18, HatchSpace.margin + 20, 30),
            child: NoteCard(
              label: 'Empty shelf',
              text: store.widgets.isEmpty ? 'Nothing here yet. Tap + and pick a plate to start.' : 'No ${['', 'small', 'medium', 'large'][_filter]} widgets yet.',
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(HatchSpace.margin, 0, HatchSpace.margin, 30),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: HatchSpace.gridColumnGap,
              mainAxisSpacing: HatchSpace.gridRowGap,
              childAspectRatio: 0.57,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => _ShelfCell(spec: items[i], onTap: () => openEditor(context, items[i])),
              childCount: items.length,
            ),
          ),
        ),
    ]);
  }
}

class _HeroSticker extends StatelessWidget {
  const _HeroSticker({required this.spec, required this.onTap});
  final WidgetSpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ground = HatchColors.plates[spec.plateIndex % HatchColors.plates.length];
    const stepNames = ['Pick a template', 'Give it a name', 'Choose a size', 'Place on screen'];
    final next = spec.steps.indexWhere((s) => !s);
    return Pressable(
      onTap: onTap,
      child: Stack(clipBehavior: Clip.none, children: [
        Sticker(
          child: SizedBox(
            height: 124,
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Plate(width: 88, ground: ground, doodle: spec.kind.doodle, serial: spec.serial, tilt: HatchTilt.heroPlate)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 30),
                    child: LiveLabel(next == -1 ? 'On your screen' : 'Making now'),
                  ),
                  const SizedBox(height: 6),
                  Text(spec.title.isEmpty ? 'Untitled ${spec.kind.label.toLowerCase()}' : spec.title,
                      style: HatchType.screenTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(next == -1 ? '${spec.size.label} ${spec.kind.label.toLowerCase()}, all set' : 'Next: ${stepNames[next].toLowerCase()}',
                      style: HatchType.aside, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  ThinBar(value: spec.setupProgress, label: 'Setup ${spec.stepsDone} of ${spec.steps.length}'),
                ]),
              ),
            ]),
          ),
        ),
        const Positioned(right: 22, top: -8, child: BookmarkRibbon()),
      ]),
    );
  }
}

class _ShelfCell extends StatelessWidget {
  const _ShelfCell({required this.spec, required this.onTap});
  final WidgetSpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ground = HatchColors.plates[spec.plateIndex % HatchColors.plates.length];
    return Pressable(
      onTap: onTap,
      child: LayoutBuilder(builder: (context, c) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Plate(width: c.maxWidth, ground: ground, doodle: spec.kind.doodle, serial: spec.serial),
          const SizedBox(height: 10),
          Text(spec.title.isEmpty ? 'Untitled' : spec.title, style: HatchType.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Caps('${spec.size.label} · ${spec.onHomeScreen ? 'on screen' : spec.kind.label}', style: HatchType.labelSmall),
        ]);
      }),
    );
  }
}
