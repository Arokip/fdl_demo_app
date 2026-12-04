import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

import 'task.dart';
import 'studio.dart';
import 'wire_settings.dart';

class WorkflowDemo extends StatefulWidget {
  const WorkflowDemo({super.key});
  @override
  State<WorkflowDemo> createState() => _WorkflowDemoState();
}

class _WorkflowDemoState extends State<WorkflowDemo> {
  late final bool _vertical;
  late final DiagramController<WorkflowTask, void> _controller;
  late final _editing = DiagramEditing<WorkflowTask, void>(_controller);
  late final _detail = DiagramController<WorkflowTask, void>.viewOf(
    _controller,
    canvasConfig: const CanvasConfig(
      initialScale: .65,
      backgroundColor: Color(0xfff1f3fb),
    ),
  );

  bool _map = false;
  bool _second = false;
  bool _multi = false;
  String? _source;
  Size _viewport = Size.zero;
  int _serial = 6;
  String? _selectedWire;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _vertical = MediaQuery.sizeOf(context).width < 700;
    _controller = createWorkflow(vertical: _vertical);
    _editing.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _editing.removeListener(_refresh);
    _editing.dispose();
    _detail.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _select(String id) {
    _selectedWire = null;
    final source = _source;
    if (source != null) {
      if (_controller.canConnect(
        sourceComponentId: source,
        sourcePort: 'out',
        targetComponentId: id,
        targetPort: 'in',
      )) {
        _editing.transaction(() => connectTasks(_controller, source, id));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Choose a different transform or output as the destination.',
            ),
          ),
        );
      }
      setState(() => _source = null);
    }
    _editing.select(id, additive: _multi);
  }

  void _add([String type = 'Transform']) {
    final position =
        _controller.viewportToDiagram(_viewport.center(Offset.zero)) -
        taskSize.center(Offset.zero);
    final id = _controller.addComponent(
      createTask(
        '$type ${++_serial}',
        position,
        type: type,
        vertical: _vertical,
      ),
    );
    _editing.select(id);
  }

  bool get _canStartConnection =>
      _editing.selectedIds.length == 1 &&
      _controller
          .getComponent(_editing.selectedIds.single)
          .ports
          .containsKey('out');

  void _action(String action) {
    switch (action) {
      case 'connect':
        setState(
          () => _source = _source == null ? _editing.selectedIds.single : null,
        );
      case 'source':
        _add('Source');
      case 'output':
        _add('Output');
      case 'layout':
        _editing.transaction(
          () => _controller.applyLayout(const LayeredDiagramLayout()),
        );
        _controller.fitToDiagram(_viewport);
      case 'copy':
        _editing.copySelection();
      case 'paste':
        _editing.paste();
      case 'delete':
        _editing.deleteSelection();
      case 'all':
        _editing.selectAll();
      case 'multi':
        setState(() => _multi = !_multi);
      case 'map':
        setState(() => _map = !_map);
      case 'second':
        setState(() => _second = !_second);
      case 'fit':
        _controller.fitToDiagram(_viewport);
    }
  }

  @override
  Widget build(BuildContext context) => DiagramShortcuts(
    editing: _editing,
    autofocus: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: const Color(0xfff0efe9),
          child: Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('${_controller.components.length} tasks'),
              ),
              if (!_vertical)
                Tooltip(
                  message: 'Add task',
                  child: TextButton.icon(
                    onPressed: _add,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add task'),
                  ),
                )
              else
                IconButton(
                  tooltip: 'Add task',
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                ),
              IconButton(
                tooltip: 'Undo',
                icon: const Icon(Icons.undo),
                onPressed: _editing.canUndo ? _editing.undo : null,
              ),
              IconButton(
                tooltip: 'Redo',
                icon: const Icon(Icons.redo),
                onPressed: _editing.canRedo ? _editing.redo : null,
              ),
              if (!_vertical)
                IconButton(
                  tooltip: 'Connect',
                  icon: Icon(_source == null ? Icons.link : Icons.link_off),
                  onPressed: _canStartConnection
                      ? () => _action('connect')
                      : null,
                ),
              Tooltip(
                message: 'Connector style',
                child: TextButton.icon(
                  icon: const Icon(Icons.gesture, size: 19),
                  label: Text(_vertical ? 'Wires' : 'Connector style'),
                  onPressed: _controller.links.isEmpty
                      ? null
                      : () => editWireSettings(
                          context,
                          _controller,
                          _editing,
                          _controller.links.containsKey(_selectedWire)
                              ? _selectedWire
                              : null,
                        ),
                ),
              ),
              if (!_vertical)
                IconButton(
                  tooltip: 'Fit diagram',
                  onPressed: () => centerBoard(_controller, _viewport),
                  icon: const Icon(Icons.fit_screen_outlined),
                ),
              PopupMenuButton<String>(
                tooltip: 'Editing options',
                onSelected: _action,
                itemBuilder: (_) => [
                  if (_vertical)
                    PopupMenuItem(
                      value: 'connect',
                      enabled: _canStartConnection,
                      child: Text(
                        _source == null
                            ? 'Connect selected task'
                            : 'Cancel connection',
                      ),
                    ),

                  const PopupMenuItem(
                    value: 'source',
                    child: Text('Add source'),
                  ),
                  const PopupMenuItem(
                    value: 'output',
                    child: Text('Add output'),
                  ),
                  const PopupMenuItem(
                    value: 'layout',
                    child: Text('Arrange pipeline'),
                  ),
                  PopupMenuItem(
                    value: 'copy',
                    enabled: _editing.selectedIds.isNotEmpty,
                    child: const Text('Copy selected'),
                  ),
                  PopupMenuItem(
                    value: 'paste',
                    enabled: _editing.canPaste,
                    child: const Text('Paste'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    enabled: _editing.selectedIds.isNotEmpty,
                    child: const Text('Delete selected'),
                  ),
                  const PopupMenuItem(value: 'all', child: Text('Select all')),
                  CheckedPopupMenuItem(
                    value: 'multi',
                    checked: _multi,
                    child: const Text('Multiple selection'),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(value: 'fit', child: Text('Fit diagram')),
                  CheckedPopupMenuItem(
                    value: 'map',
                    checked: _map,
                    child: const Text('Minimap'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'second',
                    checked: _second,
                    child: const Text('Independent view'),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_source != null) const Text('Tap the destination task header.'),
        Expanded(
          child: BoardViewport(
            onOpen: (size) => centerBoard(_controller, size),
            builder: (context, size) {
              _viewport = size;
              return Stack(
                fit: StackFit.expand,
                children: [
                  DiagramEditor<WorkflowTask, void>(
                    controller: _controller,
                    linksOnTop: false,
                    onLinkTap: (id) => setState(() => _selectedWire = id),
                    backgroundBuilder: (_) =>
                        boardGrid(_controller, const Color(0xffcbd3cc)),
                    onCanvasTap: () {
                      _selectedWire = null;
                      _controller.hideAllLinkJoints();
                      _editing.clearSelection();
                      setState(() => _source = null);
                    },
                    onComponentTap: _select,
                    editing: _editing,
                    portHitSize: 44,
                    portBuilder: (_, node, name) =>
                        DiagramPortHandle<WorkflowTask, void>(
                          key: ValueKey('port-${node.id}-$name'),
                          controller: _controller,
                          componentId: node.id,
                          port: name,
                          canStart: name == 'out',
                          canAccept: name == 'in',
                          color: deskStyle(node.data!.desk).ink,
                          diameter: 12,
                          routing: LinkRouting.smooth,
                          linkStyle: workflowLinkStyle.copyWith(
                            color: deskStyle(node.data!.desk).ink,
                          ),
                          semanticLabel: '${node.data!.title} $name port',
                        ),
                    componentBuilder: (_, component) => TaskCard(
                      key: ValueKey(component.id),
                      task: component.data!,
                      type: component.type!,
                      selected: _editing.selectedIds.contains(component.id),
                      onChange: (task) =>
                          _controller.setComponentData(component.id, task),
                    ),
                  ),
                  if (_map)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: DiagramMinimap(
                        controller: _controller,
                        viewportSize: _viewport,
                        size: const Size(132, 90),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (_second)
          SizedBox(
            height: 140,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DiagramEditor<WorkflowTask, void>(
                  controller: _detail,
                  enableDefaultComponentDrag: false,
                  linksOnTop: false,
                  enableDefaultLinkControl: false,
                  enableDefaultJointControl: false,
                  componentBuilder: (_, component) =>
                      Card(child: Center(child: Text(component.data!.title))),
                ),
                const Positioned(
                  left: 8,
                  top: 4,
                  child: IgnorePointer(child: Text('Independent view')),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
