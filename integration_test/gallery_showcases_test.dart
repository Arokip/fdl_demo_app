import 'package:diagram_editor_apps/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('CAPTURE_GALLERY');
  Future<void> shot(String name) async {
    if (capture) await binding.takeScreenshot(name);
  }

  testWidgets('explore and edit four prebuilt diagrams on a device', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();
    await shot('gallery');
    for (final (title, name) in [
      ('Workflow editor', 'workflow'),
      ('Audio patch bay', 'patch-bay'),
      ('Warehouse lineage', 'lineage'),
      ('Dispatch states', 'dispatch'),
    ]) {
      await tester.ensureVisible(find.text(title));
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      await shot(name);
      switch (name) {
        case 'workflow':
          await tester.tap(find.byTooltip('Connector style'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Elbow'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Apply style'));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Undo'));
          await tester.pumpAndSettle();
          expect(find.text('6 tasks'), findsOneWidget);
        case 'patch-bay':
          await tester.tap(find.byTooltip('Mute oscillator'));
          await tester.pumpAndSettle();
          expect(find.byTooltip('Unmute oscillator'), findsOneWidget);
        case 'lineage':
          await tester.tap(find.text('Orders API'));
          await tester.pumpAndSettle();
          expect(find.text('No upstream dependencies'), findsOneWidget);
        case 'dispatch':
          await tester.tap(find.text('Pack order'));
          await tester.pumpAndSettle();
          expect(find.text('Book courier'), findsOneWidget);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
