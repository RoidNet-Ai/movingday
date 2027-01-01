import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movingday/app.dart';
import 'package:movingday/data/store.dart';

/// A tab label wider than its slot is text drawn past the edge of the card. The
/// Arabic wall tab was exactly that on a 360 dp phone - the label ran out of the
/// card and its selected pill went with it - and a store frame was the only
/// place it showed, because a frame is the only place anyone reads the app at a
/// fixed width.
///
/// This fails on the behaviour that shipped the defect: before the bar measured
/// its own labels, "جدار الصناديق" drew wider than one of five slots at 360 dp.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final size in const [Size(360, 740), Size(320, 640)]) {
    for (final language in const ['en', 'ar']) {
      testWidgets(
          'every tab label fits its slot at ${size.width.toInt()} dp in $language',
          (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;

        SharedPreferences.setMockInitialValues({'language': language});
        final controller = await AppController.load();
        await tester.pumpWidget(RoidApp(controller: controller));
        await tester.pump(const Duration(milliseconds: 300));

        final bar = find.byType(NavigationBar);
        expect(bar, findsOneWidget);
        final slots = controller.spec.nav.length;
        final slot = tester.getSize(bar).width / slots;

        final drawn = find.descendant(of: bar, matching: find.byType(Text));
        expect(drawn, findsWidgets, reason: 'the bar drew no labels');
        for (final element in drawn.evaluate()) {
          final widget = element.widget as Text;
          final label = widget.data;
          if (label == null || label.trim().isEmpty) continue;
          final box = element.renderObject;
          if (box is! RenderBox || !box.hasSize) continue;
          expect(box.size.width, lessThanOrEqualTo(slot + 0.5),
              reason: '"$label" draws ${box.size.width} in a $slot slot');
        }
      });
    }
  }

  test('a short name is what the header shows, and the full name is kept', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = await AppController.load();
    expect(controller.spec.nameShort(false), 'Moving Day');
    expect(controller.spec.nameShort(true), isNotEmpty);
    expect(controller.spec.nameEn, contains(':'));
    expect(controller.spec.nameShort(false), isNot(contains(':')));
  });
}
