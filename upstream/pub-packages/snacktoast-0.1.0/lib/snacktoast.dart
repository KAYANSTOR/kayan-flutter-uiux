/// SnackToast — animated notification system for Flutter.
///
/// Quick start:
/// ```dart
/// import 'package:snacktoast/snacktoast.dart';
///
/// SnackToastKit.configure(const SnackToastConfig(
///   defaultPosition: SnackToastPosition.bottom,
///   visualStyle: SnackToastVisualStyle.gradient,
///   animationStyle: SnackToastAnimation.bounceUp,
///   showProgressBar: true,
///   hapticFeedback: true,
/// ));
///
/// // Context-free via navigatorKey:
/// SnackToastKit.success('Saved!');
/// SnackToastKit.error('Network error', animationStyle: SnackToastAnimation.glitchReveal);
///
/// // With action button:
/// SnackToastKit.toast(
///   'Message deleted',
///   type: SnackToastType.info,
///   actionLabel: 'UNDO',
///   onAction: () => restoreMessage(),
/// );
///
/// // High-priority (jumps queue):
/// SnackToastKit.error('Critical failure',
///   priority: SnackToastPriority.high,
/// );
/// ```
library;

export 'src/core/snacktoast_animation.dart';
export 'src/core/snacktoast_config.dart';
export 'src/core/snacktoast_position.dart';
export 'src/core/snacktoast_priority.dart';
export 'src/core/snacktoast_style.dart';
export 'src/core/snacktoast_type.dart';
export 'src/notifier/snacktoast_kit_impl.dart';
export 'src/snackbar/snacktoast_snackbar.dart' show SnackbarParams;
export 'src/toast/toast_widget.dart';

export 'package:flutter/material.dart' show SnackBarAction, SnackBarBehavior;
