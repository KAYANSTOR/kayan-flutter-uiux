import 'dart:async';

import 'package:flutter/material.dart';
import '../core/snacktoast_animation.dart';
import '../core/snacktoast_config.dart';
import '../core/snacktoast_position.dart';
import '../core/snacktoast_priority.dart';
import '../core/snacktoast_queue.dart';
import '../core/snacktoast_style.dart';
import '../core/snacktoast_type.dart';
import '../snackbar/snacktoast_snackbar.dart';
import '../toast/toast_controller.dart';
import '../toast/toast_overlay_entry.dart';

/// Primary static facade for the snacktoast package.
class SnackToastKit {
  SnackToastKit._();

  static SnackToastConfig _config = const SnackToastConfig();
  static SnackToastQueue _queue =
      SnackToastQueue(maxSize: _config.maxQueueSize);

  /// Global key for [NavigatorState] — attach to [MaterialApp.navigatorKey].
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Global key for [ScaffoldMessengerState] — attach to
  /// [MaterialApp.scaffoldMessengerKey].
  static GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static final List<ToastController> _activeToasts = [];

  /// Resets global configuration, queue, and keys to their initial state.
  /// Useful for widget testing.
  static void reset() {
    _config = const SnackToastConfig();
    _queue = SnackToastQueue(maxSize: _config.maxQueueSize);
    navigatorKey = GlobalKey<NavigatorState>();
    scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
    _activeToasts.clear();
  }

  /// Applies a new global configuration to all subsequent notifications.
  static void configure(SnackToastConfig config) {
    _config = config;
    _queue = SnackToastQueue(maxSize: config.maxQueueSize);
  }

  /// Returns the current global configuration.
  static SnackToastConfig get config => _config;

  // ── Toast ────────────────────────────────────────────────────────────────

  /// Shows a toast notification.
  ///
  /// [message] is the body text.
  /// [context] is optional when [navigatorKey] is attached to [MaterialApp].
  /// [priority] controls queue position — [SnackToastPriority.high] jumps to front.
  /// [actionLabel] + [onAction] add an inline action button.
  /// [queued] if false, bypasses the queue and shows immediately.
  static void toast(
    String message, {
    BuildContext? context,
    String? title,
    SnackToastType type = SnackToastType.info,
    SnackToastPosition? position,
    Duration? duration,
    Widget? customIcon,
    Color? backgroundColor,
    Color? foregroundColor,
    Widget? customWidget,
    SnackToastAnimation? animationStyle,
    SnackToastVisualStyle? visualStyle,
    VoidCallback? onDismissed,
    VoidCallback? onTap,
    bool queued = true,
    SnackToastPriority priority = SnackToastPriority.normal,
    Color? titleColor,
    TextStyle? titleStyle,
    Color? messageColor,
    TextStyle? messageStyle,
    double? minWidth,
    bool? wrapContent,
    BoxDecoration? decorationOverride,
    double? fixedHeight,
    double? fixedWidth,
    String? actionLabel,
    VoidCallback? onAction,
    Color? actionColor,
  }) {
    final overlayState = _resolveOverlayState(context);
    if (overlayState == null) {
      assert(false, '[snacktoast] Cannot find OverlayState.');
      return;
    }

    Future<void> task() => _showToastInternal(
          overlayState: overlayState,
          message: message,
          title: title,
          type: type,
          position: position ?? _config.defaultPosition,
          duration: duration,
          customIcon: customIcon,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          customWidget: customWidget,
          animationStyleOverride: animationStyle,
          visualStyleOverride: visualStyle,
          onDismissed: onDismissed,
          onTap: onTap,
          titleColor: titleColor,
          titleStyle: titleStyle,
          messageColor: messageColor,
          messageStyle: messageStyle,
          minWidth: minWidth,
          wrapContent: wrapContent,
          decorationOverride: decorationOverride,
          fixedHeight: fixedHeight,
          fixedWidth: fixedWidth,
          actionLabel: actionLabel,
          onAction: onAction,
          actionColor: actionColor,
        );

    if (queued) {
      _queue.enqueue(task,
          highPriority: priority == SnackToastPriority.high);
    } else {
      task();
    }
  }

  static Future<void> _showToastInternal({
    required OverlayState overlayState,
    required String message,
    required SnackToastType type,
    required SnackToastPosition position,
    String? title,
    Duration? duration,
    Widget? customIcon,
    Color? backgroundColor,
    Color? foregroundColor,
    Widget? customWidget,
    SnackToastAnimation? animationStyleOverride,
    SnackToastVisualStyle? visualStyleOverride,
    VoidCallback? onDismissed,
    VoidCallback? onTap,
    Color? titleColor,
    TextStyle? titleStyle,
    Color? messageColor,
    TextStyle? messageStyle,
    double? minWidth,
    bool? wrapContent,
    BoxDecoration? decorationOverride,
    double? fixedHeight,
    double? fixedWidth,
    String? actionLabel,
    VoidCallback? onAction,
    Color? actionColor,
  }) {
    final completer = _HostCompleter();
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => ToastOverlayHost(
        overlayState: overlayState,
        config: _config,
        message: message,
        title: title,
        type: type,
        position: position,
        duration: duration,
        customIcon: customIcon,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        customWidget: customWidget,
        animationStyleOverride: animationStyleOverride,
        visualStyleOverride: visualStyleOverride,
        onTap: onTap,
        titleColor: titleColor,
        titleStyle: titleStyle,
        messageColor: messageColor,
        messageStyle: messageStyle,
        minWidth: minWidth,
        wrapContent: wrapContent,
        decorationOverride: decorationOverride,
        fixedHeight: fixedHeight,
        fixedWidth: fixedWidth,
        actionLabel: actionLabel,
        onAction: onAction,
        actionColor: actionColor,
        onReady: (controller) {
          _activeToasts.add(controller);
          completer.controller = controller;
        },
        onDismissed: () {
          entry.remove();
          _activeToasts.removeWhere((c) => c == completer.controller);
          onDismissed?.call();
          completer.complete();
        },
      ),
    );

    overlayState.insert(entry);
    return completer.future;
  }

  // ── Snackbar ─────────────────────────────────────────────────────────────

  /// Shows a snackbar via [ScaffoldMessenger].
  ///
  /// [actionLabel] + [onAction] + [actionColor] build a themed action button
  /// automatically. Pass [action] to use a pre-built [SnackBarAction] instead.
  static void snackbar(
    String message, {
    BuildContext? context,
    String? title,
    SnackToastType type = SnackToastType.info,
    Duration? duration,
    SnackBarAction? action,
    String? actionLabel,
    VoidCallback? onAction,
    Color? actionColor,
    Color? backgroundColor,
    Color? foregroundColor,
    SnackBarBehavior behavior = SnackBarBehavior.floating,
    SnackToastVisualStyle? visualStyle,
    Color? titleColor,
    TextStyle? titleStyle,
    Color? messageColor,
    TextStyle? messageStyle,
    double? minWidth,
    bool? wrapContent,
    BoxDecoration? decorationOverride,
    double? fixedHeight,
    double? fixedWidth,
  }) {
    final params = SnackbarParams(
      message: message,
      title: title,
      type: type,
      config: _config,
      duration: duration,
      action: action,
      actionLabel: actionLabel,
      onAction: onAction,
      actionColor: actionColor,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      behavior: behavior,
      visualStyleOverride: visualStyle,
      titleColor: titleColor,
      titleStyleOverride: titleStyle,
      messageColorOverride: messageColor,
      messageStyleOverride: messageStyle,
      minWidthOverride: minWidth,
      wrapContentOverride: wrapContent,
      decorationOverride: decorationOverride,
      fixedHeightOverride: fixedHeight,
      fixedWidthOverride: fixedWidth,
    );

    if (context != null) {
      SnackToastSnackbar.showWithContext(context, params);
    } else {
      SnackToastSnackbar.showWithKey(scaffoldMessengerKey, params);
    }
  }

  // ── Convenience — toasts ─────────────────────────────────────────────────

  /// Shows a success toast.
  static void success(
    String message, {
    BuildContext? context,
    String? title,
    SnackToastVisualStyle? visualStyle,
    SnackToastAnimation? animationStyle,
    String? actionLabel,
    VoidCallback? onAction,
    VoidCallback? onDismissed,
    SnackToastPriority priority = SnackToastPriority.normal,
  }) =>
      toast(message,
          context: context,
          title: title,
          type: SnackToastType.success,
          visualStyle: visualStyle,
          animationStyle: animationStyle,
          actionLabel: actionLabel,
          onAction: onAction,
          onDismissed: onDismissed,
          priority: priority);

  /// Shows an error toast.
  static void error(
    String message, {
    BuildContext? context,
    String? title,
    SnackToastVisualStyle? visualStyle,
    SnackToastAnimation? animationStyle,
    String? actionLabel,
    VoidCallback? onAction,
    VoidCallback? onDismissed,
    SnackToastPriority priority = SnackToastPriority.high,
  }) =>
      toast(message,
          context: context,
          title: title,
          type: SnackToastType.error,
          visualStyle: visualStyle,
          animationStyle: animationStyle,
          actionLabel: actionLabel,
          onAction: onAction,
          onDismissed: onDismissed,
          priority: priority);

  /// Shows a warning toast.
  static void warning(
    String message, {
    BuildContext? context,
    String? title,
    SnackToastVisualStyle? visualStyle,
    SnackToastAnimation? animationStyle,
    String? actionLabel,
    VoidCallback? onAction,
    VoidCallback? onDismissed,
    SnackToastPriority priority = SnackToastPriority.normal,
  }) =>
      toast(message,
          context: context,
          title: title,
          type: SnackToastType.warning,
          visualStyle: visualStyle,
          animationStyle: animationStyle,
          actionLabel: actionLabel,
          onAction: onAction,
          onDismissed: onDismissed,
          priority: priority);

  /// Shows an info toast.
  static void info(
    String message, {
    BuildContext? context,
    String? title,
    SnackToastVisualStyle? visualStyle,
    SnackToastAnimation? animationStyle,
    String? actionLabel,
    VoidCallback? onAction,
    VoidCallback? onDismissed,
    SnackToastPriority priority = SnackToastPriority.normal,
  }) =>
      toast(message,
          context: context,
          title: title,
          type: SnackToastType.info,
          visualStyle: visualStyle,
          animationStyle: animationStyle,
          actionLabel: actionLabel,
          onAction: onAction,
          onDismissed: onDismissed,
          priority: priority);

  // ── Convenience — snackbars ──────────────────────────────────────────────

  /// Shows a success snackbar.
  static void snackbarSuccess(String message,
          {BuildContext? context,
          String? title,
          String? actionLabel,
          VoidCallback? onAction}) =>
      snackbar(message,
          context: context,
          title: title,
          type: SnackToastType.success,
          actionLabel: actionLabel,
          onAction: onAction);

  /// Shows an error snackbar.
  static void snackbarError(String message,
          {BuildContext? context,
          String? title,
          String? actionLabel,
          VoidCallback? onAction}) =>
      snackbar(message,
          context: context,
          title: title,
          type: SnackToastType.error,
          actionLabel: actionLabel,
          onAction: onAction);

  /// Shows a warning snackbar.
  static void snackbarWarning(String message,
          {BuildContext? context,
          String? title,
          String? actionLabel,
          VoidCallback? onAction}) =>
      snackbar(message,
          context: context,
          title: title,
          type: SnackToastType.warning,
          actionLabel: actionLabel,
          onAction: onAction);

  /// Shows an info snackbar.
  static void snackbarInfo(String message,
          {BuildContext? context,
          String? title,
          String? actionLabel,
          VoidCallback? onAction}) =>
      snackbar(message,
          context: context,
          title: title,
          type: SnackToastType.info,
          actionLabel: actionLabel,
          onAction: onAction);

  // ── Lifecycle ────────────────────────────────────────────────────────────

  /// Dismisses all visible toasts and clears the pending queue.
  static void dismissAll() {
    for (final controller in List<ToastController>.from(_activeToasts)) {
      controller.dismiss();
    }
    _queue.clear();
  }

  static OverlayState? _resolveOverlayState(BuildContext? context) {
    if (context != null) return Overlay.of(context);
    return navigatorKey.currentState?.overlay;
  }
}

class _HostCompleter {
  ToastController? controller;
  final _completer = Completer<void>();
  Future<void> get future => _completer.future;
  void complete() {
    if (!_completer.isCompleted) _completer.complete();
  }
}
