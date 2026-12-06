import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

// Run from example/: flutter run -t tool/device_render_probe.dart -d DEVICE_ID
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ui.FragmentShader? shader;
  String? shaderError;
  try {
    final program = await ui.FragmentProgram.fromAsset(
      'assets/shaders/shader.frag',
    );
    shader = program.fragmentShader();
  } catch (error) {
    shaderError = error.toString();
  }
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: DeviceRenderProbe(shader: shader, shaderError: shaderError),
    ),
  );
}

class DeviceRenderProbe extends StatefulWidget {
  const DeviceRenderProbe({super.key, this.shader, this.shaderError});

  final ui.FragmentShader? shader;
  final String? shaderError;

  @override
  State<DeviceRenderProbe> createState() => _DeviceRenderProbeState();
}

class _DeviceRenderProbeState extends State<DeviceRenderProbe>
    with SingleTickerProviderStateMixin {
  static const duration = Duration(milliseconds: 1800);
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: duration,
  )..repeat(reverse: true);
  bool playing = true;

  @override
  void dispose() {
    controller.dispose();
    widget.shader?.dispose();
    super.dispose();
  }

  Widget animate(Widget child, Effect effect) => Animate(
    controller: controller,
    autoPlay: false,
    effects: [effect],
    child: child,
  );

  Widget sample(String label, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Container(
          constraints: const BoxConstraints(minHeight: 62),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black26),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: child,
          ),
        ),
      ],
    ),
  );

  static const text = Text(
    'Aa 0123 · Flutter',
    style: TextStyle(fontSize: 18, color: Colors.black),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Render probe · #149 / #78')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Escala 0.7 → 1.4 · 1800 ms por dirección · curva lineal. '
            'Referencia nativa y cuatro filtros comparten el mismo controlador.',
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () {
              setState(() {
                playing = !playing;
                if (playing) {
                  controller.repeat(reverse: true);
                } else {
                  controller.stop();
                }
              });
            },
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            label: Text(playing ? 'Pausar comparación' : 'Continuar'),
          ),
          const SizedBox(height: 12),
          sample(
            'Referencia Flutter: Transform.scale (sin filtro)',
            AnimatedBuilder(
              animation: controller,
              child: text,
              builder: (_, child) => Transform.scale(
                scale: 0.7 + 0.7 * controller.value,
                child: child,
              ),
            ),
          ),
          for (final quality in <FilterQuality?>[
            null,
            FilterQuality.low,
            FilterQuality.medium,
            FilterQuality.high,
          ])
            sample(
              'filterQuality: ${quality?.name ?? 'null (predeterminado)'}',
              animate(
                text,
                ScaleEffect(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.4, 1.4),
                  duration: duration,
                  curve: Curves.linear,
                  filterQuality: quality,
                ),
              ),
            ),
          for (final mode in [BlendMode.color, BlendMode.srcATop])
            sample(
              'ColorEffect: rojo → azul · ${mode.name}',
              animate(
                const FlutterLogo(size: 48),
                ColorEffect(
                  duration: duration,
                  begin: Colors.red,
                  end: Colors.blue,
                  blendMode: mode,
                ),
              ),
            ),
          sample(
            'Shimmer',
            animate(
              text,
              const ShimmerEffect(duration: duration, color: Colors.blue),
            ),
          ),
          sample(
            'Blur: 0 → 3',
            animate(
              text,
              const BlurEffect(
                duration: duration,
                begin: Offset.zero,
                end: Offset(3, 3),
              ),
            ),
          ),
          if (widget.shader != null)
            sample(
              'Shader: assets/shaders/shader.frag',
              animate(
                const Padding(padding: EdgeInsets.all(12), child: text),
                ShaderEffect(duration: duration, shader: widget.shader),
              ),
            )
          else
            Text('Shader no disponible: ${widget.shaderError}'),
        ],
      ),
    ),
  );
}
