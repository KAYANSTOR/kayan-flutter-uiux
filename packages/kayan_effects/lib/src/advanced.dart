import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';

/// Runtime-effect gradient with an SDK gradient fallback. No background capture.
class KayanMesh extends StatefulWidget {
  const KayanMesh({super.key, required this.child, required this.a, required this.b,
    required this.c, this.phase = 0, this.enabled = true});
  final Widget child;
  final Color a, b, c;
  final double phase;
  final bool enabled;
  @override
  State<KayanMesh> createState() => _KayanMeshState();
}
class _KayanMeshState extends State<KayanMesh> {
  Future<ui.FragmentProgram>? program;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final fallback = DecoratedBox(decoration: BoxDecoration(
      gradient: LinearGradient(colors: [widget.a, widget.b, widget.c],
        begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd)),
      child: widget.child);
    if (!widget.enabled || (MediaQuery.maybeOf(context)?.highContrast ?? false)) return fallback;
    program ??= ui.FragmentProgram.fromAsset('packages/kayan_effects/shaders/kayan_mesh.frag');
    return FutureBuilder<ui.FragmentProgram>(future: program, builder: (context, snapshot) {
      if (!snapshot.hasData) return fallback;
      return CustomPaint(painter: _MeshPainter(snapshot.data!,
        widget.a, widget.b, widget.c, reduce ? 0 : widget.phase), child: widget.child);
    });
  }
}
class _MeshPainter extends CustomPainter {
  _MeshPainter(this.program, this.a, this.b, this.c, this.phase);
  final ui.FragmentProgram program;
  final Color a, b, c;
  final double phase;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.isFinite) return;
    final shader = program.fragmentShader();
    try {
      shader.setFloat(0, size.width);
      shader.setFloat(1, size.height);
      shader.setFloat(2, phase.isFinite ? phase : 0);
      final colors = [a, b, c];
      for (var i = 0; i < colors.length; i++) {
        shader.setFloat(3 + i * 3, colors[i].r);
        shader.setFloat(4 + i * 3, colors[i].g);
        shader.setFloat(5 + i * 3, colors[i].b);
      }
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    } finally {
      shader.dispose();
    }
  }
  @override
  bool shouldRepaint(covariant _MeshPainter oldDelegate) =>
    oldDelegate.phase != phase || oldDelegate.program != program ||
    oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c;
}

class KayanPerspective extends StatelessWidget {
  const KayanPerspective({super.key, required this.child, this.x = 0, this.y = 0});
  final Widget child;
  final double x, y;
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Transform(alignment: Alignment.center, transformHitTests: false,
      transform: Matrix4.identity()..setEntry(3, 2, .001)
        ..rotateX(reduced ? 0 : x.clamp(-.15, .15).toDouble())
        ..rotateY(reduced ? 0 : y.clamp(-.15, .15).toDouble()), child: child);
  }
}

class KayanAnimatedBorder extends StatelessWidget {
  const KayanAnimatedBorder({super.key, required this.child, required this.color,
    this.radius = 16});
  final Widget child;
  final Color color;
  final double radius;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
      ? Duration.zero : const Duration(milliseconds: 180),
    decoration: BoxDecoration(border: Border.all(color: color, width: 2),
      borderRadius: BorderRadius.circular(radius)), child: child);
}

