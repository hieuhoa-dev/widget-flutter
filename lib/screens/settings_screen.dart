import 'package:flutter/material.dart';

import '../models/widget_store.dart';
import '../theme/hatch_tokens.dart';
import '../ui/hatch_components.dart';

/// Preferences as plain rows on bare paper — never a stack of white cards.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = WidgetStoreScope.of(context);
    return ListView(padding: const EdgeInsets.only(bottom: 30), children: [
      const ScreenHeader(caps: 'How widgets behave', title: 'Settings'),
      const SectionHead(title: 'Widgets', caps: 'Applies to all', top: 14),
      _Row(
        title: 'Refresh every',
        aside: 'How often widgets look up the time and weather',
        trailing: Text('${store.refreshMinutes} min', style: HatchType.smallFigure),
        onTap: store.cycleRefresh,
      ),
      _Row(
        title: 'New widgets start',
        aside: 'The size a blank widget begins at',
        trailing: Text(store.defaultSize.label, style: HatchType.smallFigure),
        onTap: store.cycleDefaultSize,
      ),
      _Row(
        title: 'Show seconds',
        aside: 'On clocks, in a small figure',
        trailing: CheckMarker(value: store.showSeconds, onChanged: store.setShowSeconds, semantic: 'Show seconds'),
        onTap: () => store.setShowSeconds(!store.showSeconds),
      ),
      _Row(
        title: 'Week starts Monday',
        aside: 'For habit boxes',
        trailing: CheckMarker(value: store.mondayFirst, onChanged: store.setMondayFirst, semantic: 'Week starts Monday'),
        onTap: () => store.setMondayFirst(!store.mondayFirst),
        last: true,
      ),
      const SectionHead(title: 'Studio', caps: 'Careful'),
      _Row(
        title: 'Clear the shelf',
        titleColor: HatchColors.brick,
        aside: 'Removes every widget you have made',
        trailing: const Icon(Icons.chevron_right_rounded, color: HatchColors.secondary),
        onTap: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => _ConfirmDialog(count: store.widgets.length),
          );
          if (ok == true) store.resetStudio();
        },
        last: true,
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(HatchSpace.margin + 4, 44, HatchSpace.margin + 24, 0),
        child: NoteCard(label: 'Note to self', text: 'Fewer widgets, kept well, beat a full screen.'),
      ),
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.aside, required this.trailing, required this.onTap, this.last = false, this.titleColor});
  final String title;
  final String aside;
  final Widget trailing;
  final VoidCallback onTap;
  final bool last;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(children: [
          SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: HatchSpace.margin),
              child: Row(children: [
                Expanded(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: HatchType.rowTitle.copyWith(color: titleColor)),
                    const SizedBox(height: 2),
                    Text(aside, style: HatchType.asideRow, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
                const SizedBox(width: 12),
                trailing,
              ]),
            ),
          ),
          if (!last) const Hairline(indent: HatchSpace.margin),
        ]),
      );
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Sticker(
          tilt: HatchTilt.deg(-1.5),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Caps('Clear the shelf'),
            const SizedBox(height: 6),
            Text('Remove all $count widgets?', style: HatchType.screenTitle),
            const SizedBox(height: 6),
            Text('They will leave your home screen too. This cannot be undone.', style: HatchType.aside),
            const SizedBox(height: 18),
            PrimaryCapsule(label: 'Keep them', onPressed: () => Navigator.pop(context, false)),
            const SizedBox(height: 6),
            Center(child: TextLink(label: 'Clear everything', color: HatchColors.brick, onPressed: () => Navigator.pop(context, true))),
          ]),
        ),
      );
}
