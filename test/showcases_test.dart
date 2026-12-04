import 'dart:convert';
import 'package:diagram_editor/diagram_editor.dart';
import 'package:diagram_editor_apps/main.dart';
import 'package:diagram_editor_apps/gallery/task.dart';
import 'package:diagram_editor_apps/gallery/example_graph.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, String title) async {
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.text(title));
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  testWidgets('a patch can be muted and unmuted', (tester) async {
    await open(tester, 'Audio patch bay');
    await tester.tap(find.byTooltip('Mute oscillator'));
    await tester.pump();
    expect(find.byTooltip('Unmute oscillator'), findsOneWidget);
    await tester.tap(find.byTooltip('Unmute oscillator'));
    await tester.pump();
    expect(find.byTooltip('Mute oscillator'), findsOneWidget);
  });

  testWidgets('lineage follows the selected dataset', (tester) async {
    await open(tester, 'Warehouse lineage');
    await tester.tap(find.text('Orders API'));
    await tester.pumpAndSettle();
    expect(find.text('No upstream dependencies'), findsOneWidget);
  });

  testWidgets('dispatch follows allowed transitions and can reset', (
    tester,
  ) async {
    await open(tester, 'Dispatch states');
    await tester.tap(find.widgetWithText(FilledButton, 'Pack order'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Book courier'), findsOneWidget);
    await tester.tap(find.byTooltip('Reset shipment'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Pack order'), findsOneWidget);
  });

  test('workflow round-trip preserves renamed tasks, desks and completion', () {
    final original = createWorkflow();
    addTearDown(original.dispose);
    final node = original.getComponent('photos');
    original.setComponentData(
      'photos',
      node.data!.copyWith(title: 'Contact sheet', done: true),
    );
    final restored = createWorkflow(vertical: true);
    addTearDown(restored.dispose);
    restored.deserialize(original.serialize(), mode: DiagramImportMode.replace);
    expect(jsonDecode(restored.serialize()), jsonDecode(original.serialize()));
    expect(restored.getComponent('photos').data!.desk, 'Graphics');
    expect(
      restored.getLink(restored.links.keys.first).routing,
      LinkRouting.smooth,
    );
  });

  for (final (width, height) in [(390.0, 844.0), (1280.0, 800.0)]) {
    testWidgets(
      'all four prepared boards have editable content at width $width',
      (tester) async {
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const MyApp());
        for (final (title, count) in [
          ('Workflow editor', 6),
          ('Audio patch bay', 7),
          ('Warehouse lineage', 8),
          ('Dispatch states', 7),
        ]) {
          await tester.ensureVisible(find.text(title));
          await tester.tap(find.text(title));
          await tester.pumpAndSettle();
          final editor = tester.widget<DiagramEditor>(
            find.byWidgetPredicate((w) => w is DiagramEditor),
          );
          expect(editor.controller.components.length, count);
          expect(editor.controller.links.length, greaterThanOrEqualTo(6));
          expect(
            editor.controller.links.values.every(
              (l) => l.sourcePort != null && l.targetPort != null,
            ),
            isTrue,
          );
          switch (title) {
            case 'Workflow editor':
              await tester.tap(find.byTooltip('Connector style'));
              await tester.pumpAndSettle();
              await tester.tap(find.text('Elbow'));
              await tester.pumpAndSettle();
              await tester.drag(find.byType(Slider), const Offset(24, 0));
              await tester.pumpAndSettle();
              await tester.tap(find.text('Apply style'));
              await tester.pumpAndSettle();
              expect(
                editor.controller.links.values.every(
                  (l) => l.routing == LinkRouting.orthogonal,
                ),
                isTrue,
              );
              await tester.tap(find.byTooltip('Undo'));
              await tester.pumpAndSettle();
              expect(
                editor.controller.links.values.every(
                  (l) => l.routing == LinkRouting.smooth,
                ),
                isTrue,
              );
            case 'Audio patch bay':
              await tester.tap(find.text('Tape delay'));
              await tester.pumpAndSettle();
              await tester.tap(find.byTooltip('Mute delay'));
              await tester.pumpAndSettle();
              expect(find.byTooltip('Unmute delay'), findsOneWidget);
            case 'Warehouse lineage':
              await tester.tap(find.text('Refund ledger'));
              await tester.pumpAndSettle();
              expect(
                find.text('1 upstream dataset in this trace'),
                findsOneWidget,
              );
            case 'Dispatch states':
              await tester.tap(find.text('Cancel order'));
              await tester.pumpAndSettle();
              expect(find.text('Start another shipment'), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
      },
    );
  }

  testWidgets('an exception branch can be released and delivered', (
    tester,
  ) async {
    await open(tester, 'Dispatch states');
    for (final action in [
      'Pack order',
      'Hold package',
      'Release hold',
      'Hand to courier',
      'Confirm delivery',
    ]) {
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
    }
    expect(
      find.text('Queued → Packed → On hold → Booked → In transit → Delivered'),
      findsOneWidget,
    );
    expect(find.text('Start another shipment'), findsOneWidget);
  });

  testWidgets('connector inspector cancellation leaves the graph untouched', (
    tester,
  ) async {
    await open(tester, 'Workflow editor');
    final editor = tester.widget<DiagramEditor<WorkflowTask, void>>(
      find.byType(DiagramEditor<WorkflowTask, void>),
    );
    final before = editor.controller.serialize();
    await tester.tap(find.byTooltip('Connector style'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Direct'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Apply style'))).pop();
    await tester.pumpAndSettle();
    expect(editor.controller.serialize(), before);
  });

  testWidgets('a tapped curved wire can be restyled alone and undone', (
    tester,
  ) async {
    await open(tester, 'Workflow editor');
    final surface = find.byType(DiagramEditor<WorkflowTask, void>);
    final diagram = tester
        .widget<DiagramEditor<WorkflowTask, void>>(surface)
        .controller;
    final edge = diagram.links.values.firstWhere(
      (l) => l.sourceComponentId == 'photos' && l.targetComponentId == 'page',
    );
    final middle = diagram.diagramToViewport(edge.pointAt(.53));
    await tester.tapAt(tester.getTopLeft(surface) + middle);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Connector style'));
    await tester.pumpAndSettle();
    expect(find.text('Style connection'), findsOneWidget);
    await tester.tap(find.text('Elbow'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply style'));
    await tester.pumpAndSettle();
    expect(diagram.getLink(edge.id).routing, LinkRouting.orthogonal);
    expect(
      diagram.links.values.where((l) => l.routing == LinkRouting.smooth),
      hasLength(5),
    );
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(diagram.getLink(edge.id).routing, LinkRouting.smooth);
  });

  testWidgets('a drag on a newsroom curve inserts an undoable waypoint', (
    tester,
  ) async {
    await open(tester, 'Workflow editor');
    final surface = find.byType(DiagramEditor<WorkflowTask, void>);
    final diagram = tester
        .widget<DiagramEditor<WorkflowTask, void>>(surface)
        .controller;
    final edge = diagram.links.values.firstWhere(
      (l) => l.sourceComponentId == 'photos',
    );
    final middle = diagram.diagramToViewport(edge.pointAt(.53));
    await tester.timedDragFrom(
      tester.getTopLeft(surface) + middle,
      const Offset(0, 68),
      const Duration(milliseconds: 330),
    );
    await tester.pumpAndSettle();
    expect(edge.linkPoints.length, 3);
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(diagram.getLink(edge.id).linkPoints.length, 2);
  });

  testWidgets('a patch cable can be disconnected and its jacks reused', (
    tester,
  ) async {
    await open(tester, 'Audio patch bay');
    final surface = find.byType(DiagramEditor<ExampleNode, void>);
    final diagram = tester
        .widget<DiagramEditor<ExampleNode, void>>(surface)
        .controller;
    final edge = diagram.getLink('oscillator/filter');
    bool available() => diagram.canConnect(
      sourceComponentId: 'oscillator',
      targetComponentId: 'filter',
      sourcePort: 'out',
      targetPort: 'in',
    );
    expect(available(), isFalse);
    await tester.tapAt(
      tester.getTopLeft(surface) + diagram.diagramToViewport(edge.pointAt(.5)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unpatch cable'));
    await tester.pumpAndSettle();
    expect(diagram.linkExists(edge.id), isFalse);
    expect(available(), isTrue);
  });
}
