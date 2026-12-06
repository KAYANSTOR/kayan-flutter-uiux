import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../code_sample.dart';
import '../demo_playback.dart';

class EverythingView extends StatefulWidget {
  static ui.FragmentShader? shader;
  const EverythingView({super.key});

  @override
  State<EverythingView> createState() => _EverythingViewState();
}

class _EverythingViewState extends State<EverythingView> {
  String _query = '';
  String _category = 'All';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static final demos = <_Demo>[
    _Demo(
      "fade+tint+blur+scale",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .fadeIn(curve: Curves.easeOutCirc)\n                .untint(color: Colors.white)\n                .blurXY(begin: 16)\n                .scaleXY(begin: 1.5);",
      (a) => a
          .fadeIn(curve: Curves.easeOutCirc)
          .untint(color: Colors.white)
          .blurXY(begin: 16)
          .scaleXY(begin: 1.5),
    ),
    _Demo(
      "fade+blur+move",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .fadeIn(curve: Curves.easeOutExpo)\n                .blurY(begin: 32)\n                .slideY(begin: -0.4, end: 0.4);",
      (a) => a
          .fadeIn(curve: Curves.easeOutExpo)
          .blurY(begin: 32)
          .slideY(begin: -0.4, end: 0.4),
    ),
    _Demo(
      "scale",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .scale(begin: const Offset(2, 0), curve: Curves.elasticOut);",
      (a) => a.scale(begin: const Offset(2, 0), curve: Curves.elasticOut),
    ),
    _Demo(
      "scale+move+elevation",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .scaleXY(end: 1.15, curve: Curves.easeOutBack)\n                .moveY(end: -10)\n                .elevation(end: 24);",
      (a) => a
          .scaleXY(end: 1.15, curve: Curves.easeOutBack)
          .moveY(end: -10)
          .elevation(end: 24),
    ),
    _Demo(
      "shimmer+rotate",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shimmer(\n                  blendMode: BlendMode.dstIn,\n                  angle: pi / 4,\n                  size: 3,\n                  curve: Curves.easeInOutCirc,\n                )\n                .rotate(begin: -pi / 12);",
      (a) => a
          .shimmer(
            blendMode: BlendMode.dstIn,
            angle: pi / 4,
            size: 3,
            curve: Curves.easeInOutCirc,
          )
          .rotate(begin: -pi / 12),
    ),
    _Demo(
      "shimmer+elevation+flip",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shimmer(angle: -pi / 2, size: 3, curve: Curves.easeOutCubic)\n                .elevation(begin: 24, end: 2)\n                .flip();",
      (a) => a
          .shimmer(angle: -pi / 2, size: 3, curve: Curves.easeOutCubic)
          .elevation(begin: 24, end: 2)
          .flip(),
    ),
    _Demo(
      "shake+scale+tint",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shake(curve: Curves.easeInOutCubic, hz: 3)\n                .scaleXY(begin: 0.8)\n                .tint(color: Colors.red, end: 0.6);",
      (a) => a
          .shake(curve: Curves.easeInOutCubic, hz: 3)
          .scaleXY(begin: 0.8)
          .tint(color: Colors.red, end: 0.6),
    ),
    _Demo(
      "shake+slide+slide",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shake(curve: Curves.easeInOut, hz: 0.5)\n                .slideX(curve: Curves.easeOut, begin: -0.4, end: 0.4)\n                .slideY(curve: Curves.bounceOut, begin: -0.4, end: 0.4);",
      (a) => a
          .shake(curve: Curves.easeInOut, hz: 0.5)
          .slideX(curve: Curves.easeOut, begin: -0.4, end: 0.4)
          .slideY(curve: Curves.bounceOut, begin: -0.4, end: 0.4),
    ),
    _Demo(
      "boxShadow+scale",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .boxShadow(\n                  end: const BoxShadow(\n                    blurRadius: 4,\n                    color: Colors.white,\n                    spreadRadius: 3,\n                  ),\n                  curve: Curves.easeOutExpo,\n                )\n                .scaleXY(end: 1.1, curve: Curves.easeOutCirc);",
      (a) => a
          .boxShadow(
            end: const BoxShadow(
              blurRadius: 4,
              color: Colors.white,
              spreadRadius: 3,
            ),
            curve: Curves.easeOutExpo,
          )
          .scaleXY(end: 1.1, curve: Curves.easeOutCirc),
    ),
    _Demo(
      "slide+flip+scale+tint",
      "Combinations",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .slideX(begin: 1)\n                .flipH(begin: -1, alignment: Alignment.centerRight)\n                .scaleXY(begin: 0.75, curve: Curves.easeInOutQuad)\n                .untint(begin: 0.6);",
      (a) => a
          .slideX(begin: 1)
          .flipH(begin: -1, alignment: Alignment.centerRight)
          .scaleXY(begin: 0.75, curve: Curves.easeInOutQuad)
          .untint(begin: 0.6),
    ),
    _Demo(
      "align",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .align();",
      (a) => a.align(),
    ),
    _Demo(
      "blurX",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .blurX();",
      (a) => a.blurX(),
    ),
    _Demo(
      "blurY",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .blurY();",
      (a) => a.blurY(),
    ),
    _Demo(
      "blurXY",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .blurXY();",
      (a) => a.blurXY(),
    ),
    _Demo(
      "boxShadow",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .boxShadow();",
      (a) => a.boxShadow(),
    ),
    _Demo(
      "color",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .color();",
      (a) => a.color(),
    ),
    _Demo(
      "crossfade",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .crossfade(\n              builder: (_) {\n                return Container(\n                  width: _boxSize,\n                  height: _boxSize,\n                  color: const Color(0xFFDDAA00),\n                  alignment: Alignment.center,\n                  child: const Icon(Icons.sentiment_very_satisfied, size: 60),\n                );\n              },\n            );",
      (a) => a.crossfade(
        builder: (_) {
          return Container(
            width: _boxSize,
            height: _boxSize,
            color: const Color(0xFFDDAA00),
            alignment: Alignment.center,
            child: const Icon(Icons.sentiment_very_satisfied, size: 60),
          );
        },
      ),
    ),
    _Demo(
      "custom",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .custom(\n              builder: (_, val, child) {\n                val = val * pi * 2 - pi / 2;\n                return Transform.translate(\n                  offset: Offset(cos(val) * 24, sin(val) * 24),\n                  child: Transform.scale(scale: 0.66, child: child),\n                );\n              },\n            );",
      (a) => a.custom(
        builder: (_, val, child) {
          val = val * pi * 2 - pi / 2;
          return Transform.translate(
            offset: Offset(cos(val) * 24, sin(val) * 24),
            child: Transform.scale(scale: 0.66, child: child),
          );
        },
      ),
    ),
    _Demo(
      "elevation",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .elevation();",
      (a) => a.elevation(),
    ),
    _Demo(
      "fadeIn",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .fadeIn();",
      (a) => a.fadeIn(),
    ),
    _Demo(
      "fadeOut",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .fadeOut();",
      (a) => a.fadeOut(),
    ),
    _Demo(
      "flipH",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .flipH();",
      (a) => a.flipH(),
    ),
    _Demo(
      "flipV",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .flipV();",
      (a) => a.flipV(),
    ),
    _Demo(
      "followPath",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .followPath(\n              path: Path()\n                ..moveTo(-40, -40)\n                ..quadraticBezierTo(-40, 40, 40, 40),\n              rotate: true,\n            );",
      (a) => a.followPath(
        path: Path()
          ..moveTo(-40, -40)
          ..quadraticBezierTo(-40, 40, 40, 40),
        rotate: true,
      ),
    ),
    _Demo(
      "moveX",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .moveX();",
      (a) => a.moveX(),
    ),
    _Demo(
      "moveY",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .moveY();",
      (a) => a.moveY(),
    ),
    _Demo(
      "rotate",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .rotate();",
      (a) => a.rotate(),
    ),
    _Demo(
      "saturate",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .saturate();",
      (a) => a.saturate(),
    ),
    _Demo(
      "desaturate",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .desaturate();",
      (a) => a.desaturate(),
    ),
    _Demo(
      "scaleX",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .scaleX();",
      (a) => a.scaleX(),
    ),
    _Demo(
      "scaleY",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .scaleY();",
      (a) => a.scaleY(),
    ),
    _Demo(
      "scaleXY",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .scaleXY();",
      (a) => a.scaleXY(),
    ),
    _Demo(
      "shake",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shake();",
      (a) => a.shake(),
    ),
    _Demo(
      "shakeX",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shakeX();",
      (a) => a.shakeX(),
    ),
    _Demo(
      "shakeY",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shakeY();",
      (a) => a.shakeY(),
    ),
    _Demo(
      "shader",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shader(shader: EverythingView.shader);",
      (a) => a.shader(shader: EverythingView.shader),
    ),
    _Demo(
      "shimmer",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .shimmer();",
      (a) => a.shimmer(),
    ),
    _Demo(
      "slideX",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .slideX();",
      (a) => a.slideX(),
    ),
    _Demo(
      "slideY",
      "Movement",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .slideY();",
      (a) => a.slideY(),
    ),
    _Demo(
      "swap",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .swap(builder: (_, __) => const Text('HELLO!'));",
      (a) => a.swap(builder: (_, __) => const Text('HELLO!')),
    ),
    _Demo(
      "swap (child)",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .swap(\n              builder: (_, child) {\n                return Opacity(opacity: 0.5, child: child!);\n              },\n            );",
      (a) => a.swap(
        builder: (_, child) {
          return Opacity(opacity: 0.5, child: child!);
        },
      ),
    ),
    _Demo(
      "tint",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .tint();",
      (a) => a.tint(),
    ),
    _Demo(
      "untint",
      "Appearance",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .untint();",
      (a) => a.untint(),
    ),
    _Demo(
      "toggle",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .toggle(\n              builder: (_, b, child) {\n                return Container(\n                  color: b ? Colors.purple : Colors.yellow,\n                  padding: const EdgeInsets.all(8),\n                  child: child,\n                );\n              },\n            );",
      (a) => a.toggle(
        builder: (_, b, child) {
          return Container(
            color: b ? Colors.purple : Colors.yellow,
            padding: const EdgeInsets.all(8),
            child: child,
          );
        },
      ),
    ),
    _Demo(
      "hide",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .hide();",
      (a) => a.hide(),
    ),
    _Demo(
      "show",
      "Visibility",
      "box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .show();",
      (a) => a.show(),
    ),
    _Demo(
      'width',
      'Layout',
      'box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .width(begin: 40, end: 120);',
      (a) => a.width(begin: 40, end: 120),
    ),
    _Demo(
      'sizePct',
      'Layout',
      'box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .sizePct(begin: const Offset(.5, .5), end: const Offset(1, 1));',
      (a) => a.sizePct(begin: const Offset(.5, .5), end: const Offset(1, 1)),
    ),
    _Demo(
      'fadeInUp',
      'Presets',
      'box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .fadeInUp();',
      (a) => a.fadeInUp(),
    ),
    _Demo(
      'flipInX',
      'Presets',
      'box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .flipInX();',
      (a) => a.flipInX(),
    ),
    _Demo(
      'zoomIn',
      'Presets',
      'box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .zoomIn();',
      (a) => a.zoomIn(),
    ),
    _Demo(
      'bounceIn',
      'Presets',
      'box.animate()\n  .effect(duration: 3000.ms)\n  .effect(delay: 750.ms, duration: 1500.ms)\n  .bounceIn();',
      (a) => a.bounceIn(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = demos
        .where(
          (demo) =>
              (_category == 'All' || demo.category == _category) &&
              demo.name.toLowerCase().contains(_query.toLowerCase().trim()),
        )
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = max(
          1,
          (constraints.maxWidth / (240 * textScale.clamp(1, 1.5))).floor(),
        );
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _search,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        labelText: 'Search effects',
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () => setState(() {
                                  _search.clear();
                                  _query = '';
                                }),
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final category in [
                          'All',
                          'Combinations',
                          'Movement',
                          'Appearance',
                          'Visibility',
                          'Layout',
                          'Presets',
                        ])
                          FilterChip(
                            label: Text(category),
                            selected: _category == category,
                            onSelected: (_) =>
                                setState(() => _category = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${visible.length} effects · Open code to copy a chain',
                    ),
                  ],
                ),
              ),
            ),
            if (visible.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No matching effects. Try another name or choose All.',
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: 260 + 50 * (textScale - 1),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final demo = visible[index];
                  return _DemoCard(key: ValueKey(demo.name), demo: demo);
                }, childCount: visible.length),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Demo {
  const _Demo(this.name, this.category, this.code, this.effects);
  final String name;
  final String category;
  final String code;
  final Animate Function(Animate) effects;
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({super.key, required this.demo});
  final _Demo demo;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF1B2430),
      border: Border.all(color: const Color(0xFF2D3A4A)),
      borderRadius: BorderRadius.circular(12),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Expanded(
          child: Center(
            child: demo.name == 'shader' && EverythingView.shader == null
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Shader unavailable on this device',
                      textAlign: TextAlign.center,
                    ),
                  )
                : DemoAnimation(
                    effects: (a) => demo.effects(
                      a
                          .effect(duration: 3000.ms)
                          .effect(delay: 750.ms, duration: 1500.ms),
                    ),
                    child: Container(
                      width: _boxSize,
                      height: _boxSize,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.red, Colors.green, Colors.blue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            demo.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        TextButton.icon(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(demo.name),
              content: SizedBox(
                width: 620,
                child: SingleChildScrollView(
                  child: CodeSample(code: demo.code),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          icon: const Icon(Icons.code, size: 18),
          label: Text(
            'View code',
            semanticsLabel: 'View code for ${demo.name}',
          ),
        ),
      ],
    ),
  );
}

const double _boxSize = 80;
