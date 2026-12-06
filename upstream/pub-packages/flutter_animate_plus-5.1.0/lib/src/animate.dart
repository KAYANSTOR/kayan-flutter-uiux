import 'dart:async';

import 'package:flutter/widgets.dart';
import 'warn.dart';
import '../flutter_animate.dart';

/// The Flutter Animate Plus library makes adding beautiful animated effects to your widgets
/// simple. It supports both a declarative and chained API. The latter is exposed
/// via the `Widget.animate` extension, which simply wraps the widget in `Animate`.
///
/// ```
/// // declarative:
/// Animate(child: foo, effects: [FadeEffect(), ScaleEffect()])
///
/// // chained API:
/// foo.animate().fade().scale() // equivalent to above
/// ```
///
/// Effects are always run in parallel (ie. the fade and scale effects in the
/// example above would be run simultaneously), but you can apply delays to
/// offset them or run them in sequence.
///
/// All effects classes are immutable, and can be shared between `Animate`
/// instances, which lets you create libraries of effects to reuse throughout
/// your app.
///
/// ```
/// List<Effect> transitionIn = [
///   FadeEffect(duration: 100.ms, curve: Curves.easeOut),
///   ScaleEffect(begin: 0.8, curve: Curves.easeIn)
/// ];
/// // then:
/// Animate(child: foo, effects: transitionIn)
/// // or:
/// foo.animate(effects: transitionIn)
/// ```
///
/// Effects inherit some of their properties (delay, duration, curve) from the
/// previous effect if unspecified. So in the examples above, the scale will use
/// the same duration as the fade that precedes it. All effects have
/// reasonable defaults, so they can be used simply: `foo.animate().fade()`
///
/// Note that all effects are composed together, not run sequentially. For example,
/// the following would not fade in myWidget, because the fadeOut effect would still be
/// applying an opacity of 0:
///
/// ```
/// myWidget.animate().fadeOut(duration: 200.ms).fadeIn(delay: 200.ms)
/// ```
///
/// See [SwapEffect] for one approach to work around this.

// ignore: must_be_immutable
class Animate extends StatefulWidget with AnimateManager<Animate> {
  /// Default duration for effects.
  static Duration defaultDuration = const Duration(milliseconds: 300);

  /// Default curve for effects.
  static Curve defaultCurve = Curves.linear;

  /// If true, then animations will automatically restart whenever a hot reload
  /// occurs. This is useful for testing animations quickly during development.
  ///
  /// You can get similar results for an individual animation by passing it a
  /// [UniqueKey], which will cause it to restart each time it is rebuilt.
  ///
  /// ```
  /// myWidget.animate(key: UniqueKey()).fade()
  /// ```
  static bool restartOnHotReload = false;

  /// Widget types to reparent, mapped to a method that handles that type. This is used
  /// to make it easy to work with widgets that require specific parents. For example,
  /// the [Positioned] widget, which needs its immediate parent to be a [Stack].
  ///
  /// Handles [Flexible], [Positioned], and [Expanded] by default, but you can add additional
  /// handlers as appropriate. Example, this would add support for a hypothetical
  /// "AlignPositioned" widget, that has an `alignment` property.
  ///
  /// ```
  /// Animate.reparentTypes[AlignPositioned] = (parent, child) {
  ///   AlignPositioned o = parent as AlignPositioned;
  ///   return AlignPositioned(alignment: o.alignment, child: child);
  /// }
  /// ```
  static Map reparentTypes = <Type, ReparentChildBuilder>{
    Flexible: (parent, child) {
      Flexible o = parent as Flexible;
      return Flexible(key: o.key, flex: o.flex, fit: o.fit, child: child);
    },
    Positioned: (parent, child) {
      Positioned o = parent as Positioned;
      return Positioned(
        key: o.key,
        left: o.left,
        top: o.top,
        right: o.right,
        bottom: o.bottom,
        width: o.width,
        height: o.height,
        child: child,
      );
    },
    Expanded: (parent, child) {
      Expanded o = parent as Expanded;
      return Expanded(key: o.key, flex: o.flex, child: child);
    },
  };

  /// Creates an Animate instance that will manage a list of effects and apply
  /// them to the specified child.
  Animate({
    super.key,
    this.child = const SizedBox.shrink(),
    List<Effect>? effects,
    this.onInit,
    this.onPlay,
    this.onComplete,
    bool? autoPlay,
    Duration? delay,
    this.controller,
    this.adapter,
    this.value,
    this.target,
    this.preRenderZeroDuration = false,
  }) : autoPlay = autoPlay ?? true,
       delay = delay ?? Duration.zero {
    // autoPlay can be driven by state. Keeping onPlay and delay configured
    // while playback is disabled is a valid declarative setup.
    warn(
      controller == null || onInit == null,
      'Animate.onInit is not called when used with Animate.controller',
    );
    if (this.delay != Duration.zero) {
      String s = "Animate.delay has no effect when used with";
      warn(adapter == null, '$s Animate.adapter');
      warn(target == null, '$s Animate.target');
      warn(value == null, '$s Animate.value');
    }
    _entries = [];
    if (effects != null) addEffects(effects);
  }

  /// The widget to apply animated effects to.
  final Widget child;

  /// Called immediately after the controller is fully initialized, before
  /// the [Animate.delay] or the animation starts playing (see: [onPlay]).
  /// This is not called if an external [controller] is provided.
  /// Returning a bool overrides initial automatic playback: `false` prevents
  /// it, and `true` enables it even when [autoPlay] is false. A void callback,
  /// null, or any other result leaves [autoPlay] unchanged. Async results are
  /// not awaited. This decision lasts for the internal controller's lifetime
  /// until [autoPlay] explicitly changes; ordinary rebuilds and hot reload do
  /// not call [onInit] again. A new internal controller makes a new decision.
  /// Targets, adapters, and manual controller playback remain independent.
  ///
  /// For example, this would pause the animation at its halfway point, and
  /// save a reference to the controller so it can be started later.
  /// ```
  /// foo.animate(
  ///   autoPlay: false,
  ///   onInit: (controller) {
  ///     controller.value = 0.5;
  ///     _myController = controller;
  ///   }
  /// ).slideY()
  /// ```
  final AnimateInitCallback? onInit;

  /// Called when the animation begins playing (ie. after [Animate.delay],
  /// immediately after [AnimationController.forward] is called).
  /// Provides an opportunity to manipulate the [AnimationController]
  /// (ex. to loop, reverse, stop, etc). This is not called when effective
  /// automatic playback is disabled by [autoPlay] or [onInit].
  ///
  /// For example, this would pause the animation at its start:
  /// ```
  /// foo.animate(
  ///   onPlay: (controller) => controller.stop()
  /// ).fadeIn()
  /// ```
  /// This would loop the animation, reversing it on each loop:
  /// ```
  /// foo.animate(
  ///   onPlay: (controller) => controller.repeat(reverse: true)
  /// ).fadeIn()
  /// ```
  final AnimateCallback? onPlay;

  /// Called when all effects complete. Provides an opportunity to
  /// manipulate the [AnimationController] (ex. to loop, reverse, etc).
  final AnimateCallback? onComplete;

  /// Setting [autoPlay] to `false` prevents the animation from automatically
  /// starting its controller (ie. calling [AnimationController.forward]).
  /// Updating it to `false` stops automatic playback; updating it to `true`
  /// restarts playback from [value] or zero. An [adapter] or [target] continues
  /// to control playback independently of this setting.
  /// It is valid to keep [onPlay] configured while playback is disabled, for
  /// example to start a repeating animation when this becomes `true`.
  /// An [onInit] bool result overrides the initial setting. Explicitly changing
  /// this property replaces that decision; rebuilding with the same value does
  /// not. Imperative controller calls are never vetoed by this setting.
  final bool autoPlay;

  /// Opts into rendering the final effect values on the first frame when the
  /// entire automatic animation has zero duration and no initial delay.
  /// Playback and callbacks still start asynchronously, after effect listeners
  /// have mounted. The controller itself is not advanced during build.
  ///
  /// Explicit value/target, adapters, external controllers and a nonzero value
  /// or active controller supplied by onInit retain their initial state. The
  /// effective autoPlay decision (including onInit's return value) is respected.
  /// Effects must use EffectEntry.buildAnimation to participate in pre-rendering;
  /// a custom effect reading the controller directly sees its real value.
  final bool preRenderZeroDuration;

  /// Defines a delay before the animation is started. Unlike [Effect.delay],
  /// this is not a part of the overall animation, and only runs once if the
  /// animation is looped. [onPlay] is called after this delay.
  /// This applies to initial automatic playback (and hot-reload restarts);
  /// changing [autoPlay] from `false` to `true` starts playback immediately.
  final Duration delay;

  /// An external [AnimationController] can optionally be specified. By default
  /// Animate creates its own controller internally, which can be accessed via
  /// [onInit] or [onPlay].
  ///
  /// While a controller can be shared between multiple Animate instances,
  /// unexpected behaviors and errors will occur if the animations do not have
  /// identical total durations.
  final AnimationController? controller;

  /// An [Adapter] can drive the animation from an external source (ex. a [ScrollController],
  /// [ValueNotifier], or arbitrary `0-1` value). For more information see [Adapter]
  /// or an adapter class ([ChangeNotifierAdapter], [ScrollAdapter], [ValueAdapter],
  /// [ValueNotifierAdapter]).
  ///
  /// If an adapter is provided, then [delay] is ignored, and you should not
  /// make changes to the [AnimationController] directly (ex. via [onPlay])
  /// because it can cause unexpected results.
  final Adapter? adapter;

  /// Sets a target position for the animation between 0 (start) and 1 (end).
  /// When [target] is changed, it will animate from the current position.
  /// Effect delays remain part of this timeline, including when moving back
  /// toward zero. An effect may be visually finished before that return ends.
  /// To explicitly restart an opening stagger even during a partial return,
  /// use `target: opened ? 1 : 0, value: opened ? 0 : null`. This resets the
  /// position on opening instead of continuing from the current position.
  ///
  /// Ex. fade and scale a button when an `_over` state changes:
  /// ```
  /// MyButton().animate(target: _over ? 1 : 0)
  ///   .fade(end: 0.8).scaleXY(end: 1.1)
  /// ```
  final double? target;

  /// Sets an initial position for the animation between 0 (start) and 1 (end).
  /// This corresponds to the `value` of the animation's [controller].
  /// When [value] is changed, it will jump to the new position.
  ///
  /// For example, this can be used with [autoPlay]`=false` to display an animation
  /// at a specific point (half way through a fade in this case):
  ///
  /// ```
  /// foo.animate(value: 0.5, autoPlay: false).fadeIn()
  /// ```
  final double? value;

  late final List<EffectEntry> _entries;
  Duration _duration = Duration.zero;
  EffectEntry? _lastEntry;
  Duration _baseDelay = Duration.zero;

  /// The context-free total duration for all effects.
  /// This uses global defaults. An [AnimateDefaults] ancestor can change the
  /// mounted controller's duration without changing this widget's value.
  Duration get duration => _duration;

  @override
  State<Animate> createState() => _AnimateState();

  /// Adds an effect. This is mostly used by [Effect] extension methods to append effects
  /// to an [Animate] instance.
  @override
  Animate addEffect(Effect effect) {
    EffectEntry? prior = _lastEntry;

    Duration zero = Duration.zero, delay = zero;
    if (effect is ThenEffect) {
      delay = _baseDelay = (prior?.end ?? zero) + (effect.delay ?? zero);
    } else if (effect.delay != null) {
      delay = _baseDelay + effect.delay!;
    } else {
      delay = prior?.delay ?? _baseDelay;
    }

    assert(delay >= zero, 'Calculated delay cannot be negative.');

    EffectEntry entry = EffectEntry(
      effect: effect,
      delay: delay,
      duration: effect.duration ?? prior?.duration ?? Animate.defaultDuration,
      curve: effect.curve ?? prior?.curve ?? Animate.defaultCurve,
      reverseCurve: effect.reverseCurve ?? prior?.reverseCurve,
      owner: this,
    );

    _entries.add(entry);
    _lastEntry = entry;
    if (entry.end > _duration && effect is! ThenEffect) _duration = entry.end;
    return this;
  }
}

class _AnimateState extends State<Animate> with TickerProviderStateMixin {
  late AnimationController _controller;
  bool _isInternalController = false;
  Adapter? _adapter;
  Timer? _delayed;
  bool _controllerInitialized = false;
  bool _initialPlaybackPending = true;
  bool _startingPlayback = false;
  bool _pendingCompletion = false;
  bool? _autoPlayOverride;
  bool get _autoPlay => _autoPlayOverride ?? widget.autoPlay;
  AnimateDefaultsData? _defaults;
  late List<EffectEntry> _entries;
  Duration _duration = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final defaults = AnimateDefaults.maybeOf(context);
    if (!_controllerInitialized) {
      _defaults = defaults;
      _resolveEffects();
      _restart();
    } else if (_defaults != defaults) {
      _defaults = defaults;
      _resolveEffects();
      // Preserve controller identity and current progress. Flutter applies a
      // changed duration to subsequent starts, not an in-flight simulation.
      _controller.duration = _duration;
    }
  }

  void _resolveEffects() {
    if (_defaults == null) {
      _entries = widget.preRenderZeroDuration
          ? widget._entries.map(_initialFrameEntry).toList()
          : widget._entries;
      _duration = widget._duration;
      return;
    }
    _entries = [];
    _duration = Duration.zero;
    EffectEntry? prior;
    var baseDelay = Duration.zero;
    for (final original in widget._entries) {
      final effect = original.effect;
      Duration delay;
      if (effect is ThenEffect) {
        delay = baseDelay =
            (prior?.end ?? Duration.zero) + (effect.delay ?? Duration.zero);
      } else if (effect.delay != null) {
        delay = baseDelay + effect.delay!;
      } else {
        delay = prior?.delay ?? _defaults?.delay ?? baseDelay;
      }
      assert(delay >= Duration.zero, 'Calculated delay cannot be negative.');
      final entry = EffectEntry(
        effect: effect,
        delay: delay,
        duration:
            effect.duration ??
            prior?.duration ??
            _defaults?.duration ??
            Animate.defaultDuration,
        curve:
            effect.curve ??
            prior?.curve ??
            _defaults?.curve ??
            Animate.defaultCurve,
        reverseCurve:
            effect.reverseCurve ??
            prior?.reverseCurve ??
            _defaults?.reverseCurve,
        owner: widget,
      );
      _entries.add(
        widget.preRenderZeroDuration ? _initialFrameEntry(entry) : entry,
      );
      prior = entry;
      if (effect is! ThenEffect && entry.end > _duration) _duration = entry.end;
    }
  }

  EffectEntry _initialFrameEntry(EffectEntry entry) =>
      _InitialFrameEffectEntry(entry, () => _preRenderInitialFrame);

  bool get _preRenderInitialFrame =>
      _initialPlaybackPending &&
      _controllerInitialized &&
      _isInternalController &&
      _autoPlay &&
      _duration == Duration.zero &&
      widget.delay == Duration.zero &&
      widget.value == null &&
      widget.target == null &&
      widget.adapter == null &&
      _controller.value == 0 &&
      !_controller.isAnimating;

  @override
  void didUpdateWidget(Animate oldWidget) {
    if (widget.autoPlay != oldWidget.autoPlay) _autoPlayOverride = null;
    final oldDuration = _duration;
    _resolveEffects();
    final effectsChangedDuration = oldDuration != _duration;
    // Inherited dependencies may update after didUpdateWidget. Read the new
    // scope before target/autoplay changes start a simulation, but do not
    // restart playback solely because the scope's duration changed.
    _defaults = AnimateDefaults.maybeOf(context);
    _resolveEffects();
    _controller.duration = _duration;
    bool played = false;
    if (oldWidget.controller != widget.controller || effectsChangedDuration) {
      _initController();
      _play();
      played = true;
    } else if (oldWidget.adapter != widget.adapter) {
      _initAdapter();
    } else if (widget.target != oldWidget.target ||
        widget.value != oldWidget.value) {
      _play();
      played = true;
    }
    if (widget.autoPlay != oldWidget.autoPlay &&
        widget.target == null &&
        _adapter == null) {
      if (_autoPlay && !played) {
        _play();
      } else if (!_autoPlay) {
        _delayed?.cancel();
        _controller.stop();
      }
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void reassemble() {
    super.reassemble();
    if (Animate.restartOnHotReload) _restart();
  }

  void _restart() {
    _delayed?.cancel();
    _initialPlaybackPending = true;
    _initController();
    _updateValue();
    final ignoresDelay =
        widget.target != null ||
        widget.value != null ||
        widget.adapter != null ||
        !_autoPlay;
    _delayed = Timer(ignoresDelay ? Duration.zero : widget.delay, _play);
  }

  void _initController() {
    AnimationController? controller;
    bool callback = false;

    if (widget.controller != null) {
      // externally provided AnimationController.
      _disposeController();
      controller = widget.controller!;
    } else if (!_isInternalController) {
      // create a new internal AnimationController.
      _disposeController();
      controller = AnimationController(vsync: this);
      callback = _isInternalController = true;
    } else {
      // pre-existing controller.
    }

    if (controller != null) {
      // new controller.
      _autoPlayOverride = null;
      _controller = controller;
      _controllerInitialized = true;
      _controller.addStatusListener(_handleAnimationStatus);
    }

    _controller.duration = _duration;

    _initAdapter();

    if (callback) {
      final Object? result = widget.onInit?.call(_controller);
      _autoPlayOverride = result is bool ? result : null;
    }
  }

  void _initAdapter() {
    _adapter?.detach();
    _adapter = widget.adapter;
    _adapter?.attach(_controller);
  }

  void _disposeController() {
    if (!_controllerInitialized) return;
    _controller.removeStatusListener(_handleAnimationStatus);
    if (_isInternalController) _controller.dispose();
    _controllerInitialized = false;
    _isInternalController = false;
  }

  @override
  void dispose() {
    _adapter?.detach();
    _delayed?.cancel();
    _disposeController();
    super.dispose();
  }

  void _handleAnimationStatus(status) {
    if (status == AnimationStatus.completed) {
      if (_startingPlayback) {
        _pendingCompletion = true;
      } else {
        widget.onComplete?.call(_controller);
      }
    }
  }

  void _play() {
    _delayed?.cancel(); // for poorly timed hot reloads.
    _initialPlaybackPending = false;
    _updateValue();
    double? pos = widget.target;
    if (pos != null) {
      _controller.animateTo(pos);
    } else if (_autoPlay && _adapter == null) {
      _startingPlayback = true;
      try {
        _controller.forward(from: widget.value ?? 0);
        widget.onPlay?.call(_controller);
      } finally {
        _startingPlayback = false;
      }
      if (_pendingCompletion) {
        _pendingCompletion = false;
        widget.onComplete?.call(_controller);
      }
    }
  }

  void _updateValue() {
    if (widget.value == null) return;
    _controller.value = widget.value!;
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.child, parent = child;
    ReparentChildBuilder? reparent = Animate.reparentTypes[child.runtimeType];
    if (reparent != null) child = (child as dynamic).child;
    for (EffectEntry entry in _entries) {
      child = entry.effect.build(context, child, _controller, entry);
    }
    return reparent?.call(parent, child) ?? child;
  }
}

/// Adds [Animate] related extensions to [Widget].
extension AnimateWidgetExtensions on Widget {
  /// Wraps the target [Widget] in an [Animate] instance, and returns
  /// the instance for chaining calls.
  /// Ex. `myWidget.animate()` is equivalent to `Animate(child: myWidget)`.
  @widgetFactory
  Animate animate({
    Key? key,
    List<Effect>? effects,
    AnimateInitCallback? onInit,
    AnimateCallback? onPlay,
    AnimateCallback? onComplete,
    bool? autoPlay,
    Duration? delay,
    AnimationController? controller,
    Adapter? adapter,
    double? target,
    double? value,
    bool preRenderZeroDuration = false,
  }) => Animate(
    key: key,
    effects: effects,
    onInit: onInit,
    onPlay: onPlay,
    onComplete: onComplete,
    autoPlay: autoPlay,
    delay: delay,
    controller: controller,
    adapter: adapter,
    target: target,
    value: value,
    preRenderZeroDuration: preRenderZeroDuration,
    child: this,
  );
}

// Only the value used to build effects is overridden before initial playback.
// Status, listeners and controller ownership remain on the real animation.
class _InitialFrameEffectEntry extends EffectEntry {
  _InitialFrameEffectEntry(EffectEntry entry, this.preRender)
    : super(
        effect: entry.effect,
        delay: entry.delay,
        duration: entry.duration,
        curve: entry.curve,
        reverseCurve: entry.reverseCurve,
        owner: entry.owner,
      );

  final bool Function() preRender;

  @override
  Animation<double> buildAnimation(
    AnimationController controller, {
    Curve? curve,
    Curve? reverseCurve,
  }) => _InitialFrameAnimation(
    super.buildAnimation(controller, curve: curve, reverseCurve: reverseCurve),
    preRender,
  );
}

class _InitialFrameAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _InitialFrameAnimation(this.parent, this.preRender);

  @override
  final Animation<double> parent;
  final bool Function() preRender;

  @override
  double get value => preRender() ? 1 : parent.value;
}

/// The builder type used by [Animate.reparentTypes]. It must accept an existing
/// parent widget, and rebuild it with the provided child. In effect, it clones
/// the provided parent widget with the new child.
typedef ReparentChildBuilder = Widget Function(Widget parent, Widget child);

/// Function signature for [Animate] callbacks.
typedef AnimateCallback = void Function(AnimationController controller);

/// Initialization callback that may return a bool to override automatic playback.
///
/// The dynamic return type accepts both existing void callbacks and callbacks
/// with explicit bool returns, including block-bodied closures. Only bool
/// results affect playback; other values and Futures are ignored.
typedef AnimateInitCallback = dynamic Function(AnimationController controller);
