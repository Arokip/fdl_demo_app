import 'dart:convert' show JsonEncoder, jsonDecode;

import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'task.dart';
import 'studio.dart';

const _legacy = '''
{
  "components": [
    {
      "id": "legacy-task", "type": "task",
      "position": [24, 24], "size": [180, 80], "min_size": [4, 4],
      "z_order": 0, "parent_id": null, "children_ids": [], "connections": [],
      "dynamic_data": {"title": "Imported task"}
    }
  ],
  "links": []
}''';

class DocumentExchange extends StatefulWidget {
  const DocumentExchange({super.key});
  @override
  State<DocumentExchange> createState() => _DocumentExchangeState();
}

class _DocumentExchangeState extends State<DocumentExchange> {
  static const _savedKey = 'diagram_gallery.document';
  final _diagram = createWorkflow(vertical: true);
  Size _viewport = Size.zero;
  final _json = TextEditingController();
  String _status = 'Save the diagram or load a legacy sample.';

  String _export() => const JsonEncoder.withIndent(
    '  ',
  ).convert(jsonDecode(_diagram.serialize()));

  Future<void> _save() async {
    final text = _export();
    _json.text = text;
    try {
      await SharedPreferencesAsync().setString(_savedKey, text);
      if (mounted) {
        setState(
          () => _status = 'Saved on this device. The JSON is ready to copy.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _status = 'Device storage unavailable. Copy the JSON to keep it.',
        );
      }
    }
  }

  Future<void> _openSaved() async {
    try {
      final text = await SharedPreferencesAsync().getString(_savedKey);
      if (!mounted) return;
      if (text == null) {
        setState(() => _status = 'No diagram saved on this device.');
        return;
      }
      _json.text = text;
      _load();
    } catch (_) {
      if (mounted) setState(() => _status = 'Could not open device storage.');
    }
  }

  void _load() {
    try {
      _diagram.deserialize(_json.text, mode: DiagramImportMode.replace);
      centerBoard(_diagram, _viewport);
      setState(
        () => _status =
            'Loaded ${_diagram.components.length} tasks and ${_diagram.links.length} links.',
      );
    } on FormatException catch (error) {
      setState(() => _status = 'Could not load. ${error.message}');
    }
  }

  @override
  void dispose() {
    _diagram.dispose();
    _json.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final diagram = BoardViewport(
        onOpen: (size) => centerBoard(_diagram, size),
        builder: (_, size) {
          _viewport = size;
          return DiagramEditor<WorkflowTask, void>(
            controller: _diagram,
            linksOnTop: false,
            enableDefaultComponentDrag: true,
            componentBuilder: (_, component) => Card(
              child: Center(child: Text(component.data?.title ?? component.id)),
            ),
          );
        },
      );
      final controls = SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton(onPressed: _save, child: const Text('Save')),
                OutlinedButton(
                  onPressed: _openSaved,
                  child: const Text('Open saved'),
                ),
                OutlinedButton(
                  onPressed: () {
                    _json.text = _legacy;
                    setState(
                      () => _status =
                          'Unversioned sample ready. Tap Load to import it.',
                    );
                  },
                  child: const Text('Legacy sample'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _json,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Diagram JSON',
                border: OutlineInputBorder(),
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.file_open_outlined),
                  onPressed: _load,
                  label: const Text('Load'),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    try {
                      await Clipboard.setData(ClipboardData(text: _json.text));
                      if (mounted) setState(() => _status = 'JSON copied.');
                    } catch (_) {
                      if (mounted) {
                        setState(
                          () =>
                              _status = 'Select the JSON to copy it manually.',
                        );
                      }
                    }
                  },
                  label: const Text('Copy JSON'),
                ),
              ],
            ),
            Text(_status, maxLines: 4, overflow: TextOverflow.ellipsis),
          ],
        ),
      );
      return box.maxWidth >= 740
          ? Row(
              children: [
                Expanded(child: diagram),
                SizedBox(width: 350, child: controls),
              ],
            )
          : Column(
              children: [
                Expanded(child: diagram),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * .58),
                  child: controls,
                ),
              ],
            );
    },
  );
}
