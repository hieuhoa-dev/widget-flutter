import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/widget_store.dart';
import 'screens/cover_screen.dart';
import 'screens/editor_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/screen_preview_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/studio_screen.dart';
import 'services/home_screen_sync.dart';
import 'theme/hatch_tokens.dart';
import 'ui/hatch_components.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: HatchColors.paper,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(MyApp(store: WidgetStore()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.store});
  final WidgetStore store;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();
  late final HomeScreenSync _sync = HomeScreenSync(widget.store);
  StreamSubscription<Uri?>? _taps;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _boot();
  }

  Future<void> _boot() async {
    await _sync.start();
    _taps = HomeScreenSync.taps.listen(_openFromLauncher);
    _openFromLauncher(await HomeScreenSync.initialLaunch());
  }

  /// A tap on a home-screen widget opens that widget's editor.
  void _openFromLauncher(Uri? uri) {
    if (uri == null) return;
    final store = widget.store;
    if (!store.seenCover) store.markCoverSeen();
    final id = HomeScreenSync.specIdFrom(uri);
    final spec = id == null ? null : store.byId(id);
    if (spec == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = _navigator.currentState;
      if (nav == null) return;
      nav.popUntil((r) => r.isFirst);
      nav.push(editorRoute(spec));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh snapshots (clock, countdown) when the app comes and goes.
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) {
      _sync.syncNow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _taps?.cancel();
    _sync.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreenSyncScope(
      sync: _sync,
      child: WidgetStoreScope(
        store: widget.store,
        child: MaterialApp(
          navigatorKey: _navigator,
          title: 'Hatch',
          debugShowCheckedModeBanner: false,
          theme: HatchTheme.light(),
          builder: (context, child) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: HatchSize.contentMaxWidth),
              child: child,
            ),
          ),
          home: const _Root(),
        ),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();
  @override
  Widget build(BuildContext context) {
    final store = WidgetStoreScope.of(context);
    return AnimatedSwitcher(
      duration: HatchMotion.settle,
      child: store.seenCover ? const HomeShell() : CoverScreen(onStart: store.markCoverSeen),
    );
  }
}

/// Four top-level sections under the Butter Hatch tab bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _items = [
    TabItem(Icons.auto_awesome_mosaic_outlined, Icons.auto_awesome_mosaic, 'Studio'),
    TabItem(Icons.collections_bookmark_outlined, Icons.collections_bookmark, 'Gallery'),
    TabItem(Icons.smartphone_outlined, Icons.smartphone, 'Screen'),
    TabItem(Icons.tune_outlined, Icons.tune, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _tab, children: [
          StudioScreen(onOpenGallery: () => setState(() => _tab = 1)),
          const GalleryScreen(),
          ScreenPreviewScreen(onOpenStudio: () => setState(() => _tab = 0)),
          const SettingsScreen(),
        ]),
      ),
      bottomNavigationBar: HatchTabBar(items: _items, index: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}
