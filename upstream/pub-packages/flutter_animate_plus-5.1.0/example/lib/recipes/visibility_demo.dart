import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Example integration, deliberately outside the library's dependencies.
/// History belongs to the list owner so lazy disposal does not reset it.
class VisibilityDemo extends StatefulWidget {
  const VisibilityDemo({super.key});

  @override
  State<VisibilityDemo> createState() => _VisibilityDemoState();
}

class _VisibilityDemoState extends State<VisibilityDemo> {
  final seen = <Object>{};

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Animate on scroll')),
    body: ListView.builder(
      itemCount: 41,
      padding: const EdgeInsets.all(20),
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 20),
            child: Text(
              'Scroll to reveal each card. Return to a card and it '
              'stays visible: its identity is remembered for this visit. '
              'Reduced motion shows all cards without animation.',
            ),
          );
        }
        return OnceVisible(
          key: ValueKey(index),
          id: index,
          history: seen,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Card $index',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text('One entrance. No replay when you scroll back.'),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Triggers once at 20% geometric visibility. The detector does not account for
/// covering widgets or opacity; it belongs outside the animated child.
/// Use stable item keys and retain [history] across lazy item destruction.
class OnceVisible extends StatefulWidget {
  const OnceVisible({
    super.key,
    required this.id,
    required this.history,
    required this.child,
    this.onPlayed,
  });

  final Object id;
  final Set<Object> history;
  final Widget child;
  final VoidCallback? onPlayed;

  @override
  State<OnceVisible> createState() => _OnceVisibleState();
}

class _OnceVisibleState extends State<OnceVisible> {
  final detectorKey = UniqueKey();
  late final bool seenAtMount = widget.history.contains(widget.id);
  late bool started = seenAtMount;
  AnimationController? controller;
  bool hadReducedMotion = false;

  void visible(VisibilityInfo info) {
    if (!mounted || started || info.visibleFraction < 0.2) return;
    widget.history.add(widget.id);
    setState(() => started = true);
    if (!MediaQuery.disableAnimationsOf(context)) {
      controller?.forward();
      widget.onPlayed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    hadReducedMotion = hadReducedMotion || reduced;
    return VisibilityDetector(
      key: detectorKey,
      onVisibilityChanged: visible,
      child: IgnorePointer(
        ignoring: !reduced && !started,
        child: ExcludeSemantics(
          excluding: !reduced && !started,
          child: reduced
              ? widget.child
              : widget.child
                    .animate(
                      autoPlay: false,
                      value: (seenAtMount || (hadReducedMotion && started))
                          ? 1
                          : 0,
                      onInit: (value) {
                        controller = value;
                        // A runtime change from reduced motion must not hide seen items.
                        if (started) value.value = 1;
                      },
                    )
                    .fadeIn(duration: const Duration(milliseconds: 350))
                    .moveY(begin: 20, end: 0, curve: Curves.easeOut),
        ),
      ),
    );
  }
}
