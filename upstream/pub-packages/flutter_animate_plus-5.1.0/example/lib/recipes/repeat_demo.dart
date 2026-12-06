import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../code_sample.dart';

void main() => runApp(const MaterialApp(home: RepeatDemoPage()));

class RepeatDemoPage extends StatefulWidget {
  const RepeatDemoPage({super.key});

  @override
  State<RepeatDemoPage> createState() => _RepeatDemoPageState();
}

class _RepeatDemoPageState extends State<RepeatDemoPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  final repeat = RepeatAdapter(pause: 1.seconds, reverse: true);
  bool running = true;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this, duration: 800.ms);
  }

  @override
  void dispose() {
    repeat.detach();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final colors = Theme.of(context).colorScheme;
    final tile = Container(
      key: const ValueKey('repeat-tile'),
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Icon(
        Icons.auto_awesome,
        size: 48,
        color: colors.onPrimaryContainer,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Repeating with pauses')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Move, rest, return',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            const Text(
              'Each movement takes 800 ms. The tile then rests for one second before changing direction.',
            ),
            SizedBox(
              height: 200,
              child: Center(
                child: reducedMotion
                    ? tile
                    : tile
                          .animate(
                            controller: controller,
                            autoPlay: false,
                            adapter: running ? repeat : null,
                          )
                          .moveX(
                            begin: -48,
                            end: 48,
                            duration: 800.ms,
                            curve: Curves.easeInOut,
                          ),
              ),
            ),
            Text(
              reducedMotion
                  ? 'Reduced motion: a still preview.'
                  : !running
                  ? 'Paused. Restart begins a new sequence.'
                  : '800 ms moving · 1 s resting',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Center(
              child: FilledButton.icon(
                onPressed: reducedMotion
                    ? null
                    : () => setState(() => running = !running),
                icon: Icon(running ? Icons.pause : Icons.replay),
                label: Text(running ? 'Pause' : 'Restart'),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'The pause holds the last position. Restart returns to the beginning; it does not resume a partly completed movement.',
            ),
            const SizedBox(height: 16),
            const CodeSample(
              code: '''// Keep this adapter in State.
final repeat = RepeatAdapter(
  pause: const Duration(seconds: 1),
  reverse: true,
);

child.animate(adapter: repeat).moveX(
  begin: -48,
  end: 48,
  duration: const Duration(milliseconds: 800),
  curve: Curves.easeInOut,
);''',
            ),
          ],
        ),
      ),
    );
  }
}
