import 'package:flutter/widgets.dart';

/// Represents a single interactive item within the `FlareBottomBar`.
///
/// Designed cleanly as part of the Flare UI ecosystem, this model binds an
/// [icon] to an optional, highly descriptive [title].
///
/// Example:
/// ```dart
/// FlareBarItem(
///   icon: Icons.home_rounded,
///   title: 'Home',
/// )
/// ```
class FlareBarItem {
  /// The main visual icon for this tab item.
  ///
  /// It is highly recommended to use `Icons.*_rounded` styling to
  /// match the premium aesthetics of the Flare ecosystem.
  final IconData icon;

  /// An optional string identifier or title for accessibility and clarity.
  ///
  /// This text is not rendered by default to preserve the ultra-minimal
  /// minimalist design language, but can be retrieved for analytics or semantics.
  final String? title;

  /// Creates a [FlareBarItem] requiring an [icon].
  const FlareBarItem({required this.icon, this.title});
}
