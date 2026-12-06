import 'package:flutter/widgets.dart';

/// Keeps an effect's subscription scoped to its mounted widget.
///
/// Controllers supplied by the caller can outlive the animation's subtree.
class EffectListener extends StatefulWidget {
  const EffectListener({
    super.key,
    required this.listenable,
    required this.listener,
    required this.child,
  });

  final Listenable listenable;
  final VoidCallback listener;
  final Widget child;

  @override
  State<EffectListener> createState() => _EffectListenerState();
}

class _EffectListenerState extends State<EffectListener> {
  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(widget.listener);
  }

  @override
  void didUpdateWidget(EffectListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable ||
        oldWidget.listener != widget.listener) {
      oldWidget.listenable.removeListener(oldWidget.listener);
      widget.listenable.addListener(widget.listener);
    }
  }

  @override
  void dispose() {
    widget.listenable.removeListener(widget.listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
