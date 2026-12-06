library;
export 'src/advanced.dart';
export 'src/liquid_glass.dart';
export 'src/interactive_tilt.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';

/// Bounded frosted glass; not a physically accurate liquid refraction shader.
class KayanGlass extends StatelessWidget {
  const KayanGlass({super.key, required this.child, this.blur = 12, this.enabled = true, this.radius = 20});
  final Widget child;
  final double blur, radius;
  final bool enabled;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final useBlur = enabled && !(MediaQuery.maybeOf(context)?.highContrast ?? false);
    final r = BorderRadius.circular(radius);
    final content = DecoratedBox(decoration: BoxDecoration(
      color: useBlur ? scheme.surface.withValues(alpha: .78) : scheme.surface,
      border: Border.all(color: scheme.outlineVariant), borderRadius: r),
      child: child);
    return ClipRRect(borderRadius: r, child: useBlur
      ? BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: blur.clamp(0, 24).toDouble(),
        sigmaY: blur.clamp(0, 24).toDouble()), child: content) : content);
  }
}

class KayanGlow extends StatelessWidget {
  const KayanGlow({super.key, required this.child, required this.color, this.enabled = true});
  final Widget child;
  final Color color;
  final bool enabled;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),
      boxShadow: enabled ? [BoxShadow(color: color.withValues(alpha: .28),
        blurRadius: 24, spreadRadius: 2)] : const []), child: child);
}

class KayanGradient extends StatelessWidget {
  const KayanGradient({super.key, required this.child, required this.colors});
  final Widget child;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => DecoratedBox(decoration: BoxDecoration(
    gradient: LinearGradient(begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: colors.length >= 2 ? colors : [Theme.of(context).colorScheme.primaryContainer,
        Theme.of(context).colorScheme.surface])), child: child);
}

class KayanParticles extends StatelessWidget {
  const KayanParticles({super.key, required this.progress, required this.color, this.count = 24});
  final double progress;
  final Color color;
  final int count;
  @override
  Widget build(BuildContext context) => IgnorePointer(child: RepaintBoundary(
    child: CustomPaint(painter: _ParticlePainter(
      (MediaQuery.maybeOf(context)?.disableAnimations ?? false) ? 0 : progress,
      color, count.clamp(0, 80).toInt()), size: Size.infinite)));
}
class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.progress, this.color, this.count);
  final double progress;
  final Color color;
  final int count;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.isFinite) return;
    final paint = Paint()..color = color.withValues(alpha: .45);
    for (var i = 0; i < count; i++) {
      final phase = i * 2.399963 + progress * 6.28;
      final x = size.width * (.5 + .42 * math.sin(phase));
      final y = size.height * (.5 + .42 * math.cos(phase * 1.3));
      canvas.drawCircle(Offset(x, y), 1.5 + i % 3, paint);
    }
  }
  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) =>
    progress != oldDelegate.progress || color != oldDelegate.color || count != oldDelegate.count;
}


