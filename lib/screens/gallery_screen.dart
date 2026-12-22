import 'package:flutter/material.dart';

import '../models/widget_store.dart';
import '../theme/hatch_tokens.dart';
import '../ui/doodles.dart';
import '../ui/hatch_components.dart';
import 'editor_screen.dart';

/// Templates as a shelf of plates. Tapping one starts a widget from it.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  int _cat = 0;
  static const _cats = ['All', 'Time', 'Daily', 'Personal'];

  void _start(WidgetTemplate? t) {
    final store = WidgetStoreScope.of(context);
    final spec = t == null ? store.createBlank() : store.createFrom(t);
    openEditor(context, spec);
  }

  @override
  Widget build(BuildContext context) {
    final items = kTemplates.where((t) => _cat == 0 || t.kind.category == _cats[_cat].toUpperCase()).toList();
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: ScreenHeader(
          caps: 'Pick a starting point',
          title: 'Gallery',
          action: RoundKey(icon: Icons.edit_outlined, onTap: () => _start(null), semantic: 'Start blank'),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: TextTabs(options: _cats, selected: _cat, onChanged: (i) => setState(() => _cat = i)),
        ),
      ),
      SliverToBoxAdapter(
        child: SectionHead(title: 'Templates', caps: '${items.length} plates', top: 20),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: HatchSpace.margin),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: HatchSpace.gridColumnGap,
            mainAxisSpacing: HatchSpace.gridRowGap,
            childAspectRatio: 0.57,
          ),
          delegate: SliverChildBuilderDelegate((context, i) {
            final t = items[i];
            return Pressable(
              onTap: () => _start(t),
              child: LayoutBuilder(builder: (context, c) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Plate(width: c.maxWidth, ground: HatchColors.plates[t.plateIndex], doodle: t.kind.doodle, serial: kTemplates.indexOf(t) + 1),
                  const SizedBox(height: 10),
                  Text(t.title, style: HatchType.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Caps('${t.size.label} · ${t.kind.label}', style: HatchType.labelSmall),
                ]);
              }),
            );
          }, childCount: items.length),
        ),
      ),
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(HatchSpace.margin + 4, 40, HatchSpace.margin + 24, 36),
          child: NoteCard(label: 'A tip', text: 'Tap a plate to start from it. Every part can change later.'),
        ),
      ),
    ]);
  }
}
