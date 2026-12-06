import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/snacktoast_animation.dart';
import '../core/snacktoast_config.dart';
import '../core/snacktoast_position.dart';
import '../core/snacktoast_style.dart';
import '../core/snacktoast_type.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const double _kRippleMaxRadius = 160.0;
const double _kCenterPopBlurSigma = 8.0;
const double _kEdgeSlideDistance = 290.0;
const double _kCornerSweepX = 180.0;
const double _kCornerSweepY = 16.0;
const double _kSwipeDismissThreshold = 72.0;
const double _kSwipeVelocityThreshold = 450.0;

// ─────────────────────────────────────────────────────────────────────────────
// ToastWidget
// ─────────────────────────────────────────────────────────────────────────────

/// A widget that renders a toast notification with animations and styles.
class ToastWidget extends StatefulWidget {
  const ToastWidget({
    super.key,
    required this.message,
    required this.type,
    required this.config,
    required this.position,
    required this.entranceAnimation,
    required this.iconAnimation,
    required this.progressAnimation,
    required this.animationStyle,
    this.title,
    this.customIcon,
    this.backgroundColor,
    this.foregroundColor,
    this.customWidget,
    this.visualStyleOverride,
    this.onDismiss,
    this.onTap,
    this.titleColor,
    this.titleStyle,
    this.minWidth,
    this.wrapContent,
    this.decorationOverride,
    this.messageColor,
    this.messageStyle,
    this.fixedHeight,
    this.fixedWidth,
    this.actionLabel,
    this.onAction,
    this.actionColor,
  });

  final String message;
  final String? title;
  final SnackToastType type;
  final SnackToastConfig config;
  final SnackToastPosition position;
  final Animation<double> entranceAnimation;
  final Animation<double> iconAnimation;
  final Animation<double> progressAnimation;
  final SnackToastAnimation animationStyle;
  final Widget? customIcon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Widget? customWidget;
  final SnackToastVisualStyle? visualStyleOverride;
  final VoidCallback? onDismiss;

  /// Fires on tap without triggering dismiss. Runs alongside [config.dismissOnTap].
  final VoidCallback? onTap;

  final Color? titleColor;
  final TextStyle? titleStyle;
  final double? minWidth;
  final bool? wrapContent;
  final BoxDecoration? decorationOverride;
  final Color? messageColor;
  final TextStyle? messageStyle;
  final double? fixedHeight;
  final double? fixedWidth;

  /// Label for the inline action button (e.g. "UNDO", "RETRY").
  final String? actionLabel;

  /// Callback fired when the action button is tapped. Toast dismisses after.
  final VoidCallback? onAction;

  /// Color of the action button label. Defaults to foreground color.
  final Color? actionColor;

  @override
  State<ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<ToastWidget>
    with SingleTickerProviderStateMixin {
  final _swipeOffset = ValueNotifier<double>(0.0);
  late final AnimationController _snapBackController;
  VoidCallback? _snapListener;

  SnackToastVisualStyle get _visualStyle =>
      widget.visualStyleOverride ?? widget.config.visualStyle;

  Color get _typeColor =>
      widget.backgroundColor ?? widget.config.colorForType(widget.type);

  Color get _foreground {
    if (widget.foregroundColor != null) return widget.foregroundColor!;
    return switch (_visualStyle) {
      SnackToastVisualStyle.minimal => const Color(0xFF1A1A2E),
      SnackToastVisualStyle.outlined => _typeColor,
      _ => Colors.white,
    };
  }

  Color get _iconColor => switch (_visualStyle) {
        SnackToastVisualStyle.minimal => _typeColor,
        SnackToastVisualStyle.outlined => _typeColor,
        _ => Colors.white,
      };

  @override
  void initState() {
    super.initState();
    _snapBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void dispose() {
    if (_snapListener != null) {
      _snapBackController.removeListener(_snapListener!);
    }
    _snapBackController.dispose();
    _swipeOffset.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails d) {
    // Stop any ongoing snap-back before taking manual control.
    if (_snapBackController.isAnimating) {
      _snapBackController.stop();
      if (_snapListener != null) {
        _snapBackController.removeListener(_snapListener!);
        _snapListener = null;
      }
    }
    _swipeOffset.value += d.delta.dx;
  }

  void _onHorizontalDragEnd(DragEndDetails d) {
    final velocity = d.velocity.pixelsPerSecond.dx.abs();
    if (_swipeOffset.value.abs() > _kSwipeDismissThreshold ||
        velocity > _kSwipeVelocityThreshold) {
      if (widget.config.hapticFeedback) HapticFeedback.lightImpact();
      widget.onDismiss?.call();
    } else {
      _startSnapBack();
    }
  }

  void _startSnapBack() {
    if (!mounted) return;
    final startOffset = _swipeOffset.value;
    if (startOffset == 0.0) return;

    if (_snapListener != null) {
      _snapBackController.removeListener(_snapListener!);
      _snapListener = null;
    }
    _snapBackController.reset();

    _snapListener = () {
      if (!mounted) return;
      final curve =
          Curves.elasticOut.transform(_snapBackController.value.clamp(0.0, 1.0));
      _swipeOffset.value = startOffset * (1.0 - curve);
    };
    _snapBackController.addListener(_snapListener!);
    _snapBackController.forward().then((_) {
      if (_snapListener != null) {
        _snapBackController.removeListener(_snapListener!);
        _snapListener = null;
      }
      if (mounted) _swipeOffset.value = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final semanticLabel = widget.title != null
        ? '${widget.title}: ${widget.message}'
        : widget.message;

    return Semantics(
      liveRegion: true,
      label: semanticLabel,
      child: ListenableBuilder(
        listenable:
            Listenable.merge([widget.entranceAnimation, _swipeOffset]),
        builder: (context, _) {
          final t = widget.entranceAnimation.value;
          final swipe = _swipeOffset.value;
          Widget card = _buildCard();

          if (swipe != 0.0) {
            final swipeOpacity =
                (1.0 - swipe.abs() / 220).clamp(0.0, 1.0);
            card = Transform.translate(
              offset: Offset(swipe, 0),
              child: Opacity(opacity: swipeOpacity, child: card),
            );
          }

          return _applyEntranceTransform(card, t);
        },
      ),
    );
  }

  // ── Entrance transforms ──────────────────────────────────────────────────

  Widget _applyEntranceTransform(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return switch (widget.animationStyle) {
      // ── v1 ──────────────────────────────────────────────────────────────
      SnackToastAnimation.slideUp => Transform.translate(
          offset: Offset(0, 64 * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.slideDown => Transform.translate(
          offset: Offset(0, -64 * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.slideLeft => Transform.translate(
          offset: Offset(90 * (1 - t), 0),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.slideRight => Transform.translate(
          offset: Offset(-90 * (1 - t), 0),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.fade => Opacity(opacity: clamped, child: child),
      SnackToastAnimation.scaleSpring => Transform.scale(
          scale: (0.82 + 0.18 * t).clamp(0.0, 1.1),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.bounceUp => Transform.translate(
          offset: Offset(0, 80 * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.flipReveal => _applyFlipReveal(child, t),
      // ── v2 ──────────────────────────────────────────────────────────────
      SnackToastAnimation.fadeDrop => _applyFadeDrop(child, t),
      SnackToastAnimation.fadeRise => _applyFadeRise(child, t),
      SnackToastAnimation.centerPop => _applyCenterPop(child, t),
      SnackToastAnimation.radialExpansion =>
        _applyRadialExpansion(child, t),
      SnackToastAnimation.slideFromLeft => Transform.translate(
          offset: Offset(-_kEdgeSlideDistance * (1 - t), 0),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.slideFromRight => Transform.translate(
          offset: Offset(_kEdgeSlideDistance * (1 - t), 0),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.topLeftSweep => Transform.translate(
          offset: Offset(
              -_kCornerSweepX * (1 - t), -_kCornerSweepY * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.topRightSweep => Transform.translate(
          offset: Offset(
              _kCornerSweepX * (1 - t), -_kCornerSweepY * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.bottomLeftSweep => Transform.translate(
          offset:
              Offset(-_kCornerSweepX * (1 - t), _kCornerSweepY * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.bottomRightSweep => Transform.translate(
          offset:
              Offset(_kCornerSweepX * (1 - t), _kCornerSweepY * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      // ── v3 signature ────────────────────────────────────────────────────
      SnackToastAnimation.elasticBand => _applyElasticBand(child, t),
      SnackToastAnimation.glitchReveal => _applyGlitchReveal(child, t),
      SnackToastAnimation.gravityDrop => Transform.translate(
          // bounceOut curve is applied at the animation level — position
          // naturally settles with the bounce baked into t.
          offset: Offset(0, -150 * (1 - t)),
          child: Opacity(opacity: clamped, child: child),
        ),
      SnackToastAnimation.spiralIn => _applySpiralIn(child, t),
      SnackToastAnimation.wipeReveal => ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: clamped,
            child: child,
          ),
        ),
      SnackToastAnimation.neonFlare => _applyNeonFlare(child, t),
    };
  }

  // ── v1 helpers ───────────────────────────────────────────────────────────

  Widget _applyFadeDrop(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return Transform.translate(
      offset: Offset(0, -40.0 * (1 - t)),
      child: Transform.scale(
        scale: (0.95 + 0.05 * clamped).clamp(0.0, 1.05),
        child: Opacity(opacity: clamped, child: child),
      ),
    );
  }

  Widget _applyFadeRise(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return Transform.translate(
      offset: Offset(0, 40.0 * (1 - t)),
      child: Transform.scale(
        scale: (0.90 + 0.10 * clamped).clamp(0.0, 1.05),
        child: Opacity(opacity: clamped, child: child),
      ),
    );
  }

  Widget _applyCenterPop(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    final blurSigma =
        (_kCenterPopBlurSigma * (1 - clamped)).clamp(0.0, 12.0);
    Widget result = Transform.scale(
      scale: (0.70 + 0.30 * clamped).clamp(0.0, 1.05),
      child: Opacity(opacity: clamped, child: child),
    );
    if (blurSigma > 0.05) {
      result = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
            sigmaX: blurSigma,
            sigmaY: blurSigma,
            tileMode: TileMode.decal),
        child: result,
      );
    }
    return result;
  }

  Widget _applyFlipReveal(Widget child, double t) {
    final angle = (1 - t.clamp(0.0, 1.0)) * (math.pi / 2);
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateX(-angle),
      child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
    );
  }

  Widget _applyRadialExpansion(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          painter:
              _RadialRipplePainter(progress: clamped, color: _typeColor),
          child: const SizedBox(
              width: _kRippleMaxRadius * 2,
              height: _kRippleMaxRadius * 2),
        ),
        Transform.scale(
          scale: (0.60 + 0.40 * clamped).clamp(0.0, 1.05),
          child: Opacity(opacity: clamped, child: child),
        ),
      ],
    );
  }

  // ── v3 signature helpers ─────────────────────────────────────────────────

  /// Rubber band: rises from below with X-axis elastic pinch-and-release.
  Widget _applyElasticBand(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    // X scale oscillates like a pinched band snapping to rest.
    final scaleX = t < 0.85
        ? (1.0 + 0.22 * math.sin(math.pi * t * 2.0) * (1.0 - t))
            .clamp(0.7, 1.35)
        : 1.0;
    return Transform.translate(
      offset: Offset(0, 80 * (1 - t)),
      child: Transform.scale(
        scaleX: scaleX,
        scaleY: 1.0,
        child: Opacity(opacity: clamped, child: child),
      ),
    );
  }

  /// Digital glitch: opacity flicker + horizontal jitter during entrance.
  Widget _applyGlitchReveal(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    if (t >= 0.88) {
      return Opacity(opacity: clamped, child: child);
    }
    final flicker =
        (math.sin(t * math.pi * 10) * 0.3 + 0.7).clamp(0.0, 1.0);
    final opacity = (clamped * flicker).clamp(0.0, 1.0);
    final jitterX = math.sin(t * 28) * 5.0 * (1.0 - t);
    return Transform.translate(
      offset: Offset(jitterX, 0),
      child: Opacity(opacity: opacity, child: child),
    );
  }

  /// Spiral: rotates ~16° while scaling in from 55%.
  Widget _applySpiralIn(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    final angle = (1 - clamped) * 0.28; // ≈16°
    final scale = (0.55 + 0.45 * clamped).clamp(0.0, 1.05);
    return Transform.scale(
      scale: scale,
      child: Transform.rotate(
        angle: angle,
        child: Opacity(opacity: clamped, child: child),
      ),
    );
  }

  /// Neon flare: scales in with three concentric expanding rings.
  Widget _applyNeonFlare(Widget child, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          painter: _NeonFlarePainter(progress: clamped, color: _typeColor),
          child: const SizedBox(
              width: _kRippleMaxRadius * 2,
              height: _kRippleMaxRadius * 2),
        ),
        Transform.scale(
          scale: (0.78 + 0.22 * clamped).clamp(0.0, 1.05),
          child: Opacity(opacity: clamped, child: child),
        ),
      ],
    );
  }

  // ── Card ─────────────────────────────────────────────────────────────────

  Widget _buildCard() {
    if (widget.customWidget != null) {
      // Wrap in DefaultTextStyle to suppress the Overlay's yellow underline
      // inheritance — without this, every Text inside customWidget gets
      // TextDecoration.underline from Flutter's default overlay style.
      return DefaultTextStyle(
        style: const TextStyle(
          decoration: TextDecoration.none,
          decorationColor: Colors.transparent,
        ),
        child: Container(
          margin: widget.config.defaultMargin,
          child: widget.customWidget,
        ),
      );
    }
    final radius = BorderRadius.circular(widget.config.defaultBorderRadius);
    final wrap = widget.wrapContent ?? widget.config.wrapContent;

    return GestureDetector(
      onTap: () {
        widget.onTap?.call();
        if (widget.config.dismissOnTap) widget.onDismiss?.call();
      },
      onHorizontalDragUpdate:
          widget.config.enableSwipeToDismiss ? _onHorizontalDragUpdate : null,
      onHorizontalDragEnd:
          widget.config.enableSwipeToDismiss ? _onHorizontalDragEnd : null,
      child: Container(
        margin: widget.config.defaultMargin,
        constraints: BoxConstraints(
          minWidth: widget.minWidth ?? widget.config.minWidth ?? 0.0,
        ),
        child: SizedBox(
          height:
              wrap ? null : (widget.fixedHeight ?? widget.config.fixedHeight),
          width: wrap
              ? null
              : (widget.fixedWidth ??
                  widget.config.fixedWidth ??
                  double.infinity),
          child: widget.decorationOverride != null
              ? Container(
                  decoration: widget.decorationOverride,
                  child: _buildBody(radius))
              : _buildVisualStyle(radius),
        ),
      ),
    );
  }

  Widget _buildVisualStyle(BorderRadius radius) => switch (_visualStyle) {
        SnackToastVisualStyle.standard => _buildStandard(radius),
        SnackToastVisualStyle.glass => _buildGlass(radius),
        SnackToastVisualStyle.gradient => _buildGradient(radius),
        SnackToastVisualStyle.minimal => _buildMinimal(radius),
        SnackToastVisualStyle.outlined => _buildOutlined(radius),
      };

  Widget _buildStandard(BorderRadius radius) {
    final base = _typeColor;
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [base, _darken(base, 0.12)]),
        boxShadow: [
          BoxShadow(
              color: base.withValues(alpha: 0.38),
              blurRadius: 24,
              offset: const Offset(0, 8)),
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: _buildBody(radius),
    );
  }

  Widget _buildGlass(BorderRadius radius) {
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
            sigmaX: widget.config.glassBlurIntensity,
            sigmaY: widget.config.glassBlurIntensity),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            color: _typeColor.withValues(alpha: 0.22),
            border:
                Border.all(color: Colors.white.withValues(alpha: 0.25)),
            boxShadow: [
              BoxShadow(
                  color: _typeColor.withValues(alpha: 0.20),
                  blurRadius: 20,
                  offset: const Offset(0, 6))
            ],
          ),
          child: _buildBody(radius),
        ),
      ),
    );
  }

  Widget _buildGradient(BorderRadius radius) {
    final c0 = _typeColor;
    final c1 = _shiftHue(c0, 18);
    final c2 = _darken(c0, 0.18);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c0, c1, c2],
            stops: const [0.0, 0.5, 1.0]),
        boxShadow: [
          BoxShadow(
              color: c0.withValues(alpha: 0.45),
              blurRadius: 28,
              offset: const Offset(0, 10))
        ],
      ),
      child: _buildBody(radius),
    );
  }

  Widget _buildMinimal(BorderRadius radius) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: Colors.white,
        border: Border(left: BorderSide(color: _typeColor, width: 4.5)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.09),
              blurRadius: 16,
              offset: const Offset(0, 4))
        ],
      ),
      child: _buildBody(radius),
    );
  }

  Widget _buildOutlined(BorderRadius radius) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: _typeColor, width: 1.5),
        boxShadow: [
          BoxShadow(
              color: _typeColor.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 4))
        ],
      ),
      child: _buildBody(radius),
    );
  }

  Widget _buildBody(BorderRadius radius) {
    final wrap = widget.wrapContent ?? widget.config.wrapContent;
    return ClipRRect(
      borderRadius: radius,
      child: Column(
        mainAxisSize: wrap ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Padding(
            padding: widget.config.defaultPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.config.showIcon) ...[
                  _buildAnimatedIcon(),
                  const SizedBox(width: 12)
                ],
                Flexible(child: _buildTextContent()),
              ],
            ),
          ),
          if (widget.config.showProgressBar) _buildProgressBar(radius),
        ],
      ),
    );
  }

  Widget _buildAnimatedIcon() {
    final icon = widget.customIcon ??
        Icon(widget.config.iconForType(widget.type),
            color: _iconColor, size: widget.config.iconSize);
    return AnimatedBuilder(
      animation: widget.iconAnimation,
      builder: (context, child) {
        final scale =
            (0.30 + 0.70 * widget.iconAnimation.value).clamp(0.0, 1.25);
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: widget.config.iconSize + 16,
        height: widget.config.iconSize + 16,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _iconColor.withValues(alpha: 0.18)),
        child: Center(child: icon),
      ),
    );
  }

  Widget _buildTextContent() {
    final fg = _foreground;
    final hasTitle = widget.title != null;
    final hasAction = widget.actionLabel != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasTitle) ...[
          Text(
            widget.title!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (widget.titleStyle ??
                    widget.config.titleStyle ??
                    widget.config.textStyle ??
                    const TextStyle())
                .copyWith(
              color: widget.titleColor ?? widget.config.titleColor ?? fg,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: 0.1,
              decoration: TextDecoration.none,
              decorationColor: Colors.transparent,
            ),
          ),
          const SizedBox(height: 3),
        ],
        Text(
          widget.message,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: (widget.messageStyle ??
                  widget.config.messageStyle ??
                  widget.config.textStyle ??
                  const TextStyle())
              .copyWith(
            color: widget.messageColor ??
                widget.config.messageColor ??
                fg.withValues(alpha: hasTitle ? 0.88 : 1.0),
            fontSize: 13.5,
            height: 1.35,
            decoration: TextDecoration.none,
            decorationColor: Colors.transparent,
          ),
        ),
        if (hasAction) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                if (widget.config.hapticFeedback) {
                  HapticFeedback.lightImpact();
                }
                widget.onAction?.call();
                widget.onDismiss?.call();
              },
              style: TextButton.styleFrom(
                foregroundColor: widget.actionColor ??
                    (_visualStyle == SnackToastVisualStyle.minimal
                        ? _typeColor
                        : Colors.white),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  letterSpacing: 0.8,
                ),
              ),
              child: Text(
                widget.actionLabel!.toUpperCase(),
                style: const TextStyle(
                  decoration: TextDecoration.none,
                  decorationColor: Colors.transparent,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProgressBar(BorderRadius radius) {
    final barColor = _foreground.withValues(alpha: 0.40);
    return AnimatedBuilder(
      animation: widget.progressAnimation,
      builder: (context, _) {
        return SizedBox(
          height: widget.config.progressBarHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fillWidth = constraints.maxWidth *
                  widget.progressAnimation.value.clamp(0.0, 1.0);
              return Stack(
                children: [
                  Container(
                      width: constraints.maxWidth,
                      height: widget.config.progressBarHeight,
                      color: barColor.withValues(alpha: 0.18)),
                  Container(
                    width: fillWidth,
                    height: widget.config.progressBarHeight,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(
                            widget.config.progressBarHeight / 2),
                        bottomRight: Radius.circular(
                            widget.config.progressBarHeight / 2),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  // ── Color utilities ──────────────────────────────────────────────────────

  Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _shiftHue(Color color, double degrees) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withHue((hsl.hue + degrees) % 360).toColor();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom painters
// ─────────────────────────────────────────────────────────────────────────────

class _RadialRipplePainter extends CustomPainter {
  _RadialRipplePainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = _kRippleMaxRadius * progress;
    final alpha = (0.35 * (1.0 - progress)).clamp(0.0, 1.0);
    final strokeWidth =
        (22.0 * (1 - progress) + 4.0 * progress).clamp(2.0, 24.0);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: alpha * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18.0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 1.8,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0.0)
        ], stops: const [
          0.75,
          1.0
        ]).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(_RadialRipplePainter old) =>
      old.progress != progress || old.color != color;
}

/// Three concentric rings expanding outward with a neon glow.
class _NeonFlarePainter extends CustomPainter {
  _NeonFlarePainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final center = Offset(size.width / 2, size.height / 2);

    for (var i = 0; i < 3; i++) {
      final ringProgress = (progress - i * 0.13).clamp(0.0, 1.0);
      if (ringProgress <= 0.0) continue;

      final radius = _kRippleMaxRadius * ringProgress * 0.85;
      final alpha =
          (0.50 * (1.0 - ringProgress) * (1.0 / (i + 1))).clamp(0.0, 1.0);
      final strokeW = (14.0 - i * 3.5) * (1.0 - ringProgress * 0.6);

      // Outer glow
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withValues(alpha: alpha * 0.45)
          ..maskFilter =
              MaskFilter.blur(BlurStyle.normal, (12.0 - i * 2.5).clamp(4, 12))
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW * 1.6,
      );

      // Crisp ring
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW.clamp(1.0, 14.0),
      );
    }
  }

  @override
  bool shouldRepaint(_NeonFlarePainter old) =>
      old.progress != progress || old.color != color;
}
