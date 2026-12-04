import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

/// Stages all settings until Apply, which makes the style change one undo step.
Future<void> editWireSettings<C, L>(
  BuildContext context,
  DiagramController<C, L> diagram,
  DiagramEditing<C, L> editing,
  String? selectedId,
) async {
  final ids = selectedId == null ? diagram.links.keys.toList() : [selectedId];
  if (ids.isEmpty) return;
  final first = diagram.getLink(ids.first);
  final settings = await showModalBottomSheet<_WireChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _WireSheet(first.routing, first.linkStyle, ids.length),
  );
  if (settings == null || !context.mounted) return;
  editing.transaction(() {
    for (final id in ids.where(diagram.linkExists)) {
      final original = diagram.getLink(id).linkStyle;
      diagram.setLinkRouting(id, settings.routing);
      diagram.setLinkStyle(
        id,
        original.copyWith(
          arrowType: settings.tip,
          cornerRadius: settings.radius,
          curvature: settings.curvature,
        ),
      );
    }
  });
}

typedef _WireChoice = ({
  LinkRouting routing,
  ArrowType tip,
  double radius,
  double curvature,
});

class _WireSheet extends StatefulWidget {
  const _WireSheet(this.routing, this.style, this.count);
  final LinkRouting routing;
  final LinkStyle style;
  final int count;
  @override
  State<_WireSheet> createState() => _WireSheetState();
}

class _WireSheetState extends State<_WireSheet> {
  late LinkRouting route = widget.routing;
  late ArrowType tip = widget.style.arrowType;
  late double radius = widget.style.cornerRadius;
  late double curvature = widget.style.curvature;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.count == 1
                ? 'Style connection'
                : 'Style all ${widget.count} connections',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          SegmentedButton<LinkRouting>(
            segments: const [
              ButtonSegment(value: LinkRouting.direct, label: Text('Direct')),
              ButtonSegment(
                value: LinkRouting.orthogonal,
                label: Text('Elbow'),
              ),
              ButtonSegment(value: LinkRouting.smooth, label: Text('Curve')),
            ],
            selected: {route},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() => route = v.single),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<ArrowType>(
            initialValue: tip,
            decoration: const InputDecoration(
              labelText: 'Arrowhead',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final v in ArrowType.values)
                DropdownMenuItem(
                  value: v,
                  child: Text(
                    v.name.replaceAllMapped(
                      RegExp('[A-Z]'),
                      (m) => ' ${m[0]!.toLowerCase()}',
                    ),
                  ),
                ),
            ],
            onChanged: (v) => setState(() => tip = v!),
          ),
          const SizedBox(height: 12),
          if (route == LinkRouting.smooth) ...[
            Text('Curve tension  ${curvature.toStringAsFixed(2)}'),
            Slider(
              value: curvature.clamp(.1, .9),
              min: .1,
              max: .9,
              divisions: 16,
              onChanged: (v) => setState(() => curvature = v),
            ),
          ] else ...[
            Text('Corner radius  ${radius.round()}'),
            Slider(
              value: radius.clamp(0, 40),
              max: 40,
              divisions: 20,
              onChanged: (v) => setState(() => radius = v),
            ),
          ],
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              routing: route,
              tip: tip,
              radius: radius,
              curvature: curvature,
            )),
            child: const Text('Apply style'),
          ),
        ],
      ),
    ),
  );
}
