// Temporary diagnostic: names the widget that overflows at 320 dp, so the fix
// can be made in the right file instead of guessed. Deleted once the sweep is
// green.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movingday/app.dart';
import 'package:movingday/data/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('name the overflowing widget', (tester) async {
    final seen = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final full = details.toString();
      final lines = full.split('\n').where((l) => l.contains('lib/ui/') || l.contains('lib/app.dart')).toList();
      seen.add('${details.exceptionAsString()} || ${lines.take(6).join(' ~~ ')}');
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);

    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();

    for (final line in seen) {
      debugPrint('OVERFLOW_DIAG: $line');
    }
    debugPrint('OVERFLOW_DIAG_COUNT: ${seen.length}');
  });
}
