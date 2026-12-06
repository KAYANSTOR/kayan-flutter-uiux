import 'package:flutter/animation.dart';

/// Entrance and exit motion style for a toast / snackbar notification.
///
/// Grouped by motion family:
///
/// **Directional — vertical** (spatial origin along the Y axis)
/// [fadeDrop], [fadeRise], [slideUp], [slideDown], [gravityDrop]
///
/// **Directional — horizontal** (spatial origin along the X axis)
/// [slideLeft], [slideRight], [slideFromLeft], [slideFromRight]
///
/// **Corner sweeps** (diagonal origin → center rest position)
/// [topLeftSweep], [topRightSweep], [bottomLeftSweep], [bottomRightSweep]
///
/// **Physics / organic**
/// [scaleSpring], [bounceUp], [elasticBand]
///
/// **Ambient / atmospheric**
/// [fade], [centerPop], [flipReveal], [radialExpansion]
///
/// **Signature / unique**
/// [glitchReveal], [spiralIn], [wipeReveal], [neonFlare]
///
/// ## Position auto-selection
/// When [SnackToastConfig.animationStyle] is `null`, the position determines
/// the animation automatically (see `resolvedAnimationForPosition` on config):
/// - bottom → [slideUp]
/// - top → [slideDown]
/// - center → [scaleSpring]
enum SnackToastAnimation {
  // ── v1 styles ────────────────────────────────────────────────────────────

  /// Translates up from below the resting position with opacity.
  slideUp,

  /// Translates down from above the resting position with opacity.
  slideDown,

  /// Slides in from the right screen edge with opacity fade.
  slideLeft,

  /// Slides in from the left screen edge with opacity fade.
  slideRight,

  /// Pure opacity transition — minimal, non-disruptive ambient style.
  fade,

  /// Scales from 82% with elastic spring overshoot. Best for center toasts.
  scaleSpring,

  /// Translates upward with a physics-based `Curves.bounceOut` landing.
  bounceUp,

  /// 3D perspective flip on the horizontal axis via `Matrix4.rotateX`.
  flipReveal,

  // ── v2 styles ────────────────────────────────────────────────────────────

  /// Drops from slightly above with scale (0.95→1.0) and soft bounce overshoot.
  fadeDrop,

  /// Rises from slightly below with scale (0.90→1.0).
  fadeRise,

  /// Scales from 70% with simultaneous blur-to-sharp focus transition.
  centerPop,

  /// Slides in from fully off the left screen edge with elastic overshoot.
  slideFromLeft,

  /// Slides in from fully off the right screen edge with opacity fade.
  slideFromRight,

  /// Originates at the top-left corner and sweeps diagonally to rest position.
  topLeftSweep,

  /// Originates at the top-right corner and sweeps diagonally to rest position.
  topRightSweep,

  /// Originates at the bottom-left corner and sweeps diagonally to rest position.
  bottomLeftSweep,

  /// Originates at the bottom-right corner and sweeps to rest position.
  bottomRightSweep,

  /// Expands from screen center with a radial ring that fades as card scales in.
  radialExpansion,

  // ── v3 signature styles ──────────────────────────────────────────────────

  /// Rises from below with X-axis elastic pinch-and-release.
  /// Looks like a rubber band snapping into place.
  elasticBand,

  /// Rapid opacity flicker with position jitter — digital glitch entrance.
  /// Cyberpunk / high-tech aesthetic.
  glitchReveal,

  /// Falls from above with gravity acceleration and a hard floor bounce.
  /// Physically heavier feel than [fadeDrop].
  gravityDrop,

  /// Rotates ~16° while scaling from 55% with opacity fade.
  /// Premium spiral-in used for confirmations and celebrations.
  spiralIn,

  /// Left-to-right ClipRect curtain wipe — no opacity fade, pure reveal.
  /// Cinematic, directional, and distinct from all other styles.
  wipeReveal,

  /// Scales in from 78% with three concentric neon rings expanding outward.
  /// Commands attention without obscuring content.
  neonFlare,
}

// ─────────────────────────────────────────────────────────────────────────────
// Curve resolver
// ─────────────────────────────────────────────────────────────────────────────

/// Resolves motion parameters for each [SnackToastAnimation] variant.
extension SnackToastAnimationResolver on SnackToastAnimation {
  // ── Entrance curves ───────────────────────────────────────────────────────

  /// The easing curve applied to the entrance `AnimationController`.
  Curve get entranceCurve => switch (this) {
        // Physics
        SnackToastAnimation.scaleSpring => Curves.elasticOut,
        SnackToastAnimation.bounceUp => Curves.bounceOut,
        SnackToastAnimation.fadeDrop => Curves.easeOutBack,
        SnackToastAnimation.fadeRise => Curves.easeOutCubic,
        SnackToastAnimation.elasticBand => Curves.elasticOut,
        SnackToastAnimation.gravityDrop => Curves.bounceOut,

        // Atmospheric
        SnackToastAnimation.centerPop => Curves.easeOutExpo,
        SnackToastAnimation.radialExpansion => Curves.easeOutQuart,
        SnackToastAnimation.flipReveal => Curves.easeOutBack,

        // Signature
        SnackToastAnimation.glitchReveal => Curves.easeOut,
        SnackToastAnimation.spiralIn => Curves.easeOutBack,
        SnackToastAnimation.wipeReveal => Curves.easeOutQuart,
        SnackToastAnimation.neonFlare => Curves.easeOutQuart,

        // Horizontal edges
        SnackToastAnimation.slideFromLeft => Curves.easeOutBack,
        SnackToastAnimation.slideFromRight => Curves.easeOutBack,
        SnackToastAnimation.slideLeft => Curves.easeOutQuart,
        SnackToastAnimation.slideRight => Curves.easeOutQuart,

        // Corner sweeps
        SnackToastAnimation.topLeftSweep => Curves.easeOutCubic,
        SnackToastAnimation.topRightSweep => Curves.easeOutCubic,
        SnackToastAnimation.bottomLeftSweep => Curves.easeOutCubic,
        SnackToastAnimation.bottomRightSweep => Curves.easeOutBack,
        _ => Curves.easeOutCubic,
      };

  // ── Exit curves ───────────────────────────────────────────────────────────

  /// The easing curve applied during toast exit (reverse animation).
  Curve get exitCurve => switch (this) {
        SnackToastAnimation.scaleSpring => Curves.easeInBack,
        SnackToastAnimation.elasticBand => Curves.easeInBack,
        SnackToastAnimation.fadeDrop => Curves.easeInCubic,
        SnackToastAnimation.fadeRise => Curves.easeInCubic,
        SnackToastAnimation.flipReveal => Curves.easeIn,
        SnackToastAnimation.centerPop => Curves.easeInExpo,
        SnackToastAnimation.radialExpansion => Curves.easeInQuart,
        SnackToastAnimation.neonFlare => Curves.easeInQuart,
        SnackToastAnimation.spiralIn => Curves.easeInBack,
        SnackToastAnimation.slideFromLeft => Curves.easeInCubic,
        SnackToastAnimation.slideFromRight => Curves.easeInCubic,
        SnackToastAnimation.topLeftSweep => Curves.easeInCubic,
        SnackToastAnimation.topRightSweep => Curves.easeInCubic,
        SnackToastAnimation.bottomLeftSweep => Curves.easeInCubic,
        SnackToastAnimation.bottomRightSweep => Curves.easeInCubic,
        _ => Curves.easeInCubic,
      };

  // ── Duration scaling ──────────────────────────────────────────────────────

  /// Physics and atmospheric animations require a longer entrance duration.
  Duration resolvedEntranceDuration(Duration configured) {
    final ms = configured.inMilliseconds;
    return switch (this) {
      SnackToastAnimation.scaleSpring =>
        Duration(milliseconds: (ms * 1.8).round().clamp(420, 800)),
      SnackToastAnimation.bounceUp =>
        Duration(milliseconds: (ms * 1.5).round().clamp(360, 700)),
      SnackToastAnimation.fadeDrop =>
        Duration(milliseconds: (ms * 1.4).round().clamp(340, 650)),
      SnackToastAnimation.radialExpansion =>
        Duration(milliseconds: (ms * 1.35).round().clamp(330, 620)),
      SnackToastAnimation.bottomRightSweep =>
        Duration(milliseconds: (ms * 1.3).round().clamp(320, 600)),
      // v3 signature
      SnackToastAnimation.elasticBand =>
        Duration(milliseconds: (ms * 1.6).round().clamp(380, 750)),
      SnackToastAnimation.gravityDrop =>
        Duration(milliseconds: (ms * 1.45).round().clamp(350, 680)),
      SnackToastAnimation.spiralIn =>
        Duration(milliseconds: (ms * 1.2).round().clamp(300, 560)),
      SnackToastAnimation.neonFlare =>
        Duration(milliseconds: (ms * 1.25).round().clamp(310, 580)),
      _ => configured,
    };
  }

  // ── Semantic metadata ─────────────────────────────────────────────────────

  /// Whether this animation applies a non-trivial Y-axis offset.
  bool get hasVerticalSlide => switch (this) {
        SnackToastAnimation.slideUp => true,
        SnackToastAnimation.slideDown => true,
        SnackToastAnimation.fadeDrop => true,
        SnackToastAnimation.fadeRise => true,
        SnackToastAnimation.bounceUp => true,
        SnackToastAnimation.elasticBand => true,
        SnackToastAnimation.gravityDrop => true,
        SnackToastAnimation.topLeftSweep => true,
        SnackToastAnimation.topRightSweep => true,
        SnackToastAnimation.bottomLeftSweep => true,
        SnackToastAnimation.bottomRightSweep => true,
        _ => false,
      };

  /// Whether this animation applies a non-trivial X-axis offset.
  bool get hasHorizontalSlide => switch (this) {
        SnackToastAnimation.slideLeft => true,
        SnackToastAnimation.slideRight => true,
        SnackToastAnimation.slideFromLeft => true,
        SnackToastAnimation.slideFromRight => true,
        SnackToastAnimation.topLeftSweep => true,
        SnackToastAnimation.topRightSweep => true,
        SnackToastAnimation.bottomLeftSweep => true,
        SnackToastAnimation.bottomRightSweep => true,
        _ => false,
      };

  /// Whether this animation requires a radial paint layer beneath the card.
  bool get requiresRadialLayer => switch (this) {
        SnackToastAnimation.radialExpansion => true,
        SnackToastAnimation.neonFlare => true,
        _ => false,
      };

  /// Whether this animation applies a blur filter to the card content.
  bool get requiresBlurFilter => this == SnackToastAnimation.centerPop;
}
