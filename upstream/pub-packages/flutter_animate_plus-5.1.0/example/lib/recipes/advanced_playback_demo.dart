import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import '../code_sample.dart';

class AdvancedPlaybackDemo extends StatefulWidget {
  const AdvancedPlaybackDemo({super.key});
  @override
  State<AdvancedPlaybackDemo> createState() => _AdvancedPlaybackDemoState();
}

class _AdvancedPlaybackDemoState extends State<AdvancedPlaybackDemo> {
  bool _allowStart = true, _preRender = true;
  int _generation = 0, _sampledGeneration = -1;
  double? _firstOpacity;

  void _sample(BuildContext context, int generation) {
    if (_sampledGeneration == generation) return;
    _sampledGeneration = generation;
    final opacity = context
        .findAncestorWidgetOfExactType<FadeTransition>()!
        .opacity
        .value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _generation == generation) {
        setState(() => _firstOpacity = opacity);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final generation = _generation;
    final sample = Container(
      width: 150,
      height: 90,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(Icons.play_arrow_rounded, size: 40),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playback controls'),
        actions: [
          IconButton(
            tooltip: 'Replay examples',
            icon: const Icon(Icons.replay),
            onPressed: reduced
                ? null
                : () => setState(() {
                    _generation++;
                    _firstOpacity = null;
                  }),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (reduced)
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: Text(
                    'Reduced motion is enabled. Previews remain static.',
                  ),
                ),
              Text(
                'Decide when to start',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Return true or false from onInit to allow or prevent automatic playback. Changing this switch creates a fresh animation.',
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Allow initial playback'),
                value: _allowStart,
                onChanged: reduced
                    ? null
                    : (value) => setState(() {
                        _allowStart = value;
                        _generation++;
                      }),
              ),
              SizedBox(
                height: 150,
                child: Center(
                  child: reduced
                      ? sample
                      : sample
                            .animate(
                              key: ValueKey(('gate', generation)),
                              onInit: (_) {
                                return _allowStart;
                              },
                            )
                            .fade(begin: .25, end: 1, duration: 650.ms)
                            .scaleXY(begin: .75, end: 1),
                ),
              ),
              const CodeSample(
                code:
                    'card.animate(\n  onInit: (controller) { return allowStart; },\n).fade(begin: .25, end: 1).scaleXY(begin: .75, end: 1);',
              ),
              const SizedBox(height: 32),
              Text(
                'Avoid a first-frame flash',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'A fade-out with zero duration can render its final opacity immediately. Callbacks stay deferred. Replay compares the first value seen by the preview.',
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pre-render zero-duration result'),
                value: _preRender,
                onChanged: reduced
                    ? null
                    : (value) => setState(() {
                        _preRender = value;
                        _generation++;
                        _firstOpacity = null;
                      }),
              ),
              SizedBox(
                height: 56,
                child: reduced
                    ? const SizedBox.shrink()
                    : Builder(
                            builder: (context) {
                              _sample(context, generation);
                              return Container(
                                color: Theme.of(context).colorScheme.primary,
                              );
                            },
                          )
                          .animate(
                            key: ValueKey(('instant', generation)),
                            preRenderZeroDuration: _preRender,
                          )
                          .fadeOut(duration: Duration.zero),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  reduced
                      ? 'Preview hidden.'
                      : _firstOpacity == null
                      ? 'Sampling first frame…'
                      : _firstOpacity == 0
                      ? 'First frame: hidden (opacity 0).'
                      : 'First frame: visible (opacity 1).',
                ),
              ),
              const SizedBox(height: 16),
              const CodeSample(
                code:
                    'card.animate(preRenderZeroDuration: true)\n  .fadeOut(duration: Duration.zero);',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
