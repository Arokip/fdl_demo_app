import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

class WorkflowTask {
  const WorkflowTask(this.title, {this.done = false});
  final String title;
  final bool done;

  static final codec = JsonCodec<WorkflowTask>(
    encode: (task) => {'title': task.title, 'done': task.done},
    decode: (json) => WorkflowTask(
      json['title'] as String,
      done: json['done'] as bool? ?? false,
    ),
  );
}

const taskSize = Size(232, 150);
const taskInk = Color(0xff174f57);

ComponentData<WorkflowTask> createTask(
  String title,
  Offset position, {
  String? id,
  String type = 'Transform',
}) => ComponentData<WorkflowTask>(
  id: id,
  position: position,
  size: taskSize,
  type: type,
  ports: {
    if (type != 'Output') 'out': Alignment.bottomCenter,
    if (type != 'Source') 'in': Alignment.topCenter,
  },
  data: WorkflowTask(title),
);

DiagramController<WorkflowTask, void> createWorkflow() {
  final controller = DiagramController<WorkflowTask, void>(
    componentDataCodec: WorkflowTask.codec,
    connectionValidator: (source, outPort, target, inPort) =>
        source.id != target.id &&
        source.type != 'Output' &&
        target.type != 'Source' &&
        outPort == 'out' &&
        inPort == 'in',
    canvasConfig: const CanvasConfig(backgroundColor: Color(0xffedf4f5)),
  );
  final brief = controller.addComponent(
    createTask(
      'Read orders',
      const Offset(20, 24),
      id: 'brief',
      type: 'Source',
    ),
  );
  final review = controller.addComponent(
    createTask('Clean rows', const Offset(76, 222), id: 'review'),
  );
  final output = controller.addComponent(
    createTask(
      'Write summary',
      const Offset(26, 420),
      id: 'output',
      type: 'Output',
    ),
  );
  connectTasks(controller, brief, review);
  connectTasks(controller, review, output);
  return controller;
}

const workflowLinkStyle = LinkStyle(
  color: taskInk,
  lineWidth: 2,
  arrowType: ArrowType.pointedArrow,
  arrowSize: 8,
);

void connectTasks(
  DiagramController<WorkflowTask, void> controller,
  String source,
  String target,
) {
  controller.connect(
    sourceComponentId: source,
    targetComponentId: target,
    sourcePort: 'out',
    targetPort: 'in',
    routing: LinkRouting.orthogonal,
    linkStyle: workflowLinkStyle,
  );
}

class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.selected,
    required this.type,
    required this.onChange,
  });
  final WorkflowTask task;
  final bool selected;
  final String type;
  final ValueChanged<WorkflowTask> onChange;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  late final _title = TextEditingController(text: widget.task.title);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (!_focus.hasFocus) _commit();
  }

  void _commit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      _title.text = widget.task.title;
    } else if (title != widget.task.title) {
      widget.onChange(WorkflowTask(title, done: widget.task.done));
    }
  }

  @override
  void didUpdateWidget(TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.title != oldWidget.task.title &&
        _title.text != widget.task.title) {
      _title.text = widget.task.title;
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: widget.selected ? taskInk : const Color(0xffa4bcbe),
        width: widget.selected ? 3 : 1,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.drag_indicator, color: taskInk, size: 20),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  widget.type,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: taskInk,
                  ),
                ),
              ),
            ],
          ),
          TextField(
            controller: _title,
            focusNode: _focus,
            maxLines: 1,
            decoration: const InputDecoration(
              labelText: 'Task title',
              isDense: true,
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _commit(),
          ),
          Row(
            children: [
              Checkbox(
                value: widget.task.done,
                onChanged: (value) => widget.onChange(
                  WorkflowTask(
                    _title.text.trim().isEmpty
                        ? widget.task.title
                        : _title.text.trim(),
                    done: value ?? false,
                  ),
                ),
              ),
              const Text('Done'),
            ],
          ),
        ],
      ),
    ),
  );
}
