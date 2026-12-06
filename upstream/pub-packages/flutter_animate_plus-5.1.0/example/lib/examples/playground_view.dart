// Edit the chain below to try your own animation.
import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import '../demo_playback.dart';
import '../code_sample.dart';

class PlaygroundView extends StatelessWidget {
  const PlaygroundView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 200,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF1B2430),
              borderRadius: BorderRadius.circular(16),
            ),
            child: DemoAnimation(
              repeat: false,
              effects: (a) => a
                  .slideY(duration: 900.ms, curve: Curves.easeOutCubic)
                  .fadeIn(),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Hello, motion.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF80DDFF),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Try your own chain',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Edit PlaygroundView to combine effects, then hot reload. '
            'Use Replay to see the animation from the beginning.',
          ),
          const SizedBox(height: 20),
          const CodeSample(
            code:
                'text.animate()\n  .slideY(duration: 900.ms, curve: Curves.easeOutCubic)\n  .fadeIn();',
          ),
        ],
      ),
    );
  }
}
