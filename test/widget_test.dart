import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test_ui/main.dart';
import 'package:test_ui/models/widget_store.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    // Use the real bundled faces so layout matches the device.
    await _loadFont('Gelasio', ['assets/fonts/Gelasio-Variable.ttf', 'assets/fonts/Gelasio-Italic-Variable.ttf']);
    await _loadFont('Caveat', ['assets/fonts/Caveat-Variable.ttf']);
  });

  testWidgets('Cover leads into the studio and the tally still counts', (tester) async {
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final store = WidgetStore();
    await tester.pumpWidget(MyApp(store: store));
    await tester.pump();

    expect(find.text('Start making widgets'), findsOneWidget);
    await tester.tap(find.text('Start making widgets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Widget studio'), findsOneWidget);

    // The original counter feature lives on as the Tally widget.
    final tally = store.widgets.firstWhere((w) => w.kind == WidgetKind.counter);
    final before = tally.count;
    store.bump(tally, 1);
    expect(tally.count, before + 1);

    // Every tab renders.
    for (final tab in ['Gallery', 'Screen', 'Settings', 'Studio']) {
      await tester.tap(find.text(tab).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    }

    // Open the editor from the hero sticker.
    await tester.tap(find.text('Lunar New Year').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Details'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Place on home screen'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Place on home screen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(store.widgets.firstWhere((w) => w.title == 'Lunar New Year').onHomeScreen, isTrue);
    expect(tester.takeException(), isNull);
  });
}
