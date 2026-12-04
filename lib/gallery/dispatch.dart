import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

import 'example_graph.dart';
import 'studio.dart';

const _blue = Color(0xff375c9f),
    _rust = Color(0xffa4552c),
    _green = Color(0xff31715d);
const _states = <ExampleNode>[
  (
    id: 'queued',
    title: 'Queued',
    detail: 'Order received',
    stage: 0,
    lane: 0,
    color: _blue,
    icon: Icons.receipt_long,
  ),
  (
    id: 'packed',
    title: 'Packed',
    detail: 'Label attached',
    stage: 1,
    lane: 0,
    color: _blue,
    icon: Icons.inventory_2_outlined,
  ),
  (
    id: 'cancelled',
    title: 'Cancelled',
    detail: 'Dispatch closed',
    stage: 1,
    lane: 1,
    color: _rust,
    icon: Icons.block_outlined,
  ),
  (
    id: 'booked',
    title: 'Booked',
    detail: 'Courier assigned',
    stage: 2,
    lane: 0,
    color: _blue,
    icon: Icons.schedule,
  ),
  (
    id: 'hold',
    title: 'On hold',
    detail: 'Address check',
    stage: 2,
    lane: 1,
    color: _rust,
    icon: Icons.pause_circle_outline,
  ),
  (
    id: 'transit',
    title: 'In transit',
    detail: 'Out for delivery',
    stage: 3,
    lane: 0,
    color: _blue,
    icon: Icons.local_shipping_outlined,
  ),
  (
    id: 'delivered',
    title: 'Delivered',
    detail: 'Proof received',
    stage: 4,
    lane: 0,
    color: _green,
    icon: Icons.task_alt,
  ),
];
const _events = <({String from, String to, String label})>[
  (from: 'queued', to: 'packed', label: 'Pack order'),
  (from: 'queued', to: 'cancelled', label: 'Cancel order'),
  (from: 'packed', to: 'booked', label: 'Book courier'),
  (from: 'packed', to: 'hold', label: 'Hold package'),
  (from: 'hold', to: 'booked', label: 'Release hold'),
  (from: 'booked', to: 'transit', label: 'Hand to courier'),
  (from: 'transit', to: 'delivered', label: 'Confirm delivery'),
];

class DispatchDemo extends StatefulWidget {
  const DispatchDemo({super.key});
  @override
  State<DispatchDemo> createState() => _DispatchDemoState();
}

class _DispatchDemoState extends State<DispatchDemo> {
  late final DiagramController<ExampleNode, void> diagram;
  bool ready = false;
  String current = 'queued';
  String? inspected;
  final trail = <String>['queued'];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ready) return;
    ready = true;
    diagram = exampleGraph(
      nodes: _states,
      edges: [for (final e in _events) (e.from, e.to)],
      vertical: MediaQuery.sizeOf(context).width < 700,
      nodeSize: const Size(154, 80),
      paper: const Color(0xfff8f6f1),
      routing: LinkRouting.smooth,
      arrow: ArrowType.chevron,
    );
    _highlight();
  }

  void _highlight() {
    for (final link in diagram.links.values) {
      final completed = trail.indexed.any(
        (e) =>
            e.$1 + 1 < trail.length &&
            e.$2 == link.sourceComponentId &&
            trail[e.$1 + 1] == link.targetComponentId,
      );
      final next = link.sourceComponentId == current;
      diagram.setLinkStyle(
        link.id,
        link.linkStyle.copyWith(
          color: completed
              ? _green
              : next
              ? _blue
              : const Color(0xffa8aca9),
          lineWidth: completed || next ? 3 : 1.8,
        ),
      );
    }
  }

  void _advance(String next) => setState(() {
    current = next;
    inspected = null;
    trail.add(next);
    _highlight();
  });
  void _reset() => setState(() {
    current = 'queued';
    inspected = null;
    trail
      ..clear()
      ..add(current);
    _highlight();
  });
  @override
  void dispose() {
    diagram.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = _events.where((e) => e.from == current);
    return Column(
      children: [
        BoardHeading(
          title: 'Parcel dispatch',
          subtitle:
              'Shipment 4716 · ${diagram.getComponent(current).data!.title}',
          paper: const Color(0xfff3eee1),
          action: IconButton(
            tooltip: 'Reset shipment',
            icon: const Icon(Icons.replay),
            onPressed: _reset,
          ),
        ),
        Expanded(
          child: ExampleBoard(
            diagram: diagram,
            grid: const Color(0xffd5cfc4),
            onNode: (id) => setState(() => inspected = id),
            portBuilder: (_, n, port) => Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: port == 'out' ? Colors.white : null,
                  border: Border.all(
                    color: current == n.id ? _blue : const Color(0xff68756e),
                    width: 2,
                  ),
                ),
              ),
            ),
            nodeBuilder: (_, component) {
              final n = component.data!,
                  active = n.id == current,
                  visited = trail.contains(n.id);
              final fg = active
                  ? Colors.white
                  : visited
                  ? _green
                  : n.color;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? _blue
                      : visited
                      ? const Color(0xffe3eee6)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(
                    n.stage == 0 || n.id == 'delivered' || n.id == 'cancelled'
                        ? 32
                        : 10,
                  ),
                  border: Border.all(
                    color: active ? _blue : const Color(0xffacb7ac),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(n.icon, size: 17, color: fg),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: fg,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? Colors.white : pressInk,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Material(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (inspected != null) ...[
                  Text(
                    '${diagram.getComponent(inspected!).data!.title} · ${diagram.getComponent(inspected!).data!.detail}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trail
                            .map((id) => diagram.getComponent(id).data!.title)
                            .join(' → '),
                        maxLines: 2,
                        style: const TextStyle(fontSize: 12, color: pressInk),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final e in events)
                      FilledButton(
                        onPressed: () => _advance(e.to),
                        child: Text(e.label),
                      ),
                    if (events.isEmpty)
                      OutlinedButton(
                        onPressed: _reset,
                        child: const Text('Start another shipment'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
