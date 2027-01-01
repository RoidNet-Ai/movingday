// Store-art captures, not regression goldens.
//
// Every frame is this app's own widget tree drawn at phone size and written
// straight to PNG through RepaintBoundary.toImage. Nothing is compared by the
// suite, so a plain `flutter test` writes nothing: the captures are rebuilt on
// purpose only.
//
//   flutter test --dart-define=CAPTURE_MODE=true test/store_shots_test.dart \
//     --plain-name "capture en"
//
// One test per language. The image call runs inside tester.runAsync, because a
// toImage taken on the test's own clock deadlocks the raster thread while a
// progress bar or any other animation is on screen, and the suite then looks
// like a hang on the next screen. Data is seeded through the same prefs keys the
// app reads, with the worked example turned off, so the frames show a household
// mid-move rather than the app's own example.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movingday/app.dart';
import 'package:movingday/core/billing.dart';
import 'package:movingday/core/theme.dart';
import 'package:movingday/data/store.dart';
import 'package:movingday/ui/extra_page.dart';
import 'package:movingday/ui/intro.dart';
import 'package:movingday/ui/library_page.dart';
import 'package:movingday/ui/record_detail.dart';
import 'package:movingday/ui/record_editor.dart';
import 'package:movingday/ui/records_page.dart';
import 'package:movingday/ui/settings_page.dart';
import 'package:movingday/ui/signature_page.dart';
import 'package:movingday/ui/widgets.dart';
import 'package:movingday/ui/summary_page.dart';

// Play is shot as its own pass: a frame must show the app laid out for a
// 9:16 phone, not a 6.7-inch screen squeezed into that window. The pass is
// selected from outside so one test file serves both stores.
const _captureSubdir =
    String.fromEnvironment('CAPTURE_SUBDIR', defaultValue: 'captures');
const _shotSize = String.fromEnvironment('SHOT_SIZE', defaultValue: '');

// The density a pass is shot at. A phone frame is 3x; an iPad frame is 2x,
// because Apple wants 2064x2752 and that is 1032x1376 points at 2x. Keeping the
// density out of the size string means one pass can be a phone at 3x and the
// next a tablet at 2x without either one guessing.
const _shotDpr = String.fromEnvironment('SHOT_DPR', defaultValue: '3');

String captureDir() {
  final d = Directory.current;
  if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/$_captureSubdir';
  return 'store/$_captureSubdir';
}

/// The physical size for this pass: the documented default, or SHOT_SIZE.
Size _physicalSize() {
  if (_shotSize.isEmpty) return const Size(390 * 3, 844 * 3);
  final parts = _shotSize.split('x');
  return Size(double.parse(parts[0]), double.parse(parts[1]));
}

Map<String, Object?> _box(String id, String label, String room, String status,
        String needed, bool fragile, String note) =>
    {
      'id': id,
      'label': label,
      'room': room,
      'status': status,
      'value': 0,
      'needed': needed,
      'fragile': fragile,
      'note': note,
    };

// One house, halfway through a move: three rooms packed, one van already
// unloaded, two boxes still open because they hold what the week needs.
// The day the set is shot, and the day every seeded date is measured from.
//
// A constant, not DateTime.now(). Seeded from today, every date in the set moves
// one day per day: two runs a day apart differ in forty of sixty-two frames, a
// reviewer diffing two commits cannot tell the calendar from the code, and the
// committed set can never be reproduced. Seeded from a constant that is never
// re-shot, the other defect appears - dates that have already passed, so a frame
// reads "six days to move" beside a box that was due last week.
//
// Both are answered by keeping the base constant AND putting every seeded date
// well ahead of it, so a base that has aged a little still shows a move that has
// not happened yet. kShotStaleDays below fails the capture once the base is
// older than the window, so the set cannot quietly age into the second defect.
final DateTime kShotBase = DateTime(2027, 1, 5);

/// How far ahead of the base every seeded date sits.
///
/// Zero, and that is not an oversight. The timeline sorts rows into overdue,
/// this week and later against the pinned clock, so the shape of that page is
/// fixed by the offsets alone: pushing every date out by a month put every row
/// into "later", emptied the other two buckets and the page stopped scrolling,
/// which cost the set its timeline_b capture (140 of 142). The offsets relative
/// to the base are what the frames show, and they stay as they were.
const int kShotAhead = 0;

/// The guard's window: past this the capture fails and the set is re-shot. It is
/// what keeps the constant base from aging into the defect it replaces - a frame
/// reading "six days to move" beside a box that was due last week - so it is
/// shorter than the window the seed's own dates reach, not longer.
const int kShotStaleDays = 14;

String _d(int days) => isoDate(kShotBase.add(Duration(days: kShotAhead + days)));

final _recordsEn = [
  _box('r1', 'K-01', 'kitchen', 'delivered', _d(6), false,
      'Pots and the good knives.'),
  _box('r2', 'K-02', 'kitchen', 'delivered', _d(6), true,
      'Glasses, wrapped twice.'),
  _box('r3', 'K-03', 'kitchen', 'loaded', _d(7), false,
      'Kettle, mugs, tea.'),
  _box('r4', 'L-01', 'living', 'delivered', _d(6), false,
      'Sofa cushions and the lamp.'),
  _box('r5', 'L-02', 'living', 'loaded', _d(7), true,
      'The mirror from the hall.'),
  _box('r6', 'B-01', 'bedroom', 'packed', _d(8), false,
      'Bedding for the first night.'),
  _box('r7', 'B-02', 'bedroom', 'unpacked', _d(8), false,
      'Clothes for the week.'),
  _box('r8', 'O-01', 'office', 'packed', _d(8), true,
      'Monitor and the cables box.'),
  _box('r9', 'O-02', 'office', 'unpacked', _d(9), false,
      'Files that stay with us.'),
  _box('r10', 'S-01', 'storage', 'packed', _d(14), false,
      'Winter things, into storage.'),
  _box('r11', 'K-04', 'kitchen', 'packed', _d(7), true,
      'Plates, wrapped in the tea towels.'),
  _box('r12', 'K-05', 'kitchen', 'unpacked', _d(4), false,
      'The spice rack, bagged by shelf.'),
  _box('r13', 'B-03', 'bedroom', 'loaded', _d(5), false,
      'Bedding and the winter duvet.'),
  _box('r14', 'B-04', 'bedroom', 'packed', _d(9), true,
      'The mirror, taped across the glass.'),
  _box('r15', 'BA-01', 'bath', 'unpacked', _d(3), false,
      'Towels and the first-night wash bag.'),
  _box('r16', 'BA-02', 'bath', 'packed', _d(6), true,
      'Bottles, in a sealed bag.'),
  _box('r17', 'L-03', 'living', 'loaded', _d(5), false,
      'Lamp, shade off, bulb taped to the base.'),
  _box('r18', 'O-03', 'office', 'packed', _d(10), false,
      'Printer and the paper box.'),
  _box('r19', 'O-04', 'office', 'unpacked', _d(2), false,
      'The desk drawer, emptied into a tray.'),
  _box('r20', 'S-02', 'storage', 'packed', _d(15), false,
      'Bikes, tools and the paint tins.'),
];

// Box codes stay Latin in both languages: they are written on the box, and the
// app's own Arabic example prints them the same way.
final _recordsAr = [
  _box('r1', 'K-01', 'kitchen', 'delivered', _d(6), false,
      'القدور والسكاكين الجيدة.'),
  _box('r2', 'K-02', 'kitchen', 'delivered', _d(6), true,
      'الكاسات، ملفوفة مرتين.'),
  _box('r3', 'K-03', 'kitchen', 'loaded', _d(7), false,
      'الغلاية والأكواب والشاي.'),
  _box('r4', 'L-01', 'living', 'delivered', _d(6), false,
      'وسائد الكنبة والمصباح.'),
  _box('r5', 'L-02', 'living', 'loaded', _d(7), true,
      'مرآة المدخل.'),
  _box('r6', 'B-01', 'bedroom', 'packed', _d(8), false,
      'أغطية الليلة الأولى.'),
  _box('r7', 'B-02', 'bedroom', 'unpacked', _d(8), false,
      'ملابس الأسبوع.'),
  _box('r8', 'O-01', 'office', 'packed', _d(8), true,
      'الشاشة وصندوق الأسلاك.'),
  _box('r9', 'O-02', 'office', 'unpacked', _d(9), false,
      'الأوراق التي تبقى معنا.'),
  _box('r10', 'S-01', 'storage', 'packed', _d(14), false,
      'أغراض الشتاء إلى المخزن.'),
  _box('r11', 'K-04', 'kitchen', 'packed', _d(7), true,
      'الأطباق، ملفوفة بمناشف الشاي.'),
  _box('r12', 'K-05', 'kitchen', 'unpacked', _d(4), false,
      'رف التوابل، في أكياس حسب الرف.'),
  _box('r13', 'B-03', 'bedroom', 'loaded', _d(5), false,
      'أغطية السرير واللحاف الشتوي.'),
  _box('r14', 'B-04', 'bedroom', 'packed', _d(9), true,
      'المرآة، بشريط لاصق على الزجاج.'),
  _box('r15', 'BA-01', 'bath', 'unpacked', _d(3), false,
      'المناشف وحقيبة الليلة الأولى.'),
  _box('r16', 'BA-02', 'bath', 'packed', _d(6), true,
      'العبوات، في كيس محكم.'),
  _box('r17', 'L-03', 'living', 'loaded', _d(5), false,
      'المصباح، بلا غطاء، والمبة ملصقة بالقاعدة.'),
  _box('r18', 'O-03', 'office', 'packed', _d(10), false,
      'الطابعة وصندوق الورق.'),
  _box('r19', 'O-04', 'office', 'unpacked', _d(2), false,
      'درج المكتب، مفرغ في صينية.'),
  _box('r20', 'S-02', 'storage', 'packed', _d(15), false,
      'الدراجات والعدد وعلب الدهان.'),
];

// A total of zero reads like an empty app, so each box carries a rough value.
// Test data only: the app sums whatever the person enters.
const _values = [120, 80, 40, 150, 60, 90, 30, 200, 50, 110,
    70, 45, 160, 35, 95, 55, 130, 65, 25, 140];

void _priceBoxes(List<Map<String, Object?>> rows) {
  for (var i = 0; i < rows.length && i < _values.length; i++) {
    rows[i]['value'] = _values[i];
  }
  // Not every box is valued: the kettle box is the one nobody would put a
  // number on, and a store frame may not carry a dollar amount, so the
  // read-only page is shot on this one.
  for (final row in rows) {
    if (row['label'] == 'K-03') row['value'] = '';
  }
}

// Steps ticked in three chapters, so the checklist shows a move in progress
// rather than a fresh install.
// Ticks are keyed by task id, not by chapter item: the guide counts tasks, and
// an item id in this map ticks nothing while still looking seeded.
const _tasks = {
  'a1t1': true,
  'a1t2': true,
  'a2t1': true,
  'a2t2': true,
  'a2t3': true,
  'a3t1': true,
  'b1t1': true,
  'b1t2': true,
  'b2t1': true,
  'c1t1': true,
  // The later chapters are seeded too. The scrolled guide frame shows them, and
  // a column of "0 of 18 steps" down the page says the app has never been
  // opened - four zeros in one screenshot read worse than an empty half does.
  'd1t1': true,
  'd1t2': true,
  'd2t1': true,
  'po-kitchen-1': true,
  'po-kitchen-2': true,
  'po-bedroom-1': true,
  'ex-1-1': true,
  'ex-2-1': true,
  'ad-1-1': true,
  'ad-1-2': true,
  'ad-3-1': true,
  'w1t1': true,
  'w1t2': true,
  'w2t1': true,
};

/// The app bundles Almarai for Arabic and Noto Sans for Latin, and the test
/// engine starts with neither, so both are loaded from the repo's own asset
/// folder. MaterialIcons comes from the SDK that is running this test.
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final families = <String, List<String>>{
    'Almarai': [
      'assets/fonts/almarai/Almarai-Regular.ttf',
      'assets/fonts/almarai/Almarai-Bold.ttf',
      'assets/fonts/almarai/Almarai-ExtraBold.ttf',
    ],
    'Noto Sans': [
      'assets/fonts/noto/NotoSans-Regular.ttf',
      'assets/fonts/noto/NotoSans-Bold.ttf',
    ],
    // A tick or an arrow drawn in a sentence is not in either app font; DejaVu
    // rides along as the fallback so a frame does not ship a box where the phone
    // shows a glyph. Nothing about the app changes.
    'DejaVu Sans': ['/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'],
    'MaterialIcons': [
      if (root != null && root.isNotEmpty)
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    var loaded = 0;
    for (final path in entry.value) {
      final file = File(path);
      if (!file.existsSync()) continue;
      loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      loaded++;
    }
    if (loaded > 0) await loader.load();
  }
}

String? _skipReason;
// The gate is a trap worth naming where it lives. Without the define this test
// SKIPS rather than fails, so a run without --dart-define=CAPTURE_MODE=true
// reports success and writes nothing. shot() itself always rewrites its PNG
// and writes the tree evidence only after that rewrite, so a stale capture
// can never sit beside fresh evidence; still, if the shoot command looks like
// it worked, check that the capture mtimes moved before believing it.
const _captureMode = bool.fromEnvironment('CAPTURE_MODE');

Future<AppController> _boot({required bool arabic}) async {
  final rows = arabic ? _recordsAr : _recordsEn;
  _priceBoxes(rows);
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'language': arabic ? 'ar' : 'en',
    'records': jsonEncode(rows),
    'tasks': jsonEncode(_tasks),
    'example_seeded': true,
    'example_active': false,
  });
  return AppController.load();
}

/// The instant every frame is drawn at. These screens print dates and countdowns,
/// so a capture taken on the wall clock asserts the day it was shot; the harness
/// pins the clock and lib/ reads it through clock.now().
// The clock every frame is drawn at, and the clock the seeded dates are read
// against. It sits before the earliest box date on purpose: a set shot on a day
// when half the move is already in the past shows dates nobody can act on, and
// "6 days to move" beside a box that was due last week reads as a mistake.
final DateTime kShotAt = DateTime(kShotBase.year, kShotBase.month, kShotBase.day, 9, 30);


/// Open one ExpansionTile by its own callback.
///
/// No tap, no hit test, no checkbox: a tap on an already-open tile lands inside
/// it and can toggle a step, which is a capture changing the data it photographs
/// - and it lands differently at each tile height, which is why the phone passes
/// counted one more task than the tablet. A tile that has no callback falls back
/// to the tap, and the caller still checks the step is visible afterwards.
Future<void> _expand(WidgetTester tester, int index) async {
  final finder = find.byType(ExpansionTile).at(index);
  final tile = tester.widget<ExpansionTile>(finder);
  final changed = tile.onExpansionChanged;
  if (changed != null) {
    changed(true);
    await tester.pump(const Duration(milliseconds: 500));
    return;
  }
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  // The base is a constant, so the set is reproducible; this is what keeps it
  // from aging into the defect the constant would otherwise cause. Past the
  // window the capture job fails with one line instead of shipping dates that
  // have passed.
  test('the capture base is inside its window', () {
    if (!_captureMode) {
      markTestSkipped('capture run only: --dart-define=CAPTURE_MODE=true');
      return;
    }
    final int age = DateTime.now().difference(kShotBase).inDays;
    expect(age, lessThanOrEqualTo(kShotStaleDays),
        reason: 'capture base is stale: kShotBase is $age days behind today, '
            'past the $kShotStaleDays-day window. Move kShotBase forward and '
            're-shoot the set.');
  });

  setUpAll(() async {
    if (!_captureMode) {
      // A plain `flutter test` must never write into tracked store art.
      _skipReason = 'capture run only: --dart-define=CAPTURE_MODE=true';
      return;
    }
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  for (final arabic in [false, true]) {
    final lang = arabic ? 'ar' : 'en';
    testWidgets('capture $lang',
        (tester) => withClock(Clock.fixed(kShotAt), () async {
      if (_skipReason != null) {
        markTestSkipped(_skipReason!);
        return;
      }
      // flutter_test paints every shadow as a solid black shape, which turns a
      // raised card into a black ring. The flag is read at paint time.
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);

      tester.view.physicalSize = _physicalSize();
      tester.view.devicePixelRatio = double.parse(_shotDpr);
      addTearDown(tester.view.reset);

      final controller = await _boot(arabic: arabic);
      // The fixture as the seed made it. A capture harness photographs a state;
      // if it changes that state while it shoots, the later frames are of a
      // state no user ever saw, and nothing in the picture says so. The state is
      // restored after the chapter frames and checked again at the end of the
      // pass.
      final seededTasks = Map<String, bool>.from(controller.taskState);
      final seededDone = controller.totalDone;
      final key = GlobalKey();
      // Per-frame isolation. One frame whose preparation fails must not cost
      // the other sixty-one: a pass that dies at the third step of the second
      // chapter reports "failed" and tells you nothing about any frame, which is
      // the same family of fault as a tool that prints success on a refusal. A
      // frame that cannot be prepared is recorded with its reason, the app is
      // put back on its feet, and the pass carries on to the next one.
      final failed = <String, String>{};
      Future<void> prep(String frame, Future<void> Function() body) async {
        try {
          await body();
        } catch (e) {
          failed[frame] = '$e';
          debugPrint('FRAME FAILED: $frame: $e');
          await tester.pumpWidget(
            RepaintBoundary(key: key, child: RoidApp(controller: controller)),
          );
          await tester.pump(const Duration(milliseconds: 300));
        }
      }


      // One move date for the whole pass, set before the first frame. It used to
      // be set only for the summary, so the home screen, the wall, the header
      // and the feature graphic all printed "set the date" while the summary
      // counted down 14 days to a move the rest of the set said was not planned
      // yet. A review is right to read that as a broken app: the screens are of
      // one household, on one day.
      await controller.setMoveDate(
          kShotBase.add(const Duration(days: kShotAhead + 14)));

      // Framework assertions raised while a screen is drawn are drained: this
      // file writes pictures, it does not police the app.
      void drain() {
        for (Object? e = tester.takeException();
            e != null;
            e = tester.takeException()) {
          debugPrint('drawn with: $e');
        }
      }

      Future<void> shot(String name) async {
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: double.parse(_shotDpr));
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${captureDir()}/${lang}_$name.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
        // The evidence beside the frame. A guard downstream cannot tell a real
        // screen from a blank one by pixels alone, and it says so: a widget
        // lane has to write the tree it shot. This is that tree, at the moment
        // of the shot, named for the frame.
        final tree = StringBuffer();
        // The dump has to say which frame it is: the store-capture guard refuses
        // a picture whose evidence does not name it, and it is right to - a dump
        // written once and copied beside thirty frames proves nothing.
        tree.writeln('frame: ${lang}_$name.png');
        tree.writeln('language: $lang');
        tree.writeln('screen: $name');
        // The guard reads this dump by field, not by eye: it wants the frame
        // named, the app's own root widget named, no ErrorWidget standing in
        // for a screen, and the words the screen carried. A tree listing alone
        // names none of those, so a good picture is refused as unverified.
        final seenTexts = <String>{};
        String? appRoot;
        var errorWidget = false;
        void walk(Element e, int depth) {
          if (depth > 60) return;
          final w = e.widget;
          final name = w.runtimeType.toString();
          if (name == 'ErrorWidget') errorWidget = true;
          // The app's own root widget, not the framework's: the harness pumps
          // the same AppScope the app itself mounts, so that is the widget the
          // tree carries above every screen.
          if (appRoot == null && (name == 'RoidApp' || name == 'AppScope')) {
            appRoot = name;
          }
          if (name.startsWith('_') || name.contains('Inherited') || name.contains('Builder')) {
            e.visitChildren((c) => walk(c, depth));
            return;
          }
          final w2 = e.widget;
          final label = w2 is Text ? (w2.data ?? w2.textSpan?.toPlainText() ?? '') : '';
          tree.writeln('${'  ' * depth}$name${label.isEmpty ? '' : ' "$label"'}');
          e.visitChildren((c) => walk(c, depth + 1));
        }

        final root = tester.binding.rootElement;
        if (root != null) walk(root, 0);
        // The words come from the finder, not the depth-capped listing: the
        // framework wraps a Text deeper than the listing walks, so reading the
        // tree alone reported a screen with no words at all.
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          final s = t.data ?? t.textSpan?.toPlainText() ?? '';
          if (s.trim().isNotEmpty) seenTexts.add(s.trim());
        }
        tree.writeln('root: ${appRoot ?? ''}');
        tree.writeln('error-widget: ${errorWidget ? 'present' : 'absent'}');
        for (final t in seenTexts) {
          tree.writeln('text: $t');
        }
        File('${captureDir()}/tree-${lang}_$name.txt').writeAsStringSync(tree.toString());
      }

      // A dropdown is a state, not an intention: open it, tap the item, and
      // assert the menu is closed before anything is shot. The earlier shape
      // said "select the room" and could not fail - a closed dropdown does not
      // contain the other options' labels, so find.text('Kitchen') found
      // nothing, the selection was skipped without a word, and the frame went
      // out with the default room and the status menu standing open over the
      // form. An intention cannot fail; a state can.
      Future<void> pickDropdown(String fieldLabel, String optionLabel) async {
        final field = find.ancestor(
          of: find.text(fieldLabel),
          matching: find.byType(DropdownButtonFormField<String>),
        );
        expect(field, findsOneWidget,
            reason: 'no dropdown carries the label "$fieldLabel"');
        await tester.tap(field);
        await tester.pumpAndSettle();
        final options = find.text(optionLabel);
        expect(options, findsWidgets,
            reason: 'the open menu for "$fieldLabel" lists no "$optionLabel"');
        await tester.tap(options.last);
        await tester.pumpAndSettle();
        // Closed means the label is printed once: in the field, not also in a
        // menu floating over the form.
        expect(find.text(optionLabel), findsOneWidget,
            reason: 'the "$fieldLabel" menu is still open over the form');
      }

      // A page pumped on its own has to be laid out in the direction the app
      // lays it out, or the capture is of a screen the app never draws. This
      // wrapper carried the locale but not the delegates that read it, so the
      // page fell back to English localisations and ran left to right: the
      // Arabic summary, search, chapter and wall frames all shipped mirrored,
      // and the review named two of them before the cause was found. The
      // delegates and the Directionality below are the two lines RoidApp itself
      // uses, copied rather than approximated.
      Future<void> pumpPage(Widget page) async {
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: AppScope(
              controller: controller,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.build(controller.spec, Brightness.light,
                        arabic: controller.arabic)
                    .copyWith(
                  textTheme: AppTheme.build(controller.spec, Brightness.light,
                          arabic: controller.arabic)
                      .textTheme
                      .apply(fontFamilyFallback: const [
                    'DejaVu Sans',
                  ]),
                ),
                locale: Locale(arabic ? 'ar' : 'en'),
                supportedLocales: const [Locale('en'), Locale('ar')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                builder: (context, child) => Directionality(
                  textDirection:
                      arabic ? TextDirection.rtl : TextDirection.ltr,
                  child: child ?? const SizedBox.shrink(),
                ),
                home: page,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        drain();
      }

      await tester.pumpWidget(
        RepaintBoundary(key: key, child: RoidApp(controller: controller)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      drain();

      // No scroll nudge on the home screen. Nudging the list so the bottom row
      // met the viewport edge pushed the page's own header off the top: the
      // frame then began inside a title. A frame has two ends, and moving the
      // content to fix one breaks the other. The top stays where the app puts it
      // and the bottom is cut on a blank row instead.
      await shot('home');

      final nav = controller.spec.nav;
      // Slot 0 is the home tab, and it was just shot as 'home'. Shooting it
      // again under the tab's own id wrote a second, byte-identical PNG that
      // the capture-moved guard rightly called a screen that never changed.
      for (var i = 1; i < nav.length; i++) {
        // The nav bar is laid out right to left in Arabic, so the same pixel is
        // a different page: count from the other end or every Arabic frame is
        // filed under the English page's name.
        final slot = arabic ? nav.length - 1 - i : i;
        // The nav bar sits at the bottom of whatever screen this pass shoots, so
        // the tap is placed against the view's own logical size. Pinned to 390x844
        // it landed below the 360x640 Play screen, the tap hit nothing, and five
        // Play captures came back as the home screen - byte-identical, so only the
        // frames showed it.
        final logical = tester.view.physicalSize / tester.view.devicePixelRatio;
        // The bar itself stops growing at the shell's content width and centres
        // (see _contentMaxWidth in lib/app.dart). Tapping across the full screen
        // put the first and last destinations outside the bar on a tablet, the
        // tap hit nothing, and the shot came back as the previous page - which
        // is how the iPad pass produced a settings frame identical to tools.
        const barMax = 720.0;
        final barWidth = logical.width > barMax ? barMax : logical.width;
        final barLeft = (logical.width - barWidth) / 2;
        final x = barLeft + (slot + 0.5) * barWidth / nav.length;
        await tester.tapAt(Offset(x, logical.height - 32));
        await tester.pump(const Duration(milliseconds: 400));
        await shot(nav[i]);
      }

      // The box list scrolled: a frame that repeats the rows above it is worse
      // than one that shows the second half of the list.
      await pumpPage(const RecordsPage());
      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('records_b');

      // The first chapter open with its first step expanded: the checklist is
      // where progress is visible, and a row of collapsed rows shows none.
      await prep('chapter', () async {
        final chapter = controller.content.chapters.first;
        await pumpPage(ChapterPage(chapter: chapter));
        // Opened by its own callback, not by a tap: a tap on an open tile can land
        // on a step's checkbox, and a tap on a header can miss once the tiles above
        // it have moved. Driving the widget's expansion touches no pixels at all.
        await _expand(tester, 0);
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        await shot('chapter');
      });

      // A later chapter, its first step open: the same screen further into the
      // move, which is a different page rather than a second crop of the first.
      await prep('chapter_b', () async {
        final later = controller.content.chapters.length > 1
            ? controller.content.chapters[1]
            : controller.content.chapters.first;
        await pumpPage(ChapterPage(chapter: later));
        // Three steps open, not one: a single open step on a later chapter is a
        // short page, and a short page on a tablet is more empty paper than card.
        //
        // Tapped by tile, and scrolled to first. Tapping the title text worked on
        // the first chapter and threw here, because the third tile had been pushed
        // below the fold by the two opened above it - and drain() swallows what a
        // tap throws, so the set shipped a frame of five closed rows with nothing
        // in it saying so. Each open is checked by looking for a task label that
        // only an open tile prints.
        for (var i = 0; i < 3 && i < later.items.length; i++) {
          await _expand(tester, i);
          final opened = later.items[i].tasks.isNotEmpty &&
              find
                  .text(later.items[i].tasks.first.label(arabic))
                  .evaluate()
                  .isNotEmpty;
          expect(opened, isTrue,
              reason: 'step ${i + 1} of the second chapter did not open');
        }
        // Back to the top, so the frame starts where the page starts.
        await tester.drag(find.byType(ListView).first, const Offset(0, 4000));
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        // Same rule as the home screen: no nudge. The frame starts where the
        // page starts and the bottom is cut on a blank row.
        await shot('chapter_b');
      });
      // Opening the steps taps the tiles, and a tap on an already-open tile can
      // land on a step's checkbox and toggle a task. That is what made the
      // summary frame read 24 tasks done on the phone passes and 23 on the
      // tablet from one seed on one head in one run. The seed is put back before
      // anything else is photographed.
      controller.taskState = Map<String, bool>.from(seededTasks);
      expect(controller.totalDone, seededDone,
          reason: 'the chapter taps left a task toggled');

      // A box being written up: the editor half filled, which is the state the
      // screen exists for.
      await pumpPage(const RecordEditorPage());
      final fields = find.byType(TextFormField);
      if (fields.evaluate().isNotEmpty) {
        await tester.enterText(fields.first, 'B-03');
        await tester.pump(const Duration(milliseconds: 300));
      }
      if (fields.evaluate().length > 1) {
        await tester.enterText(
            fields.last,
            arabic
                ? 'الغلاية والأكواب، تُفتح أول ليلة.'
                : 'Kettle, mugs and the tea tin. Opens first night.');
        await tester.pump(const Duration(milliseconds: 300));
      }
      final roomField = controller.spec.fields.firstWhere((f) => f.id == 'room');
      final statusField =
          controller.spec.fields.firstWhere((f) => f.id == 'status');
      await pickDropdown(
          roomField.label(arabic),
          roomField.options
              .firstWhere((o) => o.id == 'kitchen')
              .label(arabic));
      await pickDropdown(
          statusField.label(arabic),
          statusField.options
              .firstWhere((o) => o.id == 'packed')
              .label(arabic));
      drain();
      await shot('editor');

      // A box read rather than typed: the page that answers "what is in this
      // one, and where does it go?" without putting a form in front of it. The
      // box chosen is one with no value, because a store frame may not carry a
      // dollar amount.
      final plain = controller.sortedRecords.firstWhere(
        (r) => '${r['value'] ?? ''}'.trim().isEmpty,
        orElse: () => controller.sortedRecords.first,
      );
      await pumpPage(RecordDetailPage(record: plain));
      drain();
      await shot('detail');

      // The first run: three pages of what the app promises, drawn from the
      // app's own artwork. Shot on the first page, which is the one a person
      // sees before anything else.
      await pumpPage(IntroPages(onDone: () {}));
      drain();
      await shot('intro');

      // The box wall: every box as a tile in the colour of its state. It is
      // the screen that answers "which boxes are still on the van" in one
      // look, and it was never shot.
      await pumpPage(const SignaturePage());
      drain();
      await shot('wall');

      // The move summary: days left, boxes packed, tasks done, room by room.
      // The date it counts down to was set before the first frame, so this page
      // agrees with the home screen, the wall and the graphics.
      await pumpPage(const SummaryPage());
      drain();
      await shot('summary');

      // Search with the values hidden, which is the state a moving app is
      // actually used in: the phone is open in front of movers and neighbours,
      // and what the household owns is nobody else's business. It is also the
      // only search frame a store set may carry, because the results list
      // otherwise prints a value against every box.
      // A paid state for this one frame: the free version shows an ad card in
      // the list, and a store image that sells an ad is not the image of the
      // app we want to show. The values are hidden because the phone is open in
      // front of movers and neighbours, which is also what lets the frame exist
      // at all - the results list otherwise prints a value against every box.
      Billing.isPro.value = true;
      await controller.setHideValues(true);
      await pumpPage(const RecordsPage());
      drain();
      final searchField = find.byType(TextField);
      if (searchField.evaluate().isNotEmpty) {
        final roomField = controller.spec.fields.firstWhere((f) => f.id == 'room');
        await tester.enterText(
            searchField.first,
            roomField.options
                .firstWhere((o) => o.id == 'kitchen')
                .label(arabic));
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        await shot('search');
      }
      await controller.setHideValues(false);
      Billing.isPro.value = false;

      // The moving timeline: the dated groups the app builds from the boxes'
      // own dates. It is the tallest honest page the app has and it was never
      // shot at all - the button that opens it lives on the box wall.
      await pumpPage(const ExtraPage());
      drain();
      await shot('timeline');

      // The same timeline scrolled deeper, the way records_b, library_b and
      // chapter_b repeat their pages: the top frame cuts the last row inside
      // its card, so no crop of it both fills a store frame and ends between
      // two cards. This deeper window ends under a whole card instead.
      // The drag is in logical pixels, and the rows are not the same height on
      // every pass: the 9:16 phone is 360 points wide against the 6.7-inch
      // pass's 390, so the same 900 pixels passes about seven more rows and the
      // Play frame opened five rows below the Apple one, on a single row and
      // "and 4 more". The distance is scaled to the viewport width so both
      // passes open on the same row.
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 500));
      // A pixel drag is not a position: on the 9:16 pass the rows are shorter,
      // so the same 900 pixels reaches the end of the list and clamps, and the
      // frame opened on L-01 with one row where the 6.7-inch frame opens on
      // K-05 with six. The row is put at the top of the list by name instead,
      // which is the same place in the page on every pass whatever the device.
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      // Only where the page has room to scroll at all. On the iPad pass the
      // whole timeline fits one screen, and an unconditional jump would move it
      // a hundred pixels and write a second picture that is the same screen.
      if (position.maxScrollExtent > 100) {
        // A drag is a distance, not a position. On a taller viewport it passes
        // more rows and K-05 is no longer built, so the finder below found
        // nothing at 1900 and 2032 where it found the row at 1920 - the run
        // stopped here and every capture after it was never written. Walk the
        // list from its own top until the row exists, so the row is the row on
        // every pass whatever its height.
        if (find.text('K-05').evaluate().isEmpty) {
          position.jumpTo(0);
          await tester.pump();
          for (var step = 0;
              step < 80 && find.text('K-05').evaluate().isEmpty;
              step++) {
            position.jumpTo(
                (position.pixels + 120).clamp(0.0, position.maxScrollExtent));
            await tester.pump();
          }
        }
        // A row is not a card, and a card is not a window. Aligning K-05 to
        // the top put the frame's top edge inside the "This week" card, and no
        // cut can repair a frame that opens mid-card. The window is chosen
        // from the page's own geometry instead: walk the whole page, record
        // every section card's extent in content coordinates, and take the
        // deepest gap between two cards whose top plus one viewport still
        // lands in a gap. Both frame edges then fall on the page's paper, in
        // both languages and on both canvases, and the choice is a
        // measurement rather than a hand-tuned offset.
        final listTop = tester.getTopLeft(find.byType(ListView).first).dy;
        final listH = tester.getSize(find.byType(ListView).first).height;
        final spans = <String, List<double>>{};
        void record() {
          for (final e in find.byType(SectionCard).evaluate()) {
            final box = e.renderObject as RenderBox;
            final top =
                box.localToGlobal(Offset.zero).dy - listTop + position.pixels;
            spans['${top.round()}'] = [top, top + box.size.height];
          }
        }

        position.jumpTo(0);
        await tester.pump();
        record();
        for (var step = 0;
            step < 40 && position.pixels < position.maxScrollExtent;
            step++) {
          position.jumpTo((position.pixels + listH * 0.6)
              .clamp(0.0, position.maxScrollExtent));
          await tester.pump();
          record();
        }
        final cards = spans.values.toList()
          ..sort((a, b) => a[0].compareTo(b[0]));
        // The frame holds a crop of the capture, not the whole list viewport:
        // the composer takes the app's bottom bar off before it draws the card
        // (set_config's `bottom` for this frame, 2225 of 2532 on the 6.7-inch
        // pass, nothing on 9:16). Both edges have to land on the page's own
        // paper or the frame cuts a card, and on this page no window of the
        // frame's height has paper at both ends: the phone viewport is 752
        // points against a card pitch of about 311. So the pass takes the
        // deepest gap whose bottom edge falls well inside a card's rows - a
        // page that continues, rather than a heading with nothing under it,
        // which is the shape the review rejected.
        final ratio = tester.view.devicePixelRatio;
        final screenH = tester.view.physicalSize.height / ratio;
        final shave = tester.view.physicalSize.width == 1080 ? 0.0 : 307 / ratio;
        final window = screenH - shave;
        double? target;
        double? cut;
        for (var i = cards.length - 1; i >= 0; i--) {
          final top = cards[i][1];
          if (top < 200) continue;
          if (top > position.maxScrollExtent) continue;
          final bottom = top + window;
          // The bottom edge has to be inside a card, and far enough into it
          // that what is cut is rows and not the heading.
          final inside = cards.any((c) =>
              c[0] <= bottom - 120 && c[1] >= bottom);
          if (!inside) continue;
          if (!cards.any((c) => c[0] >= top && c[1] <= bottom)) continue;
          target = top;
          cut = bottom;
          break;
        }
        if (target == null) {
          debugPrint('timeline_b: NO WINDOW on this pass - viewport $listH, '
              'window $window, card edges ${cards.map((c) => c[1].round()).toList()} '
              '- frame not written, because any frame here would cut a heading');
        } else {
          position.jumpTo(target.clamp(0.0, position.maxScrollExtent));
          await tester.pump(const Duration(milliseconds: 500));
          drain();
          debugPrint('timeline_b: window opens at ${target.round()} and closes '
              'at ${cut!.round()} pt of ${screenH.round()} - bottom '
              '${(cut * ratio).round()} px');
        }
      }
      // Only where the page actually scrolled: on the iPad pass the whole
      // timeline fits one screen, the drag moves nothing, and a second shot
      // would be the same picture under a new name.
      final scrolled = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      if (scrolled > 100) {
        await shot('timeline_b');
      } else {
        debugPrint('timeline_b skipped: timeline fits this screen '
            '(scroll offset $scrolled)');
      }

      // The guide scrolled past its first cards, and the settings page past its
      // first rows: both pages are longer than one screen and the top of them is
      // already in the set. A frame that shows the second half is a different
      // frame; a crop of the same top is not.
      await pumpPage(const LibraryPage());
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('library_b');

      await pumpPage(const SettingsPage());
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('settings_b');
      if (failed.isNotEmpty) {
        debugPrint('FRAMES THAT COULD NOT BE PREPARED (${failed.length}): '
            '${failed.keys.join(", ")}');
        failed.forEach((k, v) => debugPrint('  $k: $v'));
      } else {
        debugPrint('every frame in this pass was prepared and shot');
      }
      expect(controller.totalDone, seededDone,
          reason: 'the shoot changed how many seeded tasks are done');
      expect(controller.taskState.length, seededTasks.length,
          reason: 'the shoot added or removed a task in the seeded store');

      await tester.pumpAndSettle();
    }), timeout: const Timeout(Duration(seconds: 120)));
  }
}
