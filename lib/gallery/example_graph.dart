import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

import 'studio.dart';

/// Position is expressed as a stage and a lane so a prepared graph can open
/// left-to-right on desktop or top-to-bottom on a narrow phone.
typedef ExampleNode = ({
  String id,
  String title,
  String detail,
  int stage,
  double lane,
  Color color,
  IconData icon,
});
typedef ExampleEdge = (String, String);

DiagramController<ExampleNode, void> exampleGraph({
  required List<ExampleNode> nodes,
  required List<ExampleEdge> edges,
  required bool vertical,
  required Size nodeSize,
  required Color paper,
  required LinkRouting routing,
  required ArrowType arrow,
  bool allowNewEdges = false,
}) {
  late final DiagramController<ExampleNode, void> controller;
  controller = DiagramController<ExampleNode, void>(
    canvasConfig: CanvasConfig(backgroundColor: paper),
    connectionValidator: (s, from, t, to) =>
        from == 'out' &&
        to == 'in' &&
        (allowNewEdges
            ? s.data!.stage < t.data!.stage &&
                  !controller.links.values.any(
                    (edge) =>
                        edge.sourceComponentId == s.id &&
                        edge.targetComponentId == t.id,
                  )
            : edges.contains((s.id, t.id))),
  );
  for (final n in nodes) {
    final position = vertical
        ? Offset(
            n.lane * (nodeSize.width + 32),
            n.stage * (nodeSize.height + 62),
          )
        : Offset(
            n.stage * (nodeSize.width + 86),
            n.lane * (nodeSize.height + 44),
          );
    controller.addComponent(
      ComponentData(
        id: n.id,
        position: position,
        size: nodeSize,
        data: n,
        ports: {
          if (edges.any((e) => e.$2 == n.id))
            'in': vertical
                ? const Alignment(0, -1.06)
                : const Alignment(-1.04, 0),
          if (edges.any((e) => e.$1 == n.id))
            'out': vertical
                ? const Alignment(0, 1.06)
                : const Alignment(1.04, 0),
        },
      ),
    );
  }
  for (final (s, t) in edges) {
    controller.connect(
      id: '$s/$t',
      sourceComponentId: s,
      targetComponentId: t,
      sourcePort: 'out',
      targetPort: 'in',
      routing: routing,
      linkStyle: LinkStyle(
        lineWidth: 3,
        cornerRadius: 18,
        curvature: .45,
        arrowType: arrow,
        arrowSize: 9,
        sourceGap: 3,
        targetGap: arrow == ArrowType.none ? 3 : 6,
        color: controller.getComponent(s).data!.color,
      ),
    );
  }
  return controller;
}

class ExampleBoard extends StatelessWidget {
  const ExampleBoard({
    super.key,
    required this.diagram,
    required this.nodeBuilder,
    required this.onNode,
    this.onCable,
    required this.grid,
    required this.portBuilder,
  });
  final DiagramController<ExampleNode, void> diagram;
  final Widget Function(BuildContext, ComponentData<ExampleNode>) nodeBuilder;
  final Widget? Function(BuildContext, ComponentData<ExampleNode>, String)
  portBuilder;
  final ValueChanged<String> onNode;
  final ValueChanged<String>? onCable;
  final Color grid;
  @override
  Widget build(BuildContext context) => BoardViewport(
    onOpen: (size) => centerBoard(diagram, size),
    builder: (context, size) => Stack(
      fit: StackFit.expand,
      children: [
        DiagramEditor<ExampleNode, void>(
          controller: diagram,
          linksOnTop: false,
          componentBuilder: nodeBuilder,
          portBuilder: portBuilder,
          portHitSize: 40,
          onComponentTap: onNode,
          onLinkTap: onCable,
          backgroundBuilder: (_) => boardGrid(diagram, grid),
        ),
        Positioned(
          right: 10,
          bottom: 10,
          child: IconButton.filledTonal(
            tooltip: 'Fit diagram',
            onPressed: () => centerBoard(diagram, size),
            icon: const Icon(Icons.fit_screen_outlined),
          ),
        ),
      ],
    ),
  );
}
