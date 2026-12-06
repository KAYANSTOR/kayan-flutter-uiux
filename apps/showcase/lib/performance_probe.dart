import 'dart:async';
import 'dart:ui' show FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Local, opt-in measurement; only enabled in a profile build.
class KayanFrameProbe extends StatefulWidget {
  const KayanFrameProbe({super.key, required this.arabic});
  final bool arabic;

  @override
  State<KayanFrameProbe> createState() => _KayanFrameProbeState();
}

class _KayanFrameProbeState extends State<KayanFrameProbe> {
  final _build = <int>[];
  final _raster = <int>[];
  Timer? _timer;
  bool _running = false;
  String? _report;

  String tr(String ar, String en) => widget.arabic ? ar : en;

  void _start() {
    if (_running || !kProfileMode) return;
    _build.clear();
    _raster.clear();
    setState(() {
      _running = true;
      _report = null;
    });
    WidgetsBinding.instance.addTimingsCallback(_receive);
    _timer = Timer(const Duration(seconds: 15), _stop);
  }

  void _receive(List<FrameTiming> frames) {
    if (!_running) return;
    for (final frame in frames) {
      if (_build.length >= 5000) break;
      _build.add(frame.buildDuration.inMicroseconds);
      _raster.add(frame.rasterDuration.inMicroseconds);
    }
  }

  String _percentile(List<int> values, double p) {
    final sorted = List<int>.of(values)..sort();
    final index = (sorted.length * p).ceil().clamp(1, sorted.length).toInt() - 1;
    return (sorted[index] / 1000).toStringAsFixed(2);
  }

  void _stop() {
    if (!_running) return;
    _timer?.cancel();
    WidgetsBinding.instance.removeTimingsCallback(_receive);
    final count = _build.length;
    final report = count < 30
        ? tr('عدد الإطارات غير كافٍ: $count', 'Insufficient frames: $count')
        : 'frames=$count; build p50/p95/p99 ms='
          '${_percentile(_build, .5)}/${_percentile(_build, .95)}/${_percentile(_build, .99)}; '
          'raster p50/p95/p99 ms='
          '${_percentile(_raster, .5)}/${_percentile(_raster, .95)}/${_percentile(_raster, .99)}';
    if (!mounted) return;
    setState(() {
      _running = false;
      _report = report;
    });
    debugPrint('KAYAN_PROFILE: $report');
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_running) WidgetsBinding.instance.removeTimingsCallback(_receive);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!kProfileMode) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OutlinedButton(
        onPressed: _running ? _stop : _start,
        child: Text(_running
          ? tr('إيقاف قياس الإطارات', 'Stop frame capture')
          : tr('قياس الإطارات — 15 ثانية', 'Capture frames — 15 seconds')),
      ),
      if (_report != null) SelectableText(_report!, textDirection: TextDirection.ltr),
    ]);
  }
}
