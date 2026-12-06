import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

/// Real GPU refraction on supported renderers; the upstream renderer chooses
/// FakeGlass on unsupported platforms. Share one layer for related shapes.
class KayanLiquidGlassLayer extends StatelessWidget {
  const KayanLiquidGlassLayer({super.key, required this.child,
    this.enabled = true, this.forceFake = false});
  final Widget child;
  final bool enabled, forceFake;

  static bool available(BuildContext context, bool enabled) =>
      enabled && !(MediaQuery.maybeOf(context)?.highContrast ?? false);

  @override
  Widget build(BuildContext context) {
    if (!available(context, enabled)) return child;
    return LiquidGlassLayer(
      settings: LiquidGlassSettings.ios27Regular(
        brightness: Theme.of(context).brightness),
      fake: forceFake,
      child: child,
    );
  }
}

/// Place inside KayanLiquidGlassLayer with matching enabled flags.
/// The caller owns interactive semantics and content sizing.
class KayanLiquidGlassSurface extends StatelessWidget {
  const KayanLiquidGlassSurface({super.key, required this.child,
    this.radius = 24, this.enabled = true});
  final Widget child;
  final double radius;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final r = radius.isFinite ? radius.clamp(0, 128).toDouble() : 24.0;
    if (!KayanLiquidGlassLayer.available(context, enabled)) {
      final scheme = Theme.of(context).colorScheme;
      return ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: DecoratedBox(
          decoration: BoxDecoration(color: scheme.surface,
            borderRadius: BorderRadius.circular(r),
            border: Border.all(color: scheme.outline)),
          child: child,
        ),
      );
    }
    return LiquidGlass.auto(
      shape: LiquidRoundedSuperellipse(borderRadius: r),
      child: child,
    );
  }
}
