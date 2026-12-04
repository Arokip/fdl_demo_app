import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'complex_example/complex_editor.dart';
import 'gallery/benchmark.dart';
import 'gallery/document_exchange.dart';
import 'gallery/workflow.dart';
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
    description: 'Build a data pipeline with editable task cards.',
    guide:
        'Edit a title or toggle Done inside a task. Drag the card header to move it. Tap a header to select a card. Use the toolbar to add, copy, paste or delete. Drag a filled output port onto a hollow input port, or select a task, tap Connect and tap the destination header. Source tasks only send data. Output tasks only receive it. Open the map to navigate, or open a second view to pan independently.',
    file: 'gallery/workflow.dart',
    icon: Icons.account_tree_outlined,
    body: WorkflowDemo(),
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
      title: Text(example.title),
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
                const Icon(Icons.account_tree_rounded, size: 40, color: _teal),
                const SizedBox(height: 12),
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
                  'Interactive examples for Flutter diagram_editor 2.0.',
                ),
                const SizedBox(height: 24),
                _Section(title: 'Editor tools', examples: _examples.take(3)),
                const SizedBox(height: 24),
                _Section(
                  title: 'Component examples',
                  examples: _examples.skip(3),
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
