import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';

/// Plays a host-owned, licensed local Lottie composition.
///
/// The host controls [active] for offscreen items. No asset is loaded when
/// reduced motion is requested, the host disables playback, or its ticker
/// subtree is disabled. [fallback] must be a static, decorative widget.
class KayanLottieAsset extends StatelessWidget {
  const KayanLottieAsset({
    super.key,
    required this.asset,
    required this.label,
    required this.fallback,
    required this.width,
    required this.height,
    this.package,
    this.active = true,
    this.repeat = false,
    this.fit = BoxFit.contain,
  }) : assert(width > 0 && width < double.infinity),
       assert(height > 0 && height < double.infinity);

  final String asset;
  final String label;
  final Widget fallback;
  final double width;
  final double height;
  final String? package;
  final bool active;
  final bool repeat;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final play = active && !reduced && TickerMode.valuesOf(context).enabled;
    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRect(
          child: play
              ? Lottie.asset(
                  asset,
                  key: ValueKey((asset, package)),
                  package: package,
                  width: width,
                  height: height,
                  fit: fit,
                  repeat: repeat,
                  frameRate: FrameRate.composition,
                  errorBuilder: (context, error, stackTrace) => fallback,
                )
              : fallback,
        ),
      ),
    );
  }
}
