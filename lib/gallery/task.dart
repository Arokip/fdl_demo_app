import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';

import 'studio.dart';

class WorkflowTask {
  const WorkflowTask(this.title, {this.done = false, this.desk = 'Production'});
  final String title;
  final bool done;
  final String desk;

  WorkflowTask copyWith({String? title, bool? done}) =>
      WorkflowTask(title ?? this.title, done: done ?? this.done, desk: desk);

  static final codec = JsonCodec<WorkflowTask>(
    encode: (task) => {
      'title': task.title,
      'done': task.done,
      'desk': task.desk,
    },
    decode: (json) => WorkflowTask(
      json['title'] as String,
      done: json['done'] as bool? ?? false,
      desk: json['desk'] as String? ?? 'Production',
    ),
  );
}

const taskSize = Size(184, 116);

({Color ink, Color paper, IconData icon}) deskStyle(String desk) =>
    switch (desk) {
      'Reporting' => (
        ink: const Color(0xff345871),
        paper: const Color(0xffdfe9ef),
        icon: Icons.mic_none,
      ),
      'Graphics' => (
        ink: const Color(0xff785178),
        paper: const Color(0xfff0e2ee),
        icon: Icons.photo_outlined,
      ),
      'Copy desk' => (
        ink: const Color(0xff816128),
        paper: const Color(0xfff6eacb),
        icon: Icons.spellcheck,
      ),
      'Press' => (
        ink: const Color(0xff9e4238),
        paper: const Color(0xfff6dfda),
        icon: Icons.print_outlined,
      ),
      _ => (
        ink: const Color(0xff3e6858),
        paper: const Color(0xffdcebe1),
        icon: Icons.article_outlined,
      ),
    };

ComponentData<WorkflowTask> createTask(
  String title,
  Offset position, {
  String? id,
  String type = 'Transform',
  String desk = 'Production',
  bool vertical = false,
  bool done = false,
}) => ComponentData<WorkflowTask>(
  id: id,
  position: position,
  size: taskSize,
  type: type,
  ports: {
    if (type != 'Output')
      'out': vertical ? const Alignment(0, 1.08) : const Alignment(1.05, 0),
    if (type != 'Source')
      'in': vertical ? const Alignment(0, -1.08) : const Alignment(-1.05, 0),
  },
  data: WorkflowTask(title, done: done, desk: desk),
);

DiagramController<WorkflowTask, void> createWorkflow({bool vertical = false}) {
  final controller = DiagramController<WorkflowTask, void>(
    componentDataCodec: WorkflowTask.codec,
    connectionValidator: (s, out, t, input) =>
        s.id != t.id &&
        s.type != 'Output' &&
        t.type != 'Source' &&
        out == 'out' &&
        input == 'in',
    canvasConfig: const CanvasConfig(backgroundColor: pressPaper),
  );
  Offset place(int stage, double track) => vertical
      ? Offset(track * 226, stage * 172)
      : Offset(stage * 248, track * 164);
  controller.batch(() {
    for (final (id, name, desk, type, stage, track, done) in [
      ('brief', 'Story brief', 'Reporting', 'Source', 0, .5, true),
      ('review', 'Field notes', 'Reporting', 'Transform', 1, 0.0, true),
      ('photos', 'Photo edit', 'Graphics', 'Transform', 1, 1.0, false),
      ('copy', 'Copy check', 'Copy desk', 'Transform', 2, 0.0, false),
      ('page', 'Page proof', 'Production', 'Transform', 3, .5, false),
      ('output', 'Send to press', 'Press', 'Output', 4, .5, false),
    ]) {
      controller.addComponent(
        createTask(
          name,
          place(stage, track),
          id: id,
          type: type,
          desk: desk,
          vertical: vertical,
          done: done,
        ),
      );
    }
    for (final (from, to) in [
      ('brief', 'review'),
      ('brief', 'photos'),
      ('review', 'copy'),
      ('photos', 'page'),
      ('copy', 'page'),
      ('page', 'output'),
    ]) {
      connectTasks(controller, from, to);
    }
  });
  return controller;
}

const workflowLinkStyle = LinkStyle(
  color: Color(0xff58776f),
  lineWidth: 2.7,
  arrowType: ArrowType.chevron,
  arrowSize: 10,
  sourceGap: 6,
  targetGap: 8,
  curvature: .43,
  cornerRadius: 16,
);
void connectTasks(
  DiagramController<WorkflowTask, void> controller,
  String source,
  String target,
) => controller.connect(
  sourceComponentId: source,
  targetComponentId: target,
  sourcePort: 'out',
  targetPort: 'in',
  routing: LinkRouting.smooth,
  linkStyle: workflowLinkStyle.copyWith(
    color: deskStyle(controller.getComponent(source).data!.desk).ink,
  ),
);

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
    _focus.addListener(_blur);
  }

  void _blur() {
    if (!_focus.hasFocus) _commit();
  }

  void _commit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      _title.text = widget.task.title;
    } else if (title != widget.task.title) {
      widget.onChange(widget.task.copyWith(title: title));
    }
  }

  @override
  void didUpdateWidget(TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task.title != widget.task.title &&
        _title.text != widget.task.title) {
      _title.text = widget.task.title;
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_blur);
    _focus.dispose();
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = deskStyle(widget.task.desk);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        boxShadow: [
          BoxShadow(
            color: pressInk.withValues(alpha: .13),
            offset: const Offset(0, 3),
            blurRadius: 7,
          ),
        ],
        border: Border.all(
          color: widget.selected ? style.ink : const Color(0xffb5c1ba),
          width: widget.selected ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 10, 9, 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: style.paper,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(style.icon, size: 15, color: style.ink),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.task.desk,
                    style: TextStyle(
                      color: style.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  Icons.drag_indicator,
                  size: 16,
                  color: Color(0xff909b94),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: TextField(
                  controller: _title,
                  focusNode: _focus,
                  maxLines: 1,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.4,
                    fontSize: 19,
                    color: pressInk,
                  ),
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _commit(),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                label: widget.task.done ? 'Mark pending' : 'Mark ready',
                child: InkWell(
                  onTap: () => widget.onChange(
                    widget.task.copyWith(done: !widget.task.done),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.task.done
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 14,
                          color: style.ink,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            widget.task.done ? 'Ready' : 'In progress',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, color: style.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
