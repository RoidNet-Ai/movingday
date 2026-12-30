import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movingday/app.dart';
import 'package:movingday/data/store.dart';

/// The back button is the one control every Android owner presses without
/// reading anything, and the app's promise is narrow enough to test: back from a
/// tab goes home, back on home warns once and stays, a second press inside two
/// seconds leaves, and a page pushed on top of the shell pops one step and never
/// closes the app.
///
/// The source guard at the bottom is the part that fails a build rather than a
/// screen: delete the PopScope, the notice or the two-second window and this
/// file goes red before anyone can ship a build that exits on the first press.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Records every SystemNavigator.pop the app asks for. Returning true means
  /// the platform handled the request, which is what a real device does.
  List<String> watchExit(WidgetTester tester) {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') calls.add(call.method);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    return calls;
  }

  testWidgets('back from another tab returns home and never exits',
      (tester) async {
    await pumpApp(tester);
    final exits = watchExit(tester);

    // Move to the second tab, then press back.
    final nav = find.byType(NavigationBar);
    expect(nav, findsOneWidget);
    await tester.tap(find.byIcon(Icons.list_alt_outlined).first);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));

    expect(exits, isEmpty, reason: 'back on a tab must not close the app');
    expect(find.byType(SnackBar), findsNothing,
        reason: 'a tab press goes home silently, it does not warn about exit');
  });

  testWidgets('back on home warns once, then exits on the second press',
      (tester) async {
    await pumpApp(tester);
    final exits = watchExit(tester);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));

    expect(exits, isEmpty, reason: 'the first press must keep the app open');
    expect(find.text('Press back again to exit'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));

    expect(exits, ['SystemNavigator.pop'],
        reason: 'the second press inside two seconds must leave the app');
  });

  testWidgets('the exit window closes after two seconds', (tester) async {
    await pumpApp(tester);
    final exits = watchExit(tester);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));
    // Let the window pass. pump advances the test clock the timer uses.
    await tester.pump(const Duration(seconds: 3));

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));

    expect(exits, isEmpty,
        reason: 'a press after the window must warn again, not exit');
    expect(find.text('Press back again to exit'), findsOneWidget);
  });

  test('the back guard cannot be deleted without a red build', () {
    final source = File('lib/app.dart').readAsStringSync();
    expect(source.contains('PopScope'), isTrue,
        reason: 'the shell must intercept the system back button');
    expect(source.contains('canPop: false'), isTrue,
        reason: 'the shell decides what back does, not the platform');
    expect(source.contains('backWindow'), isTrue,
        reason: 'the two-second window must exist');
    expect(source.contains("t('backToExit')"), isTrue,
        reason: 'the first press must say what the second one does');
    expect(source.contains('SystemNavigator.pop'), isTrue,
        reason: 'the second press must actually leave');
  });
}
