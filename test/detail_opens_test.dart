import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movingday/app.dart';
import 'package:movingday/core/theme.dart';
import 'package:movingday/data/store.dart';
import 'package:movingday/ui/record_detail.dart';
import 'package:movingday/ui/record_editor.dart';
import 'package:movingday/ui/record_view.dart';
import 'package:movingday/ui/records_page.dart';

/// Looking a box up is the commonest thing anyone does on moving day, and the
/// list used to answer it with a form. A form in front of someone who only wants
/// to read is a chance to change the label by accident, so the row opens the
/// read-only page and Edit is the second thing on it. This walks that path the
/// way a person does - from a row, not from a constructor - because the wiring
/// is the part that regresses.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a row opens the read-only page, and Edit opens the form',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();

    await tester.pumpWidget(AppScope(
      controller: controller,
      child: MaterialApp(
        theme: AppTheme.build(controller.spec, Brightness.light),
        home: const RecordsPage(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(controller.records, isNotEmpty,
        reason: 'the app seeds a worked example, and this test needs a row');

    await tester.tap(find.byType(RecordTile).first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(RecordDetailPage), findsOneWidget,
        reason: 'a row opens the read-only page');
    expect(find.byType(RecordEditorPage), findsNothing,
        reason: 'a form is not the first answer to "what is in this box?"');

    await tester.tap(find.text(controller.strings.t('editRecord')).first);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(RecordEditorPage), findsOneWidget,
        reason: 'Edit on the read-only page is the way into the form');
  });
}
