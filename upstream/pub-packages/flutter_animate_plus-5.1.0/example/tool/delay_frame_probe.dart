// Run in profile mode: flutter run --profile -t tool/delay_frame_probe.dart -d DEVICE
// Counts delivered frame timings and controller notifications during a 1s idle
// window, after a 350ms warmup. It does not measure visual smoothness or FPS.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

void main() => runApp(const MaterialApp(home: DelayFrameProbe()));

class DelayFrameProbe extends StatefulWidget {
  const DelayFrameProbe({super.key});

  @override
  State<DelayFrameProbe> createState() => _DelayFrameProbeState();
}

class _DelayFrameProbeState extends State<DelayFrameProbe> {
  int phase = 0, frames = 0, notifications = 0;
  bool collecting = false;
  final results = <Map<String, Object>>[];
  final names = [
    'static',
    'initial-delay',
    'effect-delay',
    'repeated-effect-delay',
  ];

  void record(List<FrameTiming> timings) {
    if (collecting) frames += timings.length;
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(record);
    WidgetsBinding.instance.addPostFrameCallback((_) => run());
  }

  Future<void> run() async {
    for (var index = 0; index < names.length; index++) {
      if (!mounted) return;
      setState(() => phase = index);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      frames = notifications = 0;
      collecting = true;
      final watch = Stopwatch()..start();
      await Future<void>.delayed(const Duration(seconds: 1));
      collecting = false;
      if (!mounted) return;
      results.add({
        'case': names[index],
        'windowMs': watch.elapsedMilliseconds,
        'deliveredFrameTimings': frames,
        'controllerNotifications': notifications,
      });
      debugPrint('DELAY_PROBE ${jsonEncode(results.last)}');
    }
    if (mounted) setState(() => phase = 4);
    debugPrint('DELAY_PROBE_DONE ${jsonEncode(results)}');
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(record);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const logo = FlutterLogo(size: 180);
    Widget sample = logo;
    if (phase > 0 && phase < 4) {
      sample = logo
          .animate(
            key: ValueKey(phase),
            delay: phase == 1 ? const Duration(seconds: 5) : Duration.zero,
            onInit: (controller) => controller.addListener(() {
              if (collecting) notifications++;
            }),
            onPlay: phase == 3 ? (controller) => controller.repeat() : null,
          )
          .shimmer(
            delay: phase == 1 ? Duration.zero : const Duration(seconds: 5),
            duration: const Duration(seconds: 1),
          );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Delay scheduling probe')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(phase < 4 ? names[phase] : 'Complete'),
            const SizedBox(height: 24),
            sample,
            const SizedBox(height: 24),
            for (final result in results) Text(jsonEncode(result)),
          ],
        ),
      ),
    );
  }
}
