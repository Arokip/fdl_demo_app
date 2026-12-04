import 'dart:math' as math;

import 'package:diagram_editor/diagram_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum _Workload { pan, zoom, drag }

class BenchmarkDemo extends StatefulWidget {
  const BenchmarkDemo({super.key});
  @override
  State<BenchmarkDemo> createState() => _BenchmarkDemoState();
}

class _BenchmarkDemoState extends State<BenchmarkDemo>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(seconds: 5);
  static const _focalPoint = Offset(160, 150);
  final _controller = DiagramController<void, void>(
    canvasConfig: const CanvasConfig(backgroundColor: Color(0xffeff6f5)),
  );
  late final _ticker = createTicker(_frame);
  final _intervals = <int>[];
  Duration? _lastFrame;
  _Workload _workload = _Workload.pan;
  String _report = 'Ready';
  bool _running = false;
  bool _culling = true;

  @override
  void initState() {
    super.initState();
    for (var row = 0; row < 25; row++) {
      for (var col = 0; col < 40; col++) {
        final id = 'n${row * 40 + col}';
        _controller.addComponent(
          ComponentData<void>(
            id: id,
            size: const Size(72, 36),
            position: Offset(20.0 + col * 104, 20.0 + row * 64),
          ),
        );
        if (col > 0) {
          _controller.connect(
            sourceComponentId: 'n${row * 40 + col - 1}',
            targetComponentId: id,
          );
        }
      }
    }
  }

  void _start() {
    _controller.resetCanvasView();
    _controller.setComponentPosition('n0', const Offset(20, 20));
    if (_workload != _Workload.drag) {
      _controller.handleCanvasScaleStart(
        ScaleStartDetails(focalPoint: _focalPoint),
      );
    }
    _intervals.clear();
    _lastFrame = null;
    setState(() {
      _running = true;
      _report = 'Measuring…';
    });
    _ticker.start();
  }

  void _frame(Duration elapsed) {
    if (_lastFrame != null) {
      final delta = (elapsed - _lastFrame!).inMicroseconds;
      if (delta > 0) _intervals.add(delta);
    }
    _lastFrame = elapsed;
    final t = math.min(1.0, elapsed.inMicroseconds / _duration.inMicroseconds);
    final wave = (1 - math.cos(t * math.pi * 2)) / 2;
    switch (_workload) {
      case _Workload.pan:
        _controller.handleCanvasScaleUpdate(
          ScaleUpdateDetails(
            focalPoint: _focalPoint + Offset(-2400 * wave, -800 * wave),
          ),
        );
      case _Workload.zoom:
        _controller.handleCanvasScaleUpdate(
          ScaleUpdateDetails(
            focalPoint: _focalPoint,
            scale: 1 - wave * .7,
            pointerCount: 2,
          ),
        );
      case _Workload.drag:
        _controller.setComponentPosition(
          'n0',
          Offset(20 + 260 * wave, 20 + 360 * wave),
        );
    }
    if (elapsed >= _duration) _stop();
  }

  void _stop() {
    _ticker.stop();
    if (_workload != _Workload.drag) {
      _controller.handleCanvasScaleEnd(ScaleEndDetails());
    }
    final sorted = _intervals.toList()..sort();
    String percentile(double p) =>
        (sorted[(sorted.length * p).ceil() - 1] / 1000).toStringAsFixed(1);
    final report = sorted.isEmpty
        ? 'No frame intervals collected.'
        : '${sorted.length} intervals · p50 ${percentile(.5)} ms · p95 ${percentile(.95)} ms · max ${percentile(1)} ms';
    setState(() {
      _running = false;
      _report = report;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Material(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '1,000 nodes · 975 links',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownButton<_Workload>(
                    value: _workload,
                    onChanged: _running
                        ? null
                        : (value) => setState(() => _workload = value!),
                    items: [
                      for (final mode in _Workload.values)
                        DropdownMenuItem(
                          value: mode,
                          child: Text(switch (mode) {
                            _Workload.pan => 'Pan',
                            _Workload.zoom => 'Zoom',
                            _Workload.drag => 'Drag node',
                          }),
                        ),
                    ],
                  ),
                  FilterChip(
                    selected: _culling,
                    label: const Text('Cull offscreen'),
                    onSelected: _running
                        ? null
                        : (value) => setState(() => _culling = value),
                  ),
                  FilledButton(
                    onPressed: _running ? _stop : _start,
                    child: Text(_running ? 'Stop' : 'Run 5 s'),
                  ),
                ],
              ),
              Semantics(liveRegion: true, child: Text(_report)),
              Text(
                '${kIsWeb ? 'Web' : defaultTargetPlatform.name} · ${kReleaseMode
                    ? 'release'
                    : kProfileMode
                    ? 'profile'
                    : 'debug'} · frame intervals',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        child: IgnorePointer(
          ignoring: _running,
          child: DiagramEditor<void, void>(
            controller: _controller,
            cullOffscreen: _culling,
            cullMargin: 128,
            linksOnTop: false,
            enableDefaultComponentDrag: true,
            componentBuilder: (_, component) => DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: const Color(0xffd0eae5),
                border: Border.all(color: const Color(0xff55877f)),
              ),
              child: Center(
                child: Text(component.id, style: const TextStyle(fontSize: 12)),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
