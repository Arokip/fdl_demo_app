import 'dart:math' as math;

import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

const pressInk = Color(0xff243137);
const pressPaper = Color(0xfff6f5f0);

/// Fits the initial document after the canvas has dimensions. A parent's
/// rebuild, inspector tap or keyboard appearance must preserve a manual pan.
class BoardViewport extends StatefulWidget {
  const BoardViewport({super.key, required this.onOpen, required this.builder});
  final ValueChanged<Size> onOpen;
  final Widget Function(BuildContext, Size) builder;

  @override
  State<BoardViewport> createState() => _BoardViewportState();
}

class _BoardViewportState extends State<BoardViewport> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      if (!_ready && !size.isEmpty) {
        _ready = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onOpen(size);
        });
      }
      return widget.builder(context, size);
    },
  );
}

/// Centers a first view without enlarging tiny graphs to the entire window.
void centerBoard<C, L>(DiagramController<C, L> controller, Size size) {
  controller.fitToDiagram(size, padding: size.width < 600 ? 20 : 54);
  final center = size.center(Offset.zero);
  final anchor = controller.viewportToDiagram(center);
  final scale = math.min(controller.canvasScale, 1.2);
  controller.setViewport(position: center - anchor * scale, scale: scale);
}

List<Widget> boardGrid<C, L>(DiagramController<C, L> diagram, Color color) => [
  Positioned.fill(
    child: IgnorePointer(
      child: CustomPaint(
        painter: _Dots(diagram.canvasPosition, diagram.canvasScale, color),
      ),
    ),
  ),
];

class _Dots extends CustomPainter {
  const _Dots(this.origin, this.zoom, this.color);
  final Offset origin;
  final double zoom;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    double gap = 24 * zoom;
    while (gap < 12) {
      gap *= 2;
    }
    final paint = Paint()..color = color;
    for (double y = origin.dy % gap; y < size.height; y += gap) {
      for (double x = origin.dx % gap; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), .85, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) =>
      origin != old.origin || zoom != old.zoom || color != old.color;
}

class BoardHeading extends StatelessWidget {
  const BoardHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.color = pressInk,
    this.paper = Colors.white,
    this.editorial = false,
    this.action,
  });
  final String title;
  final String subtitle;
  final Color color;
  final Color paper;
  final bool editorial;
  final Widget? action;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: paper,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 14, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: editorial ? 'Spectral' : null,
                    color: color,
                    fontSize: editorial ? 32 : 27,
                    height: 1.15,
                    letterSpacing: -.85,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: color.withValues(alpha: .85),
                  ),
                ),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    ),
  );
}
