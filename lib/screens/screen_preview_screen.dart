import 'package:flutter/material.dart';

import '../models/widget_store.dart';
import '../theme/hatch_tokens.dart';
import '../ui/doodles.dart';
import '../ui/format.dart';
import '../ui/hatch_components.dart';
import '../ui/widget_view.dart';
import 'editor_screen.dart';

/// A summary sheet: the home screen as it will look, with its numbers.
class ScreenPreviewScreen extends StatefulWidget {
  const ScreenPreviewScreen({super.key, required this.onOpenStudio});
  final VoidCallback onOpenStudio;

  @override
  State<ScreenPreviewScreen> createState() => _ScreenPreviewScreenState();
}

class _ScreenPreviewScreenState extends State<ScreenPreviewScreen> {
  bool _bySize = false;

  static int _cells(WidgetSize s) => switch (s) {
        WidgetSize.small => 4,
        WidgetSize.medium => 8,
        WidgetSize.large => 16,
      };

  @override
  Widget build(BuildContext context) {
    final store = WidgetStoreScope.of(context);
    final now = DateTime.now();
    var placed = store.widgets.where((w) => w.onHomeScreen).toList();
    if (_bySize) placed.sort((a, b) => b.size.index.compareTo(a.size.index));
    final counts = {for (final s in WidgetSize.values) s: placed.where((w) => w.size == s).length};
    final used = placed.fold<int>(0, (a, w) => a + _cells(w.size));
    const pageCells = 24;
    final fill = (used / pageCells).clamp(0.0, 1.0);

    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ScreenHeader(
          caps: 'Home screen preview',
          title: 'Your screen',
          action: RoundKey(
            icon: _bySize ? Icons.view_agenda_outlined : Icons.dashboard_customize_outlined,
            onTap: () => setState(() => _bySize = !_bySize),
            semantic: _bySize ? 'Keep my order' : 'Tidy by size',
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(HatchSpace.sheetMargin, 4, HatchSpace.sheetMargin, 0),
          child: HatchSheet(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 34),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _TitleZone(title: 'Today', sub: '${monthShort(now)} ${now.day}'),
              FigureStrip(figures: [
                Figure('${counts[WidgetSize.small]}', 'Small'),
                Figure('${counts[WidgetSize.medium]}', 'Medium'),
                Figure('${counts[WidgetSize.large]}', 'Large'),
              ]),
              const SizedBox(height: 18),
              if (placed.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(children: [
                    Text('Nothing placed yet', style: HatchType.rowTitle),
                    const SizedBox(height: 4),
                    Text('Open a widget and place it on your screen.', style: HatchType.aside, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    TextLink(label: 'Go to the studio', onPressed: widget.onOpenStudio),
                  ]),
                )
              else
                LayoutBuilder(builder: (context, c) {
                  final s = c.maxWidth / WidgetSize.medium.points.width;
                  return Wrap(
                    spacing: 22 * s,
                    runSpacing: 22 * s,
                    children: [
                      for (final w in placed)
                        SizedBox(
                          width: w.size.points.width * s,
                          height: w.size.points.height * s,
                          child: GestureDetector(
                            onTap: () => openEditor(context, w),
                            child: FittedBox(
                              child: HatchWidgetView(
                                spec: w,
                                showSeconds: store.showSeconds,
                                onBump: (d) => store.bump(w, d),
                                onToggleDay: (d) => store.toggleHabitDay(w, d),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
            ]),
          ),
        ),
        // Stickers bite 12pt into the sheet's bottom edge.
        Transform.translate(
          offset: const Offset(0, -14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              GaugeSticker(
                tilt: HatchTilt.deg(-4),
                value: fill,
                figure: '${(fill * 100).round()}%',
                title: 'Page filled',
                caption: '$used of $pageCells cells',
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: BadgePill(
                        tilt: HatchTilt.stickerB,
                        icon: Icons.widgets_rounded,
                        title: '${placed.length} widgets',
                        aside: 'on your screen',
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}

/// Sheet title zone: a big centred serif name, a small line under it, and a
/// pen doodle either side.
class _TitleZone extends StatelessWidget {
  const _TitleZone({required this.title, required this.sub});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 410;
    return SizedBox(
      height: 128,
      child: Row(children: [
        Transform.rotate(angle: HatchTilt.deg(-28), child: const Doodle(DoodleKind.clock, size: 62, ground: HatchColors.sheet)),
        Expanded(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(title, style: HatchType.sheetTitle.copyWith(fontSize: narrow ? 46 : 52)),
            ),
            const SizedBox(height: 2),
            Text(sub, style: HatchType.rowTitle),
          ]),
        ),
        const Doodle(DoodleKind.habit, size: 62, ground: HatchColors.sheet),
      ]),
    );
  }
}
