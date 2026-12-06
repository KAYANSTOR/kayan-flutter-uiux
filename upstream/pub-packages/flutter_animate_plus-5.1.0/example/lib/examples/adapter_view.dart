import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../code_sample.dart';
import '../demo_playback.dart';

class AdapterView extends StatefulWidget {
  const AdapterView({super.key});

  @override
  State<AdapterView> createState() => _AdapterViewState();
}

class _AdapterViewState extends State<AdapterView> {
  final ValueNotifier<double> notifier = ValueNotifier(0);
  final ScrollController scrollController = ScrollController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final playback = DemoPlayback.of(context);
    if ((playback?.playing == false || playback?.staticMode == true) &&
        scrollController.hasClients) {
      scrollController.jumpTo(scrollController.offset);
    }
  }

  @override
  void dispose() {
    notifier.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playback = DemoPlayback.of(context);
    final staticMode =
        playback?.staticMode ?? MediaQuery.disableAnimationsOf(context);
    final enabled = !staticMode && (playback?.playing ?? true);
    Widget driven(
      Widget child,
      Adapter adapter,
      Animate Function(Animate) effects,
    ) => staticMode ? child : effects(child.animate(adapter: adapter));
    final title = driven(
      const Text(
        'Slider driven animation',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      ValueNotifierAdapter(notifier),
      (a) => a
          .blurXY(end: 16, duration: 600.ms)
          .tint(color: const Color(0xFF80DDFF)),
    );
    final rocket = driven(
      const Icon(Icons.rocket_launch, size: 80, color: Color(0xFF80DDFF)),
      ScrollAdapter(scrollController),
      (a) => a
          .scaleXY(end: .5, curve: Curves.easeIn)
          .fadeOut()
          .custom(
            begin: -1,
            builder: (_, value, child) =>
                Align(alignment: Alignment(value, -value), child: child),
          )
          .shake(hz: 3.5, rotation: .15),
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Drag to set progress. Scroll the list to move the rocket. These demos follow your input directly.',
        ),
        const SizedBox(height: 20),
        title,
        AnimatedBuilder(
          animation: notifier,
          builder: (_, __) => Slider(
            value: notifier.value,
            label: '${(notifier.value * 100).round()}%',
            semanticFormatterCallback: (value) =>
                '${(value * 100).round()} percent blur',
            onChanged: enabled ? (value) => notifier.value = value : null,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 320,
          child: Stack(
            children: [
              Positioned.fill(child: Container(color: const Color(0xFF202125))),
              Align(
                alignment: Alignment.topCenter,
                child: driven(
                  Container(
                    height: 64,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x4080DDFF), Color(0x0080DDFF)],
                      ),
                    ),
                  ),
                  ScrollAdapter(scrollController, end: 500),
                  (a) => a.scaleY(alignment: Alignment.topCenter),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: driven(
                  Container(
                    height: 64,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0x4080DDFF), Color(0x0080DDFF)],
                      ),
                    ),
                  ),
                  ScrollAdapter(scrollController, begin: -500),
                  (a) => a.scaleY(alignment: Alignment.bottomCenter, end: 0),
                ),
              ),
              Positioned.fill(
                child: staticMode ? Center(child: rocket) : rocket,
              ),
              ListView.builder(
                controller: scrollController,
                physics: enabled
                    ? const ClampingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                itemCount: 101,
                itemBuilder: (_, index) => Text(
                  index == 0 ? 'Scroll driven animation' : 'item $index',
                  style: const TextStyle(height: 2.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const CodeSample(
          code:
              'text.animate(\n  adapter: ValueNotifierAdapter(notifier),\n).blurXY(end: 16, duration: 600.ms)\n .tint(color: const Color(0xFF80DDFF));',
        ),
      ],
    );
  }
}
