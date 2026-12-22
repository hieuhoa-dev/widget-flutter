// Bridges the studio to real Android home-screen widgets.
//
// Flutter cannot draw on the launcher, so each placed widget is rendered to a
// PNG in the Butter Hatch style and handed to a small native AppWidgetProvider
// (android/app/src/main/kotlin/.../HatchWidgets.kt), which shows the image and
// opens the editor when tapped.

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../models/widget_store.dart';
import '../ui/widget_view.dart';

enum PinResult { requested, unsupported, failed }

class HomeScreenSync {
  HomeScreenSync(this.store);

  final WidgetStore store;
  Timer? _debounce;
  bool _busy = false;
  bool _again = false;

  static const _package = 'com.test_ui.test_ui';
  static const _storeKey = 'hatch_store';

  /// Native provider class per size; must match AndroidManifest.xml.
  static String providerFor(WidgetSize s) => switch (s) {
        WidgetSize.small => 'HatchSmallWidget',
        WidgetSize.medium => 'HatchMediumWidget',
        WidgetSize.large => 'HatchLargeWidget',
      };

  static bool get supported => !kIsWeb && Platform.isAndroid;

  /// Loads the saved studio, then keeps the launcher in step with every change.
  Future<void> start() async {
    if (!supported) return;
    try {
      final raw = await HomeWidget.getWidgetData<String>(_storeKey);
      if (raw != null && raw.isNotEmpty) {
        store.restore((jsonDecode(raw) as Map).cast<String, dynamic>());
      }
    } catch (e) {
      debugPrint('Hatch: could not load saved studio: $e');
    }
    store.addListener(_schedule);
    await syncNow();
  }

  void dispose() {
    _debounce?.cancel();
    store.removeListener(_schedule);
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), syncNow);
  }

  /// Saves the studio, re-renders placed widgets and refreshes the launcher.
  Future<void> syncNow() async {
    if (!supported) return;
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      await HomeWidget.saveWidgetData<String>(_storeKey, jsonEncode(store.toJson()));

      final placed = store.widgets.where((w) => w.onHomeScreen).toList();
      for (final w in placed) {
        await HomeWidget.renderFlutterWidget(
          _snapshot(w),
          key: 'img_${w.id}',
          logicalSize: w.size.points,
          pixelRatio: 2.5,
        );
      }
      for (final size in WidgetSize.values) {
        final ids = placed.where((w) => w.size == size).map((w) => w.id).join(',');
        await HomeWidget.saveWidgetData<String>('placed_${size.name}', ids);
      }
      // Every spec id that still exists, so native can drop stale mappings.
      await HomeWidget.saveWidgetData<String>('all_ids', store.widgets.map((w) => w.id).join(','));

      for (final size in WidgetSize.values) {
        await HomeWidget.updateWidget(qualifiedAndroidName: '$_package.${providerFor(size)}');
      }
    } catch (e) {
      debugPrint('Hatch: home-screen sync failed: $e');
    } finally {
      _busy = false;
      if (_again) {
        _again = false;
        unawaited(syncNow());
      }
    }
  }

  Widget _snapshot(WidgetSpec w) => MediaQuery(
        data: const MediaQueryData(),
        child: HatchWidgetView(
          spec: w,
          live: false,
          shadow: false,
          showSeconds: false,
          // Keys draw in ink; taps on the launcher open the editor instead.
          onBump: (_) {},
          onToggleDay: (_) {},
        ),
      );

  /// Asks the launcher to add [w] to the home screen (Android 8+).
  Future<PinResult> pin(WidgetSpec w) async {
    if (!supported) return PinResult.unsupported;
    try {
      final ok = await HomeWidget.isRequestPinWidgetSupported() ?? false;
      if (!ok) return PinResult.unsupported;
      await syncNow();
      // The next new instance of this size will show this widget.
      await HomeWidget.saveWidgetData<String>('pending_${w.size.name}', w.id);
      await HomeWidget.requestPinWidget(qualifiedAndroidName: '$_package.${providerFor(w.size)}');
      return PinResult.requested;
    } catch (e) {
      debugPrint('Hatch: pin request failed: $e');
      return PinResult.failed;
    }
  }

  /// Widget id from a launcher tap: hatch://open?id=w3
  static String? specIdFrom(Uri? uri) => uri?.queryParameters['id'];

  static Future<Uri?> initialLaunch() async {
    if (!supported) return null;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (_) {
      return null;
    }
  }

  static Stream<Uri?> get taps => supported ? HomeWidget.widgetClicked : const Stream.empty();
}

/// Makes the sync reachable from screens.
class HomeScreenSyncScope extends InheritedWidget {
  const HomeScreenSyncScope({super.key, required this.sync, required super.child});
  final HomeScreenSync sync;

  static HomeScreenSync? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HomeScreenSyncScope>()?.sync;

  @override
  bool updateShouldNotify(HomeScreenSyncScope old) => old.sync != sync;
}
