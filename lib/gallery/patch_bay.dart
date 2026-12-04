import 'dart:math' as math;

import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

import 'example_graph.dart';
import 'studio.dart';

const _paper = Color(0xff1b2832),
    _teal = Color(0xff75d2c2),
    _amber = Color(0xffffb577),
    _lilac = Color(0xffb5a9ee);
const _modules = <ExampleNode>[
  (
    id: 'oscillator',
    title: 'Saw oscillator',
    detail: 'VCO • 110 Hz',
    stage: 0,
    lane: 0,
    color: _amber,
    icon: Icons.graphic_eq,
  ),
  (
    id: 'noise',
    title: 'Noise source',
    detail: 'White noise',
    stage: 0,
    lane: 1,
    color: _lilac,
    icon: Icons.grain,
  ),
  (
    id: 'filter',
    title: 'Low-pass',
    detail: 'VCF • 2.4 kHz',
    stage: 1,
    lane: 0,
    color: _amber,
    icon: Icons.tune,
  ),
  (
    id: 'delay',
    title: 'Tape delay',
    detail: 'Echo • 180 ms',
    stage: 1,
    lane: 1,
    color: _lilac,
    icon: Icons.av_timer,
  ),
  (
    id: 'mix',
    title: 'Bus mixer',
    detail: 'Two channels',
    stage: 2,
    lane: .5,
    color: _teal,
    icon: Icons.equalizer,
  ),
  (
    id: 'monitor',
    title: 'Monitors',
    detail: 'Stereo out',
    stage: 3,
    lane: 0,
    color: _teal,
    icon: Icons.speaker_outlined,
  ),
  (
    id: 'print',
    title: 'Tape print',
    detail: 'Record bus',
    stage: 3,
    lane: 1,
    color: _lilac,
    icon: Icons.album_outlined,
  ),
];
const _wires = <ExampleEdge>[
  ('oscillator', 'filter'),
  ('noise', 'delay'),
  ('filter', 'mix'),
  ('delay', 'mix'),
  ('mix', 'monitor'),
  ('mix', 'print'),
];

class PatchBay extends StatefulWidget {
  const PatchBay({super.key});
  @override
  State<PatchBay> createState() => _PatchBayState();
}

class _PatchBayState extends State<PatchBay> {
  late final DiagramController<ExampleNode, void> diagram;
  bool ready = false;
  String selected = 'oscillator';
  final muted = <String>{};
  final gain = {for (final n in _modules) n.id: .8};
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ready) return;
    ready = true;
    diagram = exampleGraph(
      nodes: _modules,
      edges: _wires,
      vertical: MediaQuery.sizeOf(context).width < 700,
      nodeSize: const Size(166, 112),
      paper: _paper,
      routing: LinkRouting.smooth,
      arrow: ArrowType.none,
      allowNewEdges: true,
    );
    diagram.documentChanges.addListener(_refresh);
  }

  Future<void> _inspectCable(String id) async {
    final cable = diagram.getLink(id);
    final source = diagram.getComponent(cable.sourceComponentId).data!.title;
    final target = diagram.getComponent(cable.targetComponentId).data!.title;
    final remove = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$source → $target',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.link_off),
                label: const Text('Unpatch cable'),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && remove == true && diagram.linkExists(id)) {
      diagram.removeLink(id);
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    diagram.documentChanges.removeListener(_refresh);
    diagram.dispose();
    super.dispose();
  }

  Map<String, double> get levels {
    final result = <String, double>{};
    for (final n in _modules) {
      final incoming = diagram.links.values.where(
        (l) => l.targetComponentId == n.id,
      );
      final input = incoming.isEmpty
          ? (n.stage == 0 ? 1.0 : 0.0)
          : incoming.fold<double>(
                  0,
                  (total, l) => total + (result[l.sourceComponentId] ?? 0),
                ) /
                incoming.length;
      result[n.id] = muted.contains(n.id) ? 0 : gain[n.id]! * input;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final values = levels;
    final active = diagram.getComponent(selected).data!;
    return Column(
      children: [
        const BoardHeading(
          title: 'Signal room',
          subtitle: 'Modular patch · Signal-level simulation',
          color: Colors.white,
          paper: _paper,
        ),
        Expanded(
          child: ExampleBoard(
            diagram: diagram,
            onCable: _inspectCable,
            grid: const Color(0xff3d5059),
            onNode: (id) => setState(() => selected = id),
            portBuilder: (_, node, port) =>
                DiagramPortHandle<ExampleNode, void>(
                  canStart: port == 'out',
                  canAccept: port == 'in',
                  routing: LinkRouting.smooth,
                  semanticLabel: '${node.data!.title} $port jack',
                  color: node.data!.color,
                  linkStyle: LinkStyle(
                    color: node.data!.color,
                    lineWidth: 3,
                    curvature: .45,
                  ),
                  builder: (_, state) => Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: state == DiagramPortState.accepted
                            ? Colors.white
                            : _paper,
                        border: Border.all(width: 3, color: node.data!.color),
                      ),
                      child: const SizedBox.square(dimension: 10),
                    ),
                  ),
                ),
            nodeBuilder: (_, component) {
              final n = component.data!;
              return Container(
                padding: const EdgeInsets.fromLTRB(13, 10, 13, 9),
                decoration: BoxDecoration(
                  color: const Color(0xff2a3b46),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: selected == n.id ? n.color : const Color(0xff52636b),
                    width: selected == n.id ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(n.icon, color: n.color, size: 17),
                        const Spacer(),
                        const Icon(
                          Icons.circle,
                          size: 4,
                          color: Color(0xff96a9b0),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      n.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      n.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xffc7d7da),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 9),
                    CustomPaint(
                      size: const Size(double.infinity, 8),
                      painter: _Meter(values[n.id]!, n.color),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Material(
          color: const Color(0xff243540),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          active.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Gain ${(gain[selected]! * 100).round()}%',
                          style: const TextStyle(
                            color: Color(0xffbfcdd2),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      semanticFormatterCallback: (v) =>
                          '${(v * 100).round()} percent',
                      activeColor: active.color,
                      value: gain[selected]!,
                      onChanged: (v) => setState(() => gain[selected] = v),
                    ),
                  ),
                  IconButton(
                    color: active.color,
                    tooltip: muted.contains(selected)
                        ? 'Unmute $selected'
                        : 'Mute $selected',
                    onPressed: () => setState(() {
                      if (!muted.remove(selected)) muted.add(selected);
                    }),
                    icon: Icon(
                      muted.contains(selected)
                          ? Icons.volume_off_outlined
                          : Icons.volume_up_outlined,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Meter extends CustomPainter {
  const _Meter(this.level, this.color);
  final double level;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    const steps = 16;
    final w = size.width / steps;
    final paint = Paint();
    for (var i = 0; i < steps; i++) {
      paint.color = i < (level * steps).round()
          ? color
          : const Color(0xff43555e);
      canvas.drawRect(
        Rect.fromLTWH(i * w, 0, math.max(1, w - 2), size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Meter old) => old.level != level || old.color != color;
}
