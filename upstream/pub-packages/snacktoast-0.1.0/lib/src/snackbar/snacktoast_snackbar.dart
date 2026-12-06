import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../core/snacktoast_config.dart';
import '../core/snacktoast_style.dart';
import '../core/snacktoast_type.dart';

/// Parameters for configuring a snackbar notification.
class SnackbarParams {
  const SnackbarParams({
    required this.message,
    required this.type,
    required this.config,
    this.title,
    this.duration,
    this.action,
    this.actionLabel,
    this.onAction,
    this.actionColor,
    this.backgroundColor,
    this.foregroundColor,
    this.behavior = SnackBarBehavior.floating,
    this.visualStyleOverride,
    this.titleColor,
    this.titleStyleOverride,
    this.messageColorOverride,
    this.messageStyleOverride,
    this.minWidthOverride,
    this.wrapContentOverride,
    this.decorationOverride,
    this.fixedHeightOverride,
    this.fixedWidthOverride,
  });

  final String message;
  final String? title;
  final SnackToastType type;
  final SnackToastConfig config;
  final Duration? duration;

  /// A pre-built [SnackBarAction]. If set, takes precedence over [actionLabel].
  final SnackBarAction? action;

  /// Convenience label for the action button.
  /// Builds a [SnackBarAction] themed to the visual style automatically.
  final String? actionLabel;

  /// Callback for the convenience action button.
  final VoidCallback? onAction;

  /// Color for the convenience action button text.
  /// Defaults to foreground color if null.
  final Color? actionColor;

  final Color? backgroundColor;
  final Color? foregroundColor;
  final SnackBarBehavior behavior;
  final SnackToastVisualStyle? visualStyleOverride;
  final Color? titleColor;
  final TextStyle? titleStyleOverride;
  final Color? messageColorOverride;
  final TextStyle? messageStyleOverride;
  final double? minWidthOverride;
  final bool? wrapContentOverride;
  final BoxDecoration? decorationOverride;
  final double? fixedHeightOverride;
  final double? fixedWidthOverride;
}

/// Internal helper for displaying snackbars.
class SnackToastSnackbar {
  const SnackToastSnackbar._();

  static void showWithContext(BuildContext context, SnackbarParams params) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(_buildSnackBar(params));
  }

  static void showWithKey(
      GlobalKey<ScaffoldMessengerState> key, SnackbarParams params) {
    key.currentState
      ?..clearSnackBars()
      ..showSnackBar(_buildSnackBar(params));
  }

  static SnackBar buildSnackBar(SnackbarParams p) => _buildSnackBar(p);

  static SnackBar _buildSnackBar(SnackbarParams p) {
    final typeColor = p.backgroundColor ?? p.config.colorForType(p.type);
    final style = p.visualStyleOverride ?? p.config.visualStyle;
    final radius = p.config.defaultBorderRadius;

    // Determine background + foreground colors per visual style.
    final Color bg;
    final Color fg;
    switch (style) {
      case SnackToastVisualStyle.minimal:
        bg = Colors.white;
        fg = const Color(0xFF1A1A2E);
      case SnackToastVisualStyle.outlined:
        bg = Colors.transparent;
        fg = typeColor;
      case SnackToastVisualStyle.glass:
      case SnackToastVisualStyle.gradient:
        // Content widget handles the decoration; SnackBar bg is transparent.
        bg = Colors.transparent;
        fg = p.foregroundColor ?? Colors.white;
      default:
        bg = typeColor;
        fg = p.foregroundColor ?? Colors.white;
    }

    // Build the resolved action — explicit action wins; then convenience params.
    final SnackBarAction? resolvedAction = p.action ??
        (p.actionLabel != null
            ? SnackBarAction(
                label: p.actionLabel!,
                onPressed: p.onAction ?? () {},
                textColor: p.actionColor ?? fg,
                backgroundColor: Colors.transparent,
              )
            : null);

    final wrap = p.wrapContentOverride ?? p.config.wrapContent;

    Widget content = _SnackBarContent(
        params: p, typeColor: typeColor, fg: fg, style: style);

    // Wrap glass/gradient in their respective decorations.
    if (style == SnackToastVisualStyle.glass) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
              sigmaX: p.config.glassBlurIntensity,
              sigmaY: p.config.glassBlurIntensity),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: typeColor.withValues(alpha: 0.22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              boxShadow: [
                BoxShadow(
                    color: typeColor.withValues(alpha: 0.20),
                    blurRadius: 20,
                    offset: const Offset(0, 6))
              ],
            ),
            child: content,
          ),
        ),
      );
    } else if (style == SnackToastVisualStyle.gradient) {
      final c0 = typeColor;
      final c1 = _shiftHue(c0, 18);
      final c2 = _darken(c0, 0.18);
      content = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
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
        child: content,
      );
    }

    if (p.decorationOverride != null) {
      content = Container(
          decoration: p.decorationOverride,
          child: _SnackBarContent(
              params: p, typeColor: typeColor, fg: fg, style: style));
    }

    return SnackBar(
      duration: p.duration ?? p.config.defaultDuration,
      backgroundColor: bg,
      behavior: p.behavior,
      margin: p.behavior == SnackBarBehavior.floating
          ? p.config.defaultMargin
          : null,
      shape: p.behavior == SnackBarBehavior.floating
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius))
          : null,
      elevation: style == SnackToastVisualStyle.glass ? 0 : p.config.defaultElevation,
      action: resolvedAction,
      padding: EdgeInsets.zero,
      content: Container(
        constraints: BoxConstraints(
          minWidth: p.minWidthOverride ?? p.config.minWidth ?? 0.0,
        ),
        child: SizedBox(
          height:
              wrap ? null : (p.fixedHeightOverride ?? p.config.fixedHeight),
          width: wrap
              ? null
              : (p.fixedWidthOverride ??
                  p.config.fixedWidth ??
                  double.infinity),
          child: content,
        ),
      ),
    );
  }

  static Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  static Color _shiftHue(Color color, double degrees) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withHue((hsl.hue + degrees) % 360).toColor();
  }
}

class _SnackBarContent extends StatelessWidget {
  const _SnackBarContent({
    required this.params,
    required this.typeColor,
    required this.fg,
    required this.style,
  });

  final SnackbarParams params;
  final Color typeColor;
  final Color fg;
  final SnackToastVisualStyle style;

  Color get _iconColor => switch (style) {
        SnackToastVisualStyle.minimal => typeColor,
        SnackToastVisualStyle.outlined => typeColor,
        _ => Colors.white,
      };

  @override
  Widget build(BuildContext context) {
    final config = params.config;
    final wrap = params.wrapContentOverride ?? config.wrapContent;
    final leftBar = style == SnackToastVisualStyle.minimal
        ? Container(width: 4.5, color: typeColor)
        : null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leftBar != null) leftBar,
          Expanded(
            child: Padding(
              padding: config.defaultPadding,
              child: Row(
                children: [
                  if (config.showIcon) ...[
                    Container(
                      width: config.iconSize + 14,
                      height: config.iconSize + 14,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _iconColor.withValues(alpha: 0.18)),
                      child: Center(
                        child: Icon(config.iconForType(params.type),
                            color: _iconColor, size: config.iconSize),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Flexible(
                    child: Column(
                      mainAxisSize:
                          wrap ? MainAxisSize.min : MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (params.title != null) ...[
                          Text(
                            params.title!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: (params.titleStyleOverride ??
                                    config.titleStyle ??
                                    config.textStyle ??
                                    const TextStyle())
                                .copyWith(
                              color: params.titleColor ??
                                  config.titleColor ??
                                  fg,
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
                          params.message,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: (params.messageStyleOverride ??
                                  config.messageStyle ??
                                  config.textStyle ??
                                  const TextStyle())
                              .copyWith(
                            color: params.messageColorOverride ??
                                fg.withValues(
                                    alpha:
                                        params.title != null ? 0.88 : 1.0),
                            fontSize: 13.5,
                            height: 1.35,
                            decoration: TextDecoration.none,
                            decorationColor: Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
