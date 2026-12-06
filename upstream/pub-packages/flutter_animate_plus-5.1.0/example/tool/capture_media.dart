// Run from example: flutter test tool/capture_media.dart --dart-define=FLUTTER_ROOT=/path/to/flutter
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:example/main.dart';
import 'package:example/examples/everything_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('capture actual demo frames for documentation', (tester) async {
    const sdk = String.fromEnvironment('FLUTTER_ROOT');
    if (sdk.isEmpty) {
      throw StateError('Pass --dart-define=FLUTTER_ROOT=/path/to/flutter');
    }
    final fonts = '$sdk/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      for (final family in ['Roboto', 'monospace', 'MaterialIcons']) {
        final file = family != 'MaterialIcons'
            ? 'Roboto-Regular.ttf'
            : 'MaterialIcons-Regular.otf';
        final loader = FontLoader(family)
          ..addFont(
            File(
              '$fonts/$file',
            ).readAsBytes().then((b) => ByteData.sublistView(b)),
          );
        await loader.load();
      }
      EverythingView.shader = (await ui.FragmentProgram.fromAsset(
        'assets/shaders/shader.frag',
      )).fragmentShader();
    });
    final output = Directory('../doc/media')..createSync(recursive: true);
    final frames = Directory('build/media-frames')..createSync(recursive: true);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final key = GlobalKey();
    Future<void> save(String path) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(path).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    for (final shot in [
      (0, 'overview', const Size(1100, 900)),
      (3, 'effects', const Size(1100, 900)),
      (2, 'adapters', const Size(390, 844)),
      (1, 'visual', const Size(390, 844)),
    ]) {
      tester.view.physicalSize = shot.$3;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MyApp(key: UniqueKey(), initialTab: shot.$1),
        ),
      );
      await tester.pump();
      for (var tick = 0; tick < 18; tick++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await save('${output.path}/${shot.$2}.png');
      expect(tester.takeException(), isNull);
    }
    for (final clip in [
      (0, 'overview'),
      (3, 'effects'),
      (1, 'visual'),
      (2, 'adapters'),
    ]) {
      tester.view.physicalSize = const Size(600, 780);
      final clipFrames = Directory('${frames.path}/${clip.$2}')
        ..createSync(recursive: true);
      for (final file in clipFrames.listSync().whereType<File>()) {
        if (RegExp(r'frame-\d+\.png$').hasMatch(file.path)) file.deleteSync();
      }
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MyApp(key: UniqueKey(), initialTab: clip.$1),
        ),
      );
      await tester.pump();
      // Complete real playback cycles: overview 3×1.2s; visual 7s each
      // direction; effects 3s. The slider follows a smooth round trip.
      final frameCount = switch (clip.$1) {
        0 => 72,
        1 => 280,
        _ => 60,
      };
      for (var frame = 0; frame < frameCount; frame++) {
        if (clip.$1 == 2) {
          final sliders = find.byType(Slider);
          if (sliders.evaluate().isNotEmpty) {
            tester
                .widget<Slider>(sliders.first)
                .onChanged
                ?.call((1 - math.cos(2 * math.pi * frame / frameCount)) / 2);
          }
        }
        await tester.pump(const Duration(milliseconds: 50));
        await save(
          '${clipFrames.path}/frame-${frame.toString().padLeft(3, '0')}.png',
        );
        expect(tester.takeException(), isNull);
      }
    }
    await tester.pumpWidget(const SizedBox());
    EverythingView.shader?.dispose();
    EverythingView.shader = null;
  });
}
