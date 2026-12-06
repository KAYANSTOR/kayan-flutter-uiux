import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../code_sample.dart';
import '../demo_playback.dart';
import '../main.dart';
import '../recipes/visibility_demo.dart';
import '../recipes/playback_recipes.dart';
import '../recipes/sliver_demo.dart';
import '../recipes/implicit_demo.dart';
import '../recipes/advanced_playback_demo.dart';
import '../recipes/repeat_demo.dart';

class InfoView extends StatelessWidget {
  const InfoView({super.key, this.onNavigate});
  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'FLUTTER ANIMATE PLUS',
            style: TextStyle(
              color: Color(0xFF80DDFF),
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 20),
          DemoAnimation(
            effects: (a) => a
                .fadeIn(duration: 1200.ms, curve: Curves.easeOutQuad)
                .slideY(begin: .2)
                .shimmer(color: const Color(0xFF80DDFF)),
            child: const Text(
              'Small code.\nExpressive motion.',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 40,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Choose an effect, inspect its motion, and copy the chain. Pause to hold a frame or replay to start again.',
          ),
          const SizedBox(height: 20),
          const CodeSample(
            code:
                "text.animate()\n  .fadeIn(duration: 1200.ms, curve: Curves.easeOutQuad)\n  .slideY(begin: .2)\n  .shimmer(color: const Color(0xFF80DDFF));",
          ),
          const SizedBox(height: 24),
          Text(
            'Explore the demos',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            leading: const Icon(
              Icons.visibility_outlined,
              color: Color(0xFF80DDFF),
            ),
            title: const Text('Animate on scroll'),
            subtitle: const Text(
              'Trigger an entrance when an item becomes visible.',
            ),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const VisibilityDemo()),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            leading: const Icon(
              Icons.play_circle_outline,
              color: Color(0xFF80DDFF),
            ),
            title: const Text('Playback recipes'),
            subtitle: const Text(
              'Explore controller timing, delayed reverse, and repeating motion.',
            ),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PlaybackRecipesPage(),
              ),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            leading: const Icon(
              Icons.view_stream_outlined,
              color: Color(0xFF80DDFF),
            ),
            title: const Text('Sliver animations'),
            subtitle: const Text('Move and fade whole list or grid sections.'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SliverDemoPage()),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            leading: const Icon(Icons.tune, color: Color(0xFF80DDFF)),
            title: const Text('Implicit animations'),
            subtitle: const Text(
              'Change effect destinations independently, without jumps.',
            ),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ImplicitDemoPage()),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            leading: const Icon(
              Icons.skip_next_outlined,
              color: Color(0xFF80DDFF),
            ),
            title: const Text('Playback controls'),
            subtitle: const Text(
              'Decide startup and compare zero-duration first frames.',
            ),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AdvancedPlaybackDemo(),
              ),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            leading: const Icon(Icons.repeat, color: Color(0xFF80DDFF)),
            title: const Text('Idle repeat'),
            subtitle: const Text(
              'Repeat an animation with a real pause between runs.',
            ),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RepeatDemoPage()),
            ),
          ),
          for (var i = 1; i < FlutterAnimateExample.tabs.length; i++)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              leading: Icon(
                FlutterAnimateExample.tabs[i].icon,
                color: const Color(0xFF80DDFF),
              ),
              title: Text(FlutterAnimateExample.tabs[i].label),
              subtitle: Text(FlutterAnimateExample.tabs[i].description),
              trailing: const Icon(Icons.arrow_forward),
              onTap: onNavigate == null ? null : () => onNavigate!(i),
            ),
        ],
      ),
    ),
  );
}
