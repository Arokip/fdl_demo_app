import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

import 'task.dart';

class WorkflowDemo extends StatefulWidget {
  const WorkflowDemo({super.key});
  @override
  State<WorkflowDemo> createState() => _WorkflowDemoState();
}

class _WorkflowDemoState extends State<WorkflowDemo> {
  final _controller = createWorkflow();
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
  int _serial = 3;

  @override
  void initState() {
    super.initState();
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
      createTask('$type ${++_serial}', position, type: type),
    );
    _editing.select(id);
  }

  void _action(String action) {
    switch (action) {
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
      children: [
        Material(
          color: Colors.white,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('${_controller.components.length} tasks'),
              ),
              IconButton(
                tooltip: 'Add task',
                icon: const Icon(Icons.add),
                onPressed: _add,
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
              IconButton(
                tooltip: 'Connect',
                icon: Icon(_source == null ? Icons.link : Icons.link_off),
                onPressed:
                    _editing.selectedIds.length == 1 &&
                        _controller
                            .getComponent(_editing.selectedIds.single)
                            .ports
                            .containsKey('out')
                    ? () => setState(
                        () => _source = _source == null
                            ? _editing.selectedIds.single
                            : null,
                      )
                    : null,
              ),
              PopupMenuButton<String>(
                tooltip: 'Editing options',
                onSelected: _action,
                itemBuilder: (_) => [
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(
            _source != null
                ? 'Tap the destination task header.'
                : 'Drag a header to move a task. Drag a port to connect.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              _viewport = box.biggest;
              return Stack(
                fit: StackFit.expand,
                children: [
                  DiagramEditor<WorkflowTask, void>(
                    controller: _controller,
                    linksOnTop: false,
                    enableDefaultLinkControl: false,
                    enableDefaultJointControl: false,
                    onCanvasTap: () {
                      _editing.clearSelection();
                      setState(() => _source = null);
                    },
                    onComponentTap: _select,
                    editing: _editing,
                    componentBuilder: (_, component) => Stack(
                      fit: StackFit.expand,
                      children: [
                        TaskCard(
                          key: ValueKey(component.id),
                          task: component.data!,
                          type: component.type!,
                          selected: _editing.selectedIds.contains(component.id),
                          onChange: (task) =>
                              _controller.setComponentData(component.id, task),
                        ),
                        for (final port in component.ports.entries)
                          Align(
                            alignment: port.value,
                            child: DiagramPortHandle<WorkflowTask, void>(
                              controller: _controller,
                              componentId: component.id,
                              port: port.key,
                              canStart: port.key == 'out',
                              canAccept: port.key == 'in',
                              routing: LinkRouting.orthogonal,
                              linkStyle: workflowLinkStyle,
                              child: Semantics(
                                label:
                                    '${component.data!.title} ${port.key} port',
                                child: Container(
                                  color: Colors.transparent,
                                  width: 44,
                                  height: 40,
                                  child: Align(
                                    alignment: port.value,
                                    child: Icon(
                                      port.key == 'out'
                                          ? Icons.circle
                                          : Icons.circle_outlined,
                                      color: taskInk,
                                      size: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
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
