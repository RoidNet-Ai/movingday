import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/ads/ad_flow.dart';
import 'core/ads/banner_ad_bar.dart';
import 'core/theme.dart';
import 'data/store.dart';
import 'ui/extra_page.dart';
import 'ui/intro.dart';
import 'ui/library_page.dart';
import 'ui/records_page.dart';
import 'ui/settings_page.dart';
import 'ui/signature_page.dart';
import 'ui/tools_page.dart';
import 'ui/widgets.dart';

/// The controller is reachable from every screen and rebuilds its subtree
/// when a record, a setting or a checklist answer changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.notifier!;
  }
}

class RoidApp extends StatefulWidget {
  const RoidApp({super.key, required this.controller, this.showIntro = false});
  final AppController controller;
  final bool showIntro;

  @override
  State<RoidApp> createState() => _RoidAppState();
}

class _RoidAppState extends State<RoidApp> with WidgetsBindingObserver {
  bool _resumed = true;
  late bool _intro = widget.showIntro;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (resumed != _resumed) setState(() => _resumed = resumed);
    // Coming back to the app is the one moment the app-open placement is
    // allowed. AdFlow caps it, so flipping between apps does not become a
    // stream of ads.
    if (resumed && !_wasResumed) unawaited(AdFlow.onResume());
    _wasResumed = resumed;
  }

  bool _wasResumed = true;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final language = controller.language;
          final chosen = language == 'system' ? null : Locale(language);
          final arabic = language == 'ar';
          return TickerMode(
            enabled: _resumed,
            child: MaterialApp(
              title: controller.spec.nameEn,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(controller.spec, Brightness.light, arabic: arabic),
              darkTheme: AppTheme.build(controller.spec, Brightness.dark, arabic: arabic),
              locale: chosen,
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              // Above the Navigator, so no screen that can show example
              // figures can be reached without the marker on it.
              builder: (context, child) {
                final c = AppScope.of(context);
                // The direction is set here, once, rather than left to the
                // locale: a page that inherits its direction from the widget
                // above it and a page that does not are two pages that disagree,
                // and a review of the store set found exactly that - one Arabic
                // screen running right to left and the next one running left to
                // right with its rows in the wrong order.
                return Directionality(
                  textDirection:
                      c.arabic ? TextDirection.rtl : TextDirection.ltr,
                  child: ColoredBox(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: Column(
                      children: [
                        if (c.exampleActive)
                          SafeArea(bottom: false, child: const ExampleNotice()),
                        Expanded(child: child ?? const SizedBox.shrink()),
                      ],
                    ),
                  ),
                );
              },
              home: _intro
                  ? IntroPages(
                      onDone: () {
                        setState(() => _intro = false);
                        unawaited(_rememberIntroSeen());
                      },
                    )
                  : const RootShell(),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _rememberIntroSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('intro_seen', true);
}

/// The home tab, reachable from anywhere. The discount screen closes onto home
/// rather than onto whatever tab the person happened to be on, and this is the
/// one hook that lets a sheet ask the shell to move without the sheet owning a
/// navigator of its own.
class ShellHome {
  ShellHome._();

  static void Function()? _go;

  static void request() => _go?.call();
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

/// The widest the app's content ever gets. A tablet screen past this is
/// margin, not more app: the column keeps the phone's proportions and centres.
const double _contentMaxWidth = 720;

class _RootShellState extends State<RootShell> {
  int _index = 0;
  DateTime? _lastBack;

  /// How long the second back press has to arrive for it to count as "again".
  static const Duration backWindow = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    ShellHome._go = _goHome;
  }

  @override
  void dispose() {
    if (ShellHome._go == _goHome) ShellHome._go = null;
    super.dispose();
  }

  void _goHome() {
    if (!mounted) return;
    if (_index != 0) setState(() => _index = 0);
  }

  /// The Android back button, in one place.
  ///
  /// On a tab that is not home, back returns to home and the app stays open. On
  /// home, the first press says what a second press will do and the app stays
  /// open; a second press inside [backWindow] leaves. Pages pushed on top of
  /// the shell are their own routes, so back inside one of them pops one step
  /// and never reaches this handler.
  void _onBack(bool didPop, Object? result) {
    if (didPop) return;
    if (_index != 0) {
      _goHome();
      return;
    }
    final now = clock.now();
    final last = _lastBack;
    if (last != null && now.difference(last) < backWindow) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    final c = AppScope.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(c.strings.t('backToExit')),
          duration: backWindow,
        ),
      );
  }

  static const Map<String, Widget> _pages = {
    'records': RecordsPage(),
    'library': LibraryPage(),
    'tools': ToolsPage(),
    'settings': SettingsPage(),
    'signature': SignaturePage(),
    'extra': ExtraPage(),
  };

  static IconData _icon(String id, String signatureIcon, bool selected) {
    switch (id) {
      case 'home':
        return selected ? Icons.space_dashboard : Icons.space_dashboard_outlined;
      case 'records':
        return selected ? Icons.list_alt : Icons.list_alt_outlined;
      case 'library':
        return selected ? Icons.menu_book : Icons.menu_book_outlined;
      case 'tools':
        return selected ? Icons.calculate : Icons.calculate_outlined;
      case 'settings':
        return selected ? Icons.tune : Icons.tune_outlined;
      case 'extra':
        return selected ? Icons.insights : Icons.insights_outlined;
      default:
        switch (signatureIcon) {
          case 'grid':
            return selected ? Icons.grid_on : Icons.grid_on_outlined;
          case 'timeline':
            return selected ? Icons.timeline : Icons.timeline_outlined;
          case 'chart':
            return selected ? Icons.show_chart : Icons.show_chart_outlined;
          case 'calendar':
            return selected ? Icons.calendar_month : Icons.calendar_month_outlined;
          case 'map':
            return selected ? Icons.map : Icons.map_outlined;
          case 'sheet':
            return selected ? Icons.description : Icons.description_outlined;
          case 'envelope':
            return selected ? Icons.account_balance_wallet : Icons.account_balance_wallet_outlined;
          case 'wall':
            return selected ? Icons.view_module : Icons.view_module_outlined;
          case 'pipeline':
            return selected ? Icons.account_tree : Icons.account_tree_outlined;
          default:
            return selected ? Icons.star : Icons.star_outline;
        }
    }
  }

  /// How far the bar's own type has to shrink for every label to sit inside one
  /// slot on one line. 1.0 means every label already fits.
  ///
  /// This is the guard, not a font size: a label that is too long for its slot
  /// is a layout defect that shows at the narrowest width the app still ships,
  /// and it shows in whichever language has the longest word for a tab.
  static double _navFitScale(
      BuildContext context, List<String> labels, int slots) {
    if (labels.isEmpty || slots <= 0) return 1;
    final theme = Theme.of(context);
    final style = theme.navigationBarTheme.labelTextStyle
            ?.resolve(const <WidgetState>{}) ??
        theme.textTheme.labelMedium;
    final screen = MediaQuery.sizeOf(context).width;
    final width = screen < _contentMaxWidth ? screen : _contentMaxWidth;
    // The bar leaves a gap between slots; 0.88 of an even share is what a label
    // can use without touching its neighbour.
    final slot = width / slots * 0.88;
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    var scale = 1.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final drawn = painter.width;
      if (drawn > slot && drawn > 0) {
        final need = slot / drawn;
        if (need < scale) scale = need;
      }
    }
    return scale;
  }

  static String _label(String id, dynamic s) {
    switch (id) {
      case 'home':
        return s.t('tabHome');
      case 'records':
        return s.t('tabRecords');
      case 'library':
        return s.t('tabLibrary');
      case 'tools':
        return s.t('tabTools');
      case 'settings':
        return s.t('tabSettings');
      case 'extra':
        return s.t('tabExtra');
      default:
        return s.t('tabSignature');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final nav = c.spec.nav.isEmpty
        ? const ['signature', 'records', 'library', 'tools', 'settings']
        : c.spec.nav;
    if (_index >= nav.length) _index = 0;
    // Tab labels are the one place a raised text scale has nowhere to go: five
    // destinations share 320 dp, and a label that cannot wrap pushes the row
    // past the screen edge. The bar keeps its own readable size and the rest of
    // the app follows the system scale untouched.
    // A label wider than its slot is text drawn past the edge of the screen.
    // At 360 dp the Arabic wall tab was exactly that, and a store frame was the
    // only place it showed. The bar measures its own labels and shrinks its own
    // type until each one sits inside its slot on one line, so a long label in
    // any language shrinks instead of running off the card.
    final labels = [for (final id in nav) _label(id, s)];
    final fit = _navFitScale(context, labels, nav.length);
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: fit < 1.15 ? fit : 1.15);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onBack,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          // A tablet is not a wide phone. Past this width the content stops
          // growing and centres, so the tiles and the type keep their phone
          // scale instead of spreading into a thin strip across a sheet of
          // paper. On a phone the limit is never reached and nothing changes.
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
              child: Column(
                children: [
                  Expanded(
                    child: IndexedStack(
                      index: _index,
                      children: [
                        for (final id in nav)
                          _pages[id] ?? _pages[nav.first] ?? const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The banner lives above the bar, so it is one strip at the bottom
            // of every tab rather than a block that pushes content around per
            // page. It draws nothing at all when it has no fill.
            const BannerAdBar(),
            MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: scaler),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                  child: NavigationBar(
                    selectedIndex: _index,
                onDestinationSelected: (i) {
                  if (i == _index) return;
                  setState(() => _index = i);
                  // A tab change is the app's most natural break: the person
                  // finished one job and started another.
                  unawaited(AdFlow.atBreak());
                },
                destinations: [
                  for (final id in nav)
                    NavigationDestination(
                      icon: Icon(_icon(id, c.spec.signatureIcon, false)),
                      selectedIcon: Icon(_icon(id, c.spec.signatureIcon, true)),
                      label: _label(id, s),
                      tooltip: _label(id, s),
                    ),
                  ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
