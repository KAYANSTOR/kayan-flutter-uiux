import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'flare_bar_item.dart';

/// Exposes the premium [FlareBarItem] model to consumers directly.
export 'flare_bar_item.dart';

/// The flagship UI component of the Flare ecosystem. A highly animated, premium
/// glassmorphism bottom navigation bar constructed with fluid spring physics.
///
/// Designed with the philosophy "Motion is meaning", rendering a dynamic
/// floating interface complete with haptic hardware feedback.
///
/// Remember to set `extendBody: true` on your `Scaffold` to unleash the true
/// floating transparent effect spanning over your background.
///
/// Requires [items] and [onTap].
class FlareBottomBar extends StatelessWidget {
  /// Defines the currently selected, focused, and scaled item index.
  /// Defaults to `0` if left null.
  final int currentIndex;

  /// The essential list of minimal tab data objects.
  final List<FlareBarItem> items;

  /// Signature callback when the user taps any unselected item.
  ///
  /// The hardware responds automatically with `HapticFeedback.lightImpact()`
  /// without you needing to do anything.
  final ValueChanged<int> onTap;

  /// The overarching glassmorphism tint color.
  ///
  /// Defaults to `Colors.white.withValues(alpha: 0.1)`. For dark themes,
  /// `Colors.black.withValues(alpha: 0.3)` operates beautifully.
  final Color? barColor;

  /// The color of the sliding elastic pill that glides behind the active icon.
  ///
  /// Defaults to `Colors.white.withValues(alpha: 0.2)`.
  final Color? indicatorColor;

  /// The color for the active icon interacting with the pill.
  ///
  /// Defaults to a full opacity `Colors.white`.
  final Color? activeIconColor;

  /// The color for inactive background icons.
  ///
  /// Defaults to `Colors.white54`.
  final Color? inactiveIconColor;

  /// Controls how much the background content gets blurred underneath.
  ///
  /// A high number creates deep frosted glass. Defaults to `20.0`.
  final double blurSigma;

  /// The outer margin determining how high and wide the bar floats on the screen.
  ///
  /// Defaults to `EdgeInsets.all(24.0)`.
  final EdgeInsetsGeometry margin;

  /// Time consumed by the sliding pill and scale animations.
  ///
  /// Defaults to `Duration(milliseconds: 500)`.
  final Duration animationDuration;

  /// The physics curve governing the slider and icon scaling.
  ///
  /// Defaults to `Curves.elasticOut` strictly to mimic heavy, bouncy springs.
  final Curve animationCurve;

  /// Height constraint on the bar body itself.
  ///
  /// Defaults to `64.0` guaranteeing a generous hit area for touch targets.
  final double barHeight;

  /// Renders a highly animated `FlareBottomBar`.
  const FlareBottomBar({
    super.key,
    this.currentIndex = 0,
    required this.items,
    required this.onTap,
    this.barColor,
    this.indicatorColor,
    this.activeIconColor,
    this.inactiveIconColor,
    this.blurSigma = 20.0,
    this.margin = const EdgeInsets.all(24.0),
    this.animationDuration = const Duration(milliseconds: 500),
    this.animationCurve = Curves.elasticOut,
    this.barHeight = 64.0,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final Color resolvedBarColor =
        barColor ?? Colors.white.withValues(alpha: 0.1);
    final Color resolvedIndicator =
        indicatorColor ?? Colors.white.withValues(alpha: 0.2);
    final Color resolvedActive = activeIconColor ?? Colors.white;
    final Color resolvedInactive = inactiveIconColor ?? Colors.white54;

    return Padding(
      padding: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100.0), // Stadium shape
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            height: barHeight,
            // Draw a subtle border inside the blur box for realistic glass edge
            decoration: BoxDecoration(
              color: resolvedBarColor,
              borderRadius: BorderRadius.circular(100.0),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1.0,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Determine layout sizing for the elastic indicator
                final itemWidth = constraints.maxWidth / items.length;
                final pillWidth = itemWidth * 0.75;
                final double currentPosition =
                    (currentIndex * itemWidth) +
                    (itemWidth / 2) -
                    (pillWidth / 2);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // --- 1. The Elastic Pill Indicator ---
                    AnimatedPositioned(
                      duration: animationDuration,
                      curve: animationCurve,
                      top: 10,
                      bottom: 10,
                      left: currentPosition,
                      width: pillWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          color: resolvedIndicator,
                          borderRadius: BorderRadius.circular(50.0),
                        ),
                      ),
                    ),

                    // --- 2. The Interactive Icons Row ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: List.generate(items.length, (index) {
                        final isSelected = index == currentIndex;

                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (!isSelected) {
                                // Hardware tactile feedback on interaction
                                HapticFeedback.lightImpact();
                                onTap(index);
                              }
                            },
                            child: AnimatedScale(
                              duration: animationDuration,
                              curve:
                                  Curves.easeOutBack, // slight bounce on icon
                              scale: isSelected
                                  ? 1.25
                                  : 1.0, // Bulge out gracefully
                              child: AnimatedColorFilter(
                                color: isSelected
                                    ? resolvedActive
                                    : resolvedInactive,
                                duration: animationDuration,
                                child: Icon(
                                  items[index].icon,
                                  size: 26,
                                  color: Colors
                                      .white, // Color applied by filter wrapper
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A lightweight dedicated wrapper to smoothly animate color transitions
/// explicitly on the `Icon` widget inside the scaling box.
class AnimatedColorFilter extends ImplicitlyAnimatedWidget {
  final Color color;
  final Widget child;

  const AnimatedColorFilter({
    super.key,
    required this.color,
    required this.child,
    required super.duration,
  });

  @override
  AnimatedColorFilterState createState() => AnimatedColorFilterState();
}

class AnimatedColorFilterState
    extends AnimatedWidgetBaseState<AnimatedColorFilter> {
  ColorTween? _colorTween;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _colorTween =
        visitor(
              _colorTween,
              widget.color,
              (dynamic value) => ColorTween(begin: value as Color?),
            )
            as ColorTween?;
  }

  @override
  Widget build(BuildContext context) {
    return IconTheme(
      data: IconThemeData(color: _colorTween?.evaluate(animation)),
      child: widget.child,
    );
  }
}
