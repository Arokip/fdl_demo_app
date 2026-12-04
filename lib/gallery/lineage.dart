import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

import 'example_graph.dart';
import 'studio.dart';

const _source = Color(0xff326b94),
    _model = Color(0xff7158a0),
    _mart = Color(0xff397460);
const _datasets = <ExampleNode>[
  (
    id: 'orders',
    title: 'Orders API',
    detail: 'order_id  ·  amount',
    stage: 0,
    lane: 0,
    color: _source,
    icon: Icons.cloud_outlined,
  ),
  (
    id: 'returns',
    title: 'Returns feed',
    detail: 'return_id  ·  order_id',
    stage: 0,
    lane: 1,
    color: _source,
    icon: Icons.sync_alt,
  ),
  (
    id: 'clean',
    title: 'Clean orders',
    detail: 'order_key  ·  gross',
    stage: 1,
    lane: 0,
    color: _model,
    icon: Icons.table_rows_outlined,
  ),
  (
    id: 'refund',
    title: 'Refund ledger',
    detail: 'order_key  ·  refund',
    stage: 1,
    lane: 1,
    color: _model,
    icon: Icons.table_chart_outlined,
  ),
  (
    id: 'net',
    title: 'Net revenue',
    detail: 'day  ·  net_amount',
    stage: 2,
    lane: 0,
    color: _model,
    icon: Icons.functions,
  ),
  (
    id: 'rate',
    title: 'Return rate',
    detail: 'day  ·  return_pct',
    stage: 2,
    lane: 1,
    color: _model,
    icon: Icons.percent,
  ),
  (
    id: 'finance',
    title: 'Finance report',
    detail: 'Weekly close',
    stage: 3,
    lane: 0,
    color: _mart,
    icon: Icons.stacked_line_chart,
  ),
  (
    id: 'ops',
    title: 'Returns report',
    detail: 'Operations desk',
    stage: 3,
    lane: 1,
    color: _mart,
    icon: Icons.bar_chart,
  ),
];
const _dependencies = <ExampleEdge>[
  ('orders', 'clean'),
  ('returns', 'refund'),
  ('clean', 'net'),
  ('refund', 'net'),
  ('clean', 'rate'),
  ('refund', 'rate'),
  ('net', 'finance'),
  ('rate', 'ops'),
];

class LineageDemo extends StatefulWidget {
  const LineageDemo({super.key});
  @override
  State<LineageDemo> createState() => _LineageDemoState();
}

class _LineageDemoState extends State<LineageDemo> {
  late final DiagramController<ExampleNode, void> diagram;
  bool ready = false;
  String selected = 'finance';
  Set<String> ancestors = {};
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ready) return;
    ready = true;
    diagram = exampleGraph(
      nodes: _datasets,
      edges: _dependencies,
      vertical: MediaQuery.sizeOf(context).width < 700,
      nodeSize: const Size(176, 100),
      paper: const Color(0xfff2f5f9),
      routing: LinkRouting.orthogonal,
      arrow: ArrowType.chevron,
    );
    _trace(selected);
  }

  void _trace(String target) {
    selected = target;
    final seen = <String>{target};
    final stack = [target];
    while (stack.isNotEmpty) {
      final current = stack.removeLast();
      for (final edge in diagram.links.values.where(
        (e) => e.targetComponentId == current,
      )) {
        if (seen.add(edge.sourceComponentId)) stack.add(edge.sourceComponentId);
      }
    }
    ancestors = seen;
    for (final l in diagram.links.values) {
      final traced =
          seen.contains(l.targetComponentId) &&
          seen.contains(l.sourceComponentId);
      final from = diagram.getComponent(l.sourceComponentId).data!;
      diagram.setLinkStyle(
        l.id,
        l.linkStyle.copyWith(
          color: traced ? from.color : const Color(0xffbac6d3),
          lineWidth: traced ? 3 : 1.6,
        ),
      );
    }
  }

  @override
  void dispose() {
    diagram.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const BoardHeading(
        title: 'Revenue lineage',
        subtitle: 'Warehouse catalog · Tap a dataset to trace its inputs',
        color: Color(0xff213651),
        paper: Color(0xffe6edf5),
      ),
      Expanded(
        child: ExampleBoard(
          diagram: diagram,
          grid: const Color(0xffcbd4df),
          onNode: (id) => setState(() => _trace(id)),
          portBuilder: (_, node, port) => Center(
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: port == 'in' ? null : Colors.white,
                border: Border.all(color: node.data!.color, width: 2),
              ),
            ),
          ),
          nodeBuilder: (_, component) {
            final n = component.data!;
            final color = ancestors.contains(n.id)
                ? n.color
                : const Color(0xff74828f);
            return DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: selected == n.id ? color : const Color(0xffb3c2d0),
                  width: selected == n.id ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(11, 7, 10, 3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Icon(n.icon, size: 15, color: color),
                              const SizedBox(width: 5),
                              Text(
                                n.stage == 0
                                    ? 'Ingestion'
                                    : n.stage == 3
                                    ? 'Report'
                                    : 'SQL model',
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xff20344a),
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: color.withValues(alpha: .28)),
                      ),
                      color: color.withValues(alpha: .07),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Text(
                        n.detail,
                        maxLines: 1,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: Color(0xff475a70),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      ListTile(
        tileColor: Colors.white,
        leading: const Icon(Icons.schema_outlined, color: _model),
        title: Text(diagram.getComponent(selected).data!.title),
        subtitle: Text(
          ancestors.length == 1
              ? 'No upstream dependencies'
              : '${ancestors.length - 1} upstream ${ancestors.length == 2 ? 'dataset' : 'datasets'} in this trace',
        ),
      ),
    ],
  );
}
