import 'package:diagram_editor/diagram_editor.dart';
import 'package:diagram_editor_apps/gallery/task.dart';
import 'package:diagram_editor_apps/complex_example/components/rainbow.dart';
import 'package:diagram_editor_apps/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('workflow ports prevent inbound edges to a source task', () {
    final diagram = createWorkflow();
    addTearDown(diagram.dispose);
    expect(
      diagram.canConnect(
        sourceComponentId: 'brief',
        sourcePort: 'out',
        targetComponentId: 'review',
        targetPort: 'in',
      ),
      isTrue,
    );
    expect(
      diagram.canConnect(
        sourceComponentId: 'review',
        sourcePort: 'out',
        targetComponentId: 'brief',
        targetPort: 'in',
      ),
      isFalse,
    );
  });

  testWidgets('edited title propagates across independent views and undo', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Workflow editor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editing options'));
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(
      CheckedPopupMenuItem<String>,
      'Independent view',
    );
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Revised title');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Revised title'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Revised title'), findsNothing);
    final views = tester
        .widgetList<DiagramEditor<WorkflowTask, void>>(
          find.byType(DiagramEditor<WorkflowTask, void>),
        )
        .toList();
    expect(views[1].controller.canvasScale, .65);
    expect(identical(views.first.controller, views[1].controller), isFalse);
    final before = views.first.controller.canvasPosition;
    views[1].controller.panCanvas(const Offset(20, 30));
    expect(views.first.controller.canvasPosition, before);
  });

  testWidgets('dragging a workflow output port adds an undoable routed edge', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Workflow editor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editing options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add output'));
    await tester.pumpAndSettle();
    final handles = find.byWidgetPredicate(
      (w) => w is DiagramPortHandle<WorkflowTask, void>,
    );
    final source = handles.evaluate().firstWhere((w) {
      final h = w.widget as DiagramPortHandle<WorkflowTask, void>;
      return h.componentId == 'brief' && h.port == 'out';
    });
    final target = handles.evaluate().firstWhere((w) {
      final h = w.widget as DiagramPortHandle<WorkflowTask, void>;
      return h.componentId != 'output' &&
          h.controller!.getComponent(h.componentId!).type == 'Output' &&
          h.port == 'in';
    });
    final diagram =
        (source.widget as DiagramPortHandle<WorkflowTask, void>).controller!;
    final start = tester.getCenter(find.byElementPredicate((e) => e == source));
    final end = tester.getCenter(find.byElementPredicate((e) => e == target));
    await tester.timedDragFrom(
      start,
      end - start,
      const Duration(milliseconds: 350),
    );
    await tester.pumpAndSettle();
    final link = diagram.links.values.singleWhere(
      (link) =>
          link.targetComponentId != 'output' &&
          diagram.getComponent(link.targetComponentId).type == 'Output',
    );
    expect(
      [link.sourceComponentId, link.sourcePort, link.targetPort, link.routing],
      ['brief', 'out', 'in', LinkRouting.smooth],
    );
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(diagram.links.length, 6);
  });

  testWidgets('rainbow component fits its 400 by 300 node', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 400,
            height: 300,
            child: ComplexRainbowComponent(
              componentData: ComponentData<void>(),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(RainbowItem), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each original example opens from the phone gallery', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    for (final name in [
      'Shape editor',
      'Starter diagram',
      'Ports',
      'Hierarchy',
      'Widget components',
      'Grid snapping',
    ]) {
      await tester.ensureVisible(find.text(name));
      await tester.tap(find.text(name));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byTooltip('View source'), findsOneWidget);
      final editor = tester.widget<DiagramEditor>(
        find.byWidgetPredicate((w) => w is DiagramEditor),
      );
      if (name == 'Shape editor') {
        final handle = find.byTooltip('rect');
        final start = tester.getCenter(handle);
        final rect = tester.getRect(
          find.byWidgetPredicate((w) => w is DiagramEditor),
        );
        final end = rect.centerRight - const Offset(45, 50);
        await tester.timedDragFrom(
          start,
          end - start,
          const Duration(milliseconds: 300),
        );
        await tester.pump();
        expect(editor.controller.components.length, 1);
      } else {
        final count = editor.controller.components.length;
        final canvas = tester.getRect(
          find.byWidgetPredicate((w) => w is DiagramEditor),
        );
        await tester.tapAt(canvas.center);
        await tester.pump();
        expect(
          editor.controller.components.length,
          greaterThan(count),
          reason: name,
        );
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('phone gallery opens a workflow and undoes a new task', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Workflow editor'));
    await tester.pumpAndSettle();
    expect(find.text('6 tasks'), findsOneWidget);
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();
    expect(find.text('7 tasks'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('6 tasks'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Diagram gallery'), findsOneWidget);
  });

  testWidgets(
    'legacy document is importable and invalid input keeps the diagram',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.ensureVisible(find.text('Document exchange'));
      await tester.tap(find.text('Document exchange'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Legacy sample'));
      await tester.tap(find.text('Load'));
      await tester.pumpAndSettle();
      expect(find.text('Imported task'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '[');
      await tester.tap(find.text('Load'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not load'), findsOneWidget);
      expect(find.text('Imported task'), findsOneWidget);
    },
  );

  testWidgets('benchmark renders a thousand-node workload and can reset', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.text('Frame benchmark'));
    await tester.tap(find.text('Frame benchmark'));
    await tester.pumpAndSettle();
    expect(find.text('1,000 nodes · 975 links'), findsOneWidget);
    await tester.tap(find.text('Run 5 s'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    final editor = tester.widget<DiagramEditor<void, void>>(
      find.byType(DiagramEditor<void, void>),
    );
    expect(editor.controller.canvasPosition, Offset.zero);
    expect(editor.controller.transformPosition, isNot(Offset.zero));
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.textContaining('p95'), findsOneWidget);
  });
}
