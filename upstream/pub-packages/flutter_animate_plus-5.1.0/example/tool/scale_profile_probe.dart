// Run: flutter run --profile -t tool/scale_profile_probe.dart -d DEVICE_ID
// One variable changes per case. Frame timings are device-specific observations,
// not a universal FPS score or proof that all text jitter is fixed.
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

void main() => runApp(const MaterialApp(home: ScaleProfileProbe()));

class ScaleProfileProbe extends StatefulWidget {
  const ScaleProfileProbe({super.key});
  @override
  State<ScaleProfileProbe> createState() => _ScaleProfileProbeState();
}

class _ScaleProfileProbeState extends State<ScaleProfileProbe>
    with SingleTickerProviderStateMixin {
  static const period = Duration(milliseconds: 1800);
  late final AnimationController controller;
  final timings = <ui.FrameTiming>[];
  final results = <Map<String, Object>>[];
  final cases = ['native', 'null', 'low', 'medium', 'high'];
  int phase = 0;
  bool collecting = false;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this, duration: period);
    WidgetsBinding.instance.addTimingsCallback(record);
    WidgetsBinding.instance.addPostFrameCallback((_) => run());
  }

  void record(List<ui.FrameTiming> values) {
    if (collecting) timings.addAll(values);
  }

  Future<void> run() async {
    for (var index = 0; index < cases.length; index++) {
      if (!mounted) return;
      setState(() => phase = index);
      controller.value = 0;
      controller.repeat(reverse: true);
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      timings.clear();
      collecting = true;
      await Future<void>.delayed(const Duration(seconds: 3));
      collecting = false;
      if (!mounted) return;
      int percentile(List<int> values, double p) {
        if (values.isEmpty) return 0;
        values.sort();
        return values[((values.length - 1) * p).round()];
      }

      final build = timings.map((f) => f.buildDuration.inMicroseconds).toList();
      final raster = timings
          .map((f) => f.rasterDuration.inMicroseconds)
          .toList();
      final result = <String, Object>{
        'case': cases[index],
        'windowMs': 3000,
        'frames': timings.length,
        'buildP50us': percentile(build, .5),
        'buildP95us': percentile(build, .95),
        'rasterP50us': percentile(raster, .5),
        'rasterP95us': percentile(raster, .95),
      };
      results.add(result);
      debugPrint('SCALE_PROFILE ${jsonEncode(result)}');
    }
    if (!mounted) return;
    controller.stop();
    setState(() => phase = cases.length);
    debugPrint('SCALE_PROFILE_DONE ${jsonEncode(results)}');
  }

  @override
  void dispose() {
    collecting = false;
    WidgetsBinding.instance.removeTimingsCallback(record);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const sample = Text(
      'Aa 0123 · Flutter',
      style: TextStyle(fontSize: 18, color: Colors.black),
    );
    Widget child = sample;
    if (phase == 0) {
      child = AnimatedBuilder(
        animation: controller,
        child: sample,
        builder: (_, child) =>
            Transform.scale(scale: .7 + .7 * controller.value, child: child),
      );
    } else if (phase < cases.length) {
      final quality = <FilterQuality?>[
        null,
        FilterQuality.low,
        FilterQuality.medium,
        FilterQuality.high,
      ][phase - 1];
      child = sample
          .animate(controller: controller, autoPlay: false)
          .scale(
            begin: const Offset(.7, .7),
            end: const Offset(1.4, 1.4),
            duration: period,
            curve: Curves.linear,
            filterQuality: quality,
          );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Scale profile · #149')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(phase < cases.length ? 'Case: ${cases[phase]}' : 'Complete'),
            const Text('0.7 → 1.4 · 1800 ms · same text and position'),
            const Text('1 s warmup + 3 s collection per case'),
            Expanded(child: Center(child: child)),
            SizedBox(
              height: 160,
              child: Column(
                children: [
                  for (final result in results)
                    Text(
                      '${result['case']}: ${result['frames']} frames · raster P95 ${result['rasterP95us']} µs',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
