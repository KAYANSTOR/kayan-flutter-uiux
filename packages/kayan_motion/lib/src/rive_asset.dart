import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart' as rive;

/// A bounded local Rive asset with lifecycle-owned loading and state-machine
/// selection. The host supplies an accessible equivalent for reduced motion.
class KayanRiveAsset extends StatelessWidget {
  const KayanRiveAsset({super.key, required this.asset,
    required this.label, required this.fallback,
    required this.width, required this.height, this.artboard,
    this.stateMachine, this.active = true, this.useRiveRenderer = true,
    this.onLoaded})
    : assert(width > 0 && width < double.infinity),
      assert(height > 0 && height < double.infinity);

  final String asset, label;
  final String? artboard, stateMachine;
  final Widget fallback;
  final double width, height;
  final bool active, useRiveRenderer;
  /// Controller is borrowed; the host must not dispose it or retain it
  /// after this player unmounts.
  final ValueChanged<rive.RiveWidgetController>? onLoaded;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      label: label,
      child: SizedBox(
        width: width, height: height,
        child: ClipRect(
          child: active && !reduced && TickerMode.valuesOf(context).enabled
            ? _RivePlayer(
                key: ValueKey((asset, artboard, stateMachine, useRiveRenderer)),
                config: this)
            : fallback,
        ),
      ),
    );
  }
}

class _RivePlayer extends StatefulWidget {
  const _RivePlayer({super.key, required this.config});
  final KayanRiveAsset config;
  @override
  State<_RivePlayer> createState() => _RivePlayerState();
}

class _RivePlayerState extends State<_RivePlayer> {
  late final Future<bool> initialized = _initialize();
  rive.FileLoader? loader;

  Future<bool> _initialize() async {
    try {
      return await rive.RiveNative.init();
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    loader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    return FutureBuilder<bool>(
      future: initialized,
      builder: (context, snapshot) {
        if (snapshot.data != true) return config.fallback;
        loader ??= rive.FileLoader.fromAsset(config.asset,
          riveFactory: config.useRiveRenderer && rive.Factory.rive.isSupported
              ? rive.Factory.rive : rive.Factory.flutter);
        return rive.RiveWidgetBuilder(
      fileLoader: loader!,
      artboardSelector: config.artboard == null
        ? const rive.ArtboardDefault() : rive.ArtboardNamed(config.artboard!),
      stateMachineSelector: config.stateMachine == null
        ? const rive.StateMachineDefault()
        : rive.StateMachineNamed(config.stateMachine!),
      onLoaded: (state) => widget.config.onLoaded?.call(state.controller),
      builder: (context, state) => switch (state) {
        rive.RiveLoaded() => rive.RiveWidget(
          controller: state.controller, fit: rive.Fit.contain),
        _ => config.fallback,
      },
    );
      },
    );
  }
}
