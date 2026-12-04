import 'package:diagram_editor_apps/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('legacy document survives a local save and reopen', (
    tester,
  ) async {
    const key = 'diagram_gallery.document';
    final preferences = SharedPreferencesAsync();
    final previous = await preferences.getString(key);
    addTearDown(() async {
      if (previous == null) {
        await preferences.remove(key);
      } else {
        await preferences.setString(key, previous);
      }
    });
    app.main();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Document exchange'));
    await tester.tap(find.text('Document exchange'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Legacy sample'));
    await tester.tap(find.text('Load'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      contains('"schema_version": 2'),
    );
    await tester.enterText(
      find.byType(TextField),
      '{"components":[],"links":[]}',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load'));
    await tester.pumpAndSettle();
    expect(find.text('Imported task'), findsNothing);
    await tester.tap(find.text('Open saved'));
    await tester.pumpAndSettle();
    expect(find.text('Imported task'), findsOneWidget);
  });

  testWidgets('phone workflow and benchmark', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Workflow editor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();
    expect(find.text('7 tasks'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('6 tasks'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Frame benchmark'));
    await tester.tap(find.text('Frame benchmark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run 5 s'));
    await tester.pump();
    await Future<void>.delayed(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    final report = tester.widget<Text>(find.textContaining('p95')).data!;
    binding.reportData = {'pan': report};
    debugPrint('Gallery benchmark: $report');
  });
}
