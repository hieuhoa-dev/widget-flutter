import 'package:flutter/material.dart';

import '../theme/hatch_tokens.dart';
import '../ui/doodles.dart';
import '../ui/hatch_components.dart';

/// First-launch cover: wordmark, a big serif headline, a pen scene running off
/// both edges, the ink capsule and an italic link.
class CoverScreen extends StatelessWidget {
  const CoverScreen({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 410;
    final headline = HatchType.cover.copyWith(fontSize: narrow ? 50 : 57);
    return Scaffold(
      body: SafeArea(
        bottom: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(HatchSpace.coverMargin, 14, HatchSpace.coverMargin, 0),
            child: Row(children: [
              Text('Hatch', style: HatchType.wordmark),
              const Spacer(),
              const Caps('A widget journal'),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(HatchSpace.coverMargin, 22, HatchSpace.coverMargin, 0),
            child: Text('Small things\nworth keeping\nclose.', style: headline),
          ),
          Expanded(child: CustomPaint(painter: CoverScenePainter(), size: Size.infinite)),
          Padding(
            padding: const EdgeInsets.fromLTRB(HatchSpace.coverMargin, 10, HatchSpace.coverMargin, 6),
            child: PrimaryCapsule(label: 'Start making widgets', onPressed: onStart),
          ),
          Center(child: TextLink(label: 'I already have a few', onPressed: onStart)),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}
