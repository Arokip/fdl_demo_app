import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'complex_example/complex_editor.dart';
import 'gallery/benchmark.dart';
import 'gallery/patch_bay.dart';
import 'gallery/lineage.dart';
import 'gallery/dispatch.dart';
import 'gallery/document_exchange.dart';
import 'gallery/workflow.dart';
import 'gallery/studio.dart';
import 'grid_example/grid_editor.dart';
import 'hierarchical_example/hierarchical_editor.dart';
import 'ports_example/ports_editor.dart';
import 'pub_example/pub_editor.dart';
import 'simple_diagram_editor/widget/editor.dart';

void main() => runApp(const MyApp());

typedef _Example = ({
  String path,
  String title,
  String description,
  String guide,
  String file,
  IconData icon,
  Widget body,
});

const _examples = <_Example>[
  (
    path: '/workflow',
    title: 'Workflow editor',
    description:
        'Prepare the morning edition with six connected newsroom tasks.',
    guide:
        'Edit a headline or change a task’s status. Drag between the colored ports on the edges of cards to connect tasks. Drag the middle of a connection to introduce a bend. Tap a connection and use Connector style to change its route, radius, tension or arrowhead. With no connection selected the style applies to every wire. Editing options include layout, undoable commands and an independent view.',
    file: 'gallery/workflow.dart',
    icon: Icons.account_tree_outlined,
    body: WorkflowDemo(),
  ),
  (
    path: '/patch-bay',
    title: 'Audio patch bay',
    description:
        'Patch a virtual studio and follow the signal to the monitors.',
    guide:
        'Tap a module to inspect its gain. Adjust the slider or mute a module and watch the signal levels propagate down its cables. Drag an output jack to the input of a later stage to add a cable. Tap an existing cable to unpatch it. This is a signal-level simulation.',
    file: 'gallery/patch_bay.dart',
    icon: Icons.graphic_eq,
    body: PatchBay(),
  ),
  (
    path: '/lineage',
    title: 'Warehouse lineage',
    description: 'Trace the inputs behind two warehouse reports.',
    guide:
        'Tap a report or model to trace every dataset contributing to it. Its upstream paths retain color. Move a table or drag a connection to reshape its bends.',
    file: 'gallery/lineage.dart',
    icon: Icons.schema_outlined,
    body: LineageDemo(),
  ),
  (
    path: '/state-machine',
    title: 'Dispatch states',
    description: 'Send a shipment through a branching state machine.',
    guide:
        'Advance the shipment with the available actions. Blue paths lead out of the current state and green paths record its history. Tap any state to inspect it. Reset starts a new shipment.',
    file: 'gallery/dispatch.dart',
    icon: Icons.local_shipping_outlined,
    body: DispatchDemo(),
  ),
  (
    path: '/documents',
    title: 'Document exchange',
    description: 'Save a diagram and migrate a legacy file.',
    guide:
        'Save stores this diagram on your device and writes it to the JSON field. Use Open saved to restore it later, or copy the JSON to take it elsewhere. Paste JSON or choose Legacy sample, then tap Load to replace the diagram. Saving again shows the current document format.',
    file: 'gallery/document_exchange.dart',
    icon: Icons.data_object,
    body: DocumentExchange(),
  ),
  (
    path: '/benchmark',
    title: 'Frame benchmark',
    description: 'Measure frame intervals across a 1,000-node graph.',
    guide:
        'Pick a workload and tap Run 5 s. Keep the app in the foreground. Repeat in profile mode on a physical phone for representative results. Stop ends the measurement early.',
    file: 'gallery/benchmark.dart',
    icon: Icons.speed,
    body: BenchmarkDemo(),
  ),
  (
    path: '/editor',
    title: 'Shape editor',
    description: 'Draw with a palette of shapes and link styles.',
    guide:
        'Drag shapes from the palette to the canvas. Select a shape to resize, recolor or connect it. Use the menu and minimap switches to free up space.',
    file: 'simple_diagram_editor/widget/editor.dart',
    icon: Icons.category_outlined,
    body: SimpleDemoEditor(),
  ),
  (
    path: '/pub_example',
    title: 'Starter diagram',
    description: 'Add, move and connect your first nodes.',
    guide:
        'Tap the canvas to add a node. Tap two nodes in sequence to connect them. Drag a node to move it and long press to delete.',
    file: 'pub_example/pub_editor.dart',
    icon: Icons.polyline_outlined,
    body: PubDiagramEditor(),
  ),
  (
    path: '/ports',
    title: 'Ports',
    description: 'Connect components through child ports.',
    guide:
        'Tap the canvas to add a component and use the port switch to show its connection points. Tap two ports to link them.',
    file: 'ports_example/ports_editor.dart',
    icon: Icons.hub_outlined,
    body: PortsDiagramEditor(),
  ),
  (
    path: '/hierarchical',
    title: 'Hierarchy',
    description: 'Move a parent and its children together.',
    guide:
        'Tap the canvas to add nodes. Select a child, tap its add-parent action and select the parent. Drag the parent to move the group.',
    file: 'hierarchical_example/hierarchical_editor.dart',
    icon: Icons.device_hub,
    body: HierarchicalDiagramEditor(),
  ),
  (
    path: '/complex',
    title: 'Widget components',
    description: 'Build components from animated Flutter widgets.',
    guide:
        'Tap the canvas to add a component. Tap two components to connect them. Long press a component to remove it.',
    file: 'complex_example/complex_editor.dart',
    icon: Icons.widgets_outlined,
    body: ComplexDiagramEditor(),
  ),
  (
    path: '/grid',
    title: 'Grid snapping',
    description: 'Snap component edges to a visible grid.',
    guide:
        'Tap the canvas to add a rectangle. Drag it near a grid line and toggle snapping to compare the movement.',
    file: 'grid_example/grid_editor.dart',
    icon: Icons.grid_on,
    body: GridDiagramEditor(),
  ),
];

const _sourceRef = String.fromEnvironment(
  'GALLERY_SOURCE_REF',
  defaultValue: 'HEAD',
);
const _ink = Color(0xff172c46);
const _teal = Color(0xff006c70);

Future<void> _open(BuildContext context, String url) async {
  try {
    if (await launchUrl(Uri.parse(url))) return;
  } catch (_) {
    // Surface platform launch failures in the gallery.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: SelectableText(url)));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Diagram gallery',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: _teal),
      scaffoldBackgroundColor: const Color(0xfff5f8fa),
    ),
    routes: {
      '/': (_) => const HomeScreen(),
      for (final example in _examples)
        example.path: (_) => _ExampleScreen(example),
    },
  );
}

class _ExampleScreen extends StatelessWidget {
  const _ExampleScreen(this.example);
  final _Example example;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: example.path == '/workflow'
          ? const Color(0xfffcfbf7)
          : null,
      toolbarHeight: example.path == '/workflow' ? 78 : kToolbarHeight,
      titleSpacing: 4,
      title: example.path == '/workflow'
          ? const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Morning edition',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Spectral',
                    fontWeight: FontWeight.w600,
                    fontSize: 30,
                    height: 1.13,
                    color: pressInk,
                  ),
                ),
                Text(
                  'Newsroom production board',
                  style: TextStyle(fontSize: 13, color: Color(0xff56645b)),
                ),
              ],
            )
          : Text(example.title),
      actions: [
        IconButton(
          tooltip: 'Instructions',
          icon: const Icon(Icons.help_outline),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(example.title),
              content: Text(example.guide),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'View source',
          icon: const Icon(Icons.code),
          onPressed: () => _open(
            context,
            'https://github.com/Arokip/fdl_demo_app/blob/$_sourceRef/lib/${example.file}',
          ),
        ),
      ],
    ),
    body: SafeArea(child: example.body),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Diagram gallery',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Open a board to explore its connections, move nodes and change the diagram.',
                ),
                const SizedBox(height: 24),
                const _FeaturedBoards(),
                const SizedBox(height: 24),
                _Section(
                  title: 'Editor tools',
                  examples: _examples.skip(4).take(2),
                ),
                const SizedBox(height: 24),
                _Section(
                  title: 'Component examples',
                  examples: _examples.skip(6),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.code),
                      label: const Text('Library source'),
                      onPressed: () => _open(
                        context,
                        'https://github.com/Arokip/flutter_diagram_editor',
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.menu_book_outlined),
                      label: const Text('Package on pub.dev'),
                      onPressed: () => _open(
                        context,
                        'https://pub.dev/packages/diagram_editor',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.examples});
  final String title;
  final Iterable<_Example> examples;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: _ink),
      ),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth >= 700
              ? (constraints.maxWidth - 12) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final item in examples)
                SizedBox(
                  width: width,
                  child: Card(
                    color: Colors.white,
                    margin: EdgeInsets.zero,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Color(0xffd5e0e5)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      leading: Icon(item.icon, color: _teal),
                      title: Text(item.title),
                      subtitle: Text(item.description),
                      trailing: const Icon(Icons.chevron_right, size: 18),
                      onTap: () => Navigator.pushNamed(context, item.path),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

const _previewColors = [
  Color(0xffe6ece3),
  Color(0xff2a3a43),
  Color(0xffe1e9f4),
  Color(0xfff0e9d8),
];

class _FeaturedBoards extends StatelessWidget {
  const _FeaturedBoards();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cols = box.maxWidth < 640 ? 1 : 2;
      final width = (box.maxWidth - 14 * (cols - 1)) / cols;
      return Wrap(
        spacing: 14,
        runSpacing: 12,
        children: [
          for (final (i, item) in _examples.take(4).indexed)
            SizedBox(
              width: width,
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: const BorderSide(color: Color(0xffc7d4d7)),
                ),
                color: Colors.white,
                child: InkWell(
                  onTap: () => Navigator.pushNamed(context, item.path),
                  child: Row(
                    children: [
                      Container(
                        width: width < 450 ? 82 : 108,
                        height: 96,
                        color: _previewColors[i],
                        child: CustomPaint(painter: _BoardPreview(i)),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  color: _ink,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.description,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(right: 11),
                        child: Icon(Icons.north_east, size: 16, color: _ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _BoardPreview extends CustomPainter {
  const _BoardPreview(this.index);
  final int index;
  @override
  void paint(Canvas canvas, Size size) {
    final palette = [
      const [Color(0xff55756f), Color(0xff99615e)],
      const [Color(0xff78d3c4), Color(0xffe7a772)],
      const [Color(0xff546f9b), Color(0xff8a6ea2)],
      const [Color(0xff335b9b), Color(0xff59816e)],
    ][index];
    final positions = <List<Offset>>[
      [
        const Offset(.13, .5),
        const Offset(.47, .25),
        const Offset(.47, .75),
        const Offset(.84, .5),
      ],
      [
        const Offset(.16, .3),
        const Offset(.16, .7),
        const Offset(.84, .31),
        const Offset(.84, .69),
      ],
      [
        const Offset(.15, .26),
        const Offset(.15, .72),
        const Offset(.54, .51),
        const Offset(.86, .51),
      ],
      [
        const Offset(.18, .22),
        const Offset(.46, .51),
        const Offset(.79, .28),
        const Offset(.79, .72),
      ],
    ][index].map((p) => Offset(p.dx * size.width, p.dy * size.height)).toList();
    final wires = [
      [(0, 1), (0, 2), (1, 3), (2, 3)],
      [(0, 3), (1, 2)],
      [(0, 2), (1, 2), (2, 3)],
      [(0, 1), (1, 2), (1, 3)],
    ][index];
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final (a, b) in wires) {
      final s = positions[a], t = positions[b], x = (s.dx + t.dx) / 2;
      pen.color = palette[a % 2];
      final path = Path()..moveTo(s.dx, s.dy);
      if (index == 2) {
        path
          ..lineTo(x, s.dy)
          ..lineTo(x, t.dy)
          ..lineTo(t.dx, t.dy);
      } else {
        path.cubicTo(x, s.dy, x, t.dy, t.dx, t.dy);
      }
      canvas.drawPath(path, pen);
    }
    for (final (i, p) in positions.indexed) {
      final rect = Rect.fromCenter(
        center: p,
        width: index == 1 ? 13 : 15,
        height: index == 1 ? 13 : 11,
      );
      final shape = RRect.fromRectAndRadius(
        rect,
        Radius.circular(index == 1 || index == 3 ? 8 : 2),
      );
      canvas.drawRRect(
        shape,
        Paint()..color = index == 1 ? const Color(0xff31444d) : Colors.white,
      );
      canvas.drawRRect(shape, pen..color = palette[i % 2]);
    }
  }

  @override
  bool shouldRepaint(_BoardPreview old) => old.index != index;
}
