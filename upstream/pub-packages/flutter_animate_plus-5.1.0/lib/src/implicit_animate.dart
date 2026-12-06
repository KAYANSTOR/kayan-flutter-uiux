import 'dart:async';

import 'package:flutter/widgets.dart';

import '../flutter_animate.dart';

/// Animates changes to the endpoints of Fade, Scale, Slide and Move effects.
///
/// Each effect has an independent clock. A changed `end` transitions from the
/// currently displayed value; `begin` is used only when the chain is mounted.
/// Effects are matched by position and exact type. Changing the chain's length
/// or types resets the whole chain. Use a new key to reset an unchanged shape.
///
/// This is an opt-in alternative to [Animate], without timeline controls.
/// Unsupported effects and `reverseCurve` throw [ArgumentError]. Reduced motion
/// from MediaQuery applies endpoints immediately and cancels pending delays.
// ignore: must_be_immutable
class ImplicitAnimate extends StatefulWidget
    with AnimateManager<ImplicitAnimate> {
  ImplicitAnimate({super.key, required this.child, List<Effect>? effects}) {
    if (effects != null) addEffects(effects);
  }

  final Widget child;
  final List<Effect> _effects = [];

  @override
  ImplicitAnimate addEffect(Effect effect) {
    _effects.add(effect);
    return this;
  }

  @override
  State<ImplicitAnimate> createState() => _ImplicitAnimateState();
}

extension ImplicitAnimateWidgetExtensions on Widget {
  /// Wraps this widget in [ImplicitAnimate]. Only Fade, Scale, Slide and Move
  /// effects are supported; existing shorthand extensions construct those types.
  @widgetFactory
  ImplicitAnimate animateImplicitly({Key? key, List<Effect>? effects}) =>
      ImplicitAnimate(key: key, effects: effects, child: this);
}

class _ImplicitAnimateState extends State<ImplicitAnimate>
    with TickerProviderStateMixin {
  final List<_ImplicitSlot> _slots = [];

  // These four bindings never read owner. This descriptor is never mounted and
  // therefore owns no ticker; EffectEntry's public owner contract stays intact.
  final Animate _owner = Animate(autoPlay: false, child: const SizedBox());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ImplicitAnimate oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    // Resolve and validate the entire next chain before touching any live slot.
    final configurations = _resolve(
      widget._effects,
      AnimateDefaults.maybeOf(context),
    );
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final sameShape =
        configurations.length == _slots.length &&
        List.generate(_slots.length, (i) => i).every(
          (i) =>
              configurations[i].effect.runtimeType ==
              _slots[i].configuration.effect.runtimeType,
        );
    if (!sameShape) {
      for (final slot in _slots) {
        slot.dispose();
      }
      _slots.clear();
      for (final configuration in configurations) {
        _slots.add(_ImplicitSlot(configuration, this, reduced));
      }
    } else {
      for (var i = 0; i < _slots.length; i++) {
        _slots[i].update(configurations[i], reduced);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.child;
    for (final slot in _slots) {
      child = slot.build(context, child, _owner);
    }
    return child;
  }

  @override
  void dispose() {
    for (final slot in _slots) {
      slot.dispose();
    }
    super.dispose();
  }
}

List<_ImplicitConfiguration> _resolve(
  List<Effect> effects,
  AnimateDefaultsData? defaults,
) {
  var duration = defaults?.duration ?? Animate.defaultDuration;
  var delay = defaults?.delay ?? Duration.zero;
  var curve = defaults?.curve ?? Animate.defaultCurve;
  final result = <_ImplicitConfiguration>[];
  for (final effect in effects) {
    final type = effect.runtimeType;
    if (type != FadeEffect &&
        type != ScaleEffect &&
        type != SlideEffect &&
        type != MoveEffect) {
      throw ArgumentError(
        'ImplicitAnimate supports exactly FadeEffect, '
        'ScaleEffect, SlideEffect and MoveEffect; received $type. '
        'Use Animate for other effects.',
      );
    }
    duration = effect.duration ?? duration;
    delay = effect.delay ?? delay;
    curve = effect.curve ?? curve;
    if (duration.isNegative || delay.isNegative) {
      throw ArgumentError(
        'ImplicitAnimate duration and delay must be nonnegative.',
      );
    }
    if (effect.reverseCurve != null || defaults?.reverseCurve != null) {
      throw ArgumentError(
        'ImplicitAnimate does not support reverseCurve. '
        'Every new endpoint uses curve in the forward direction.',
      );
    }
    for (final value in [effect.begin, effect.end]) {
      final valid = value is double
          ? value.isFinite && value >= 0 && value <= 1
          : value is Offset && value.dx.isFinite && value.dy.isFinite;
      if (!valid) {
        throw ArgumentError(
          'ImplicitAnimate requires finite endpoints '
          '(FadeEffect endpoints must be between 0 and 1).',
        );
      }
    }
    result.add(_ImplicitConfiguration(effect, duration, delay, curve));
  }
  return result;
}

class _ImplicitConfiguration {
  const _ImplicitConfiguration(
    this.effect,
    this.duration,
    this.delay,
    this.curve,
  );
  final Effect effect;
  final Duration duration, delay;
  final Curve curve;

  Effect copy(Object begin, Object end) {
    final source = effect;
    if (source.runtimeType == FadeEffect) {
      return FadeEffect(begin: begin as double, end: end as double);
    }
    if (source.runtimeType == ScaleEffect) {
      final scale = source as ScaleEffect;
      return ScaleEffect(
        begin: begin as Offset,
        end: end as Offset,
        alignment: scale.alignment,
        filterQuality: scale.filterQuality,
        transformHitTests: scale.transformHitTests,
      );
    }
    if (source.runtimeType == SlideEffect) {
      return SlideEffect(begin: begin as Offset, end: end as Offset);
    }
    return MoveEffect(
      begin: begin as Offset,
      end: end as Offset,
      transformHitTests: (source as MoveEffect).transformHitTests,
    );
  }
}

class _ImplicitSlot {
  _ImplicitSlot(this.configuration, TickerProvider vsync, bool reduced)
    : controller = AnimationController(
        vsync: vsync,
        animationBehavior: AnimationBehavior.preserve,
      ),
      _begin = configuration.effect.begin as Object,
      _end = configuration.effect.end as Object,
      _curve = configuration.curve {
    _start(reduced);
  }

  _ImplicitConfiguration configuration;
  final AnimationController controller;
  Object _begin, _end;
  Curve _curve;
  Timer? _timer;
  bool _disposed = false;

  Object get _current {
    final t = _curve.transform(controller.value);
    if (_begin is double) {
      return (_begin as double) + ((_end as double) - (_begin as double)) * t;
    }
    return Offset.lerp(_begin as Offset, _end as Offset, t)!;
  }

  void update(_ImplicitConfiguration next, bool reduced) {
    final end = next.effect.end as Object;
    final changed = end != _end;
    if (changed) _begin = _current; // Sample the old curve before replacing it.
    configuration = next;
    if (changed) {
      _end = end;
      _start(reduced);
    } else if (reduced) {
      _settle();
    }
  }

  void _settle() {
    _timer?.cancel();
    _timer = null;
    controller.stop();
    _begin = _end;
    controller.value = 1;
  }

  void _start(bool reduced) {
    _timer?.cancel();
    _timer = null;
    controller.stop();
    controller.duration = configuration.duration;
    _curve = configuration.curve;
    if (reduced || _begin == _end) {
      _settle();
      return;
    }
    controller.value = 0;
    if (configuration.delay == Duration.zero) {
      _play();
    } else {
      _timer = Timer(configuration.delay, () {
        _timer = null;
        if (!_disposed) _play();
      });
    }
  }

  void _play() {
    if (controller.duration == Duration.zero) {
      controller.value = 1;
    } else {
      controller.forward();
    }
  }

  Widget build(BuildContext context, Widget child, Animate owner) {
    final effect = configuration.copy(_begin, _end);
    return effect.build(
      context,
      child,
      controller,
      EffectEntry(
        effect: effect,
        delay: Duration.zero,
        duration: controller.duration!,
        curve: _curve,
        owner: owner,
      ),
    );
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    controller.dispose();
  }
}
