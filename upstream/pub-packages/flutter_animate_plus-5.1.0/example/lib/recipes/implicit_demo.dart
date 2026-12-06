import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../code_sample.dart';

void main() => runApp(const MaterialApp(home: ImplicitDemoPage()));

/// Independent endpoint updates with stable keys and no shared timeline.
class ImplicitDemoPage extends StatefulWidget {
  const ImplicitDemoPage({super.key});

  @override
  State<ImplicitDemoPage> createState() => _ImplicitDemoPageState();
}

class _ImplicitDemoPageState extends State<ImplicitDemoPage> {
  int selected = 0;
  bool dimmed = false;
  bool lifted = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit endpoints')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Select, dim, lift',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap a tile, then change a switch while it moves. '
              'Each property continues from its current value.',
            ),
            const SizedBox(height: 28),
            Row(
              children: List.generate(
                3,
                (index) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child:
                        Semantics(
                              selected: selected == index,
                              child: Material(
                                color: selected == index
                                    ? colors.primaryContainer
                                    : colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => setState(() => selected = index),
                                  child: SizedBox(
                                    height: 100,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          [
                                            Icons.waves,
                                            Icons.landscape_outlined,
                                            Icons.nightlight_outlined,
                                          ][index],
                                        ),
                                        const SizedBox(height: 8),
                                        Text('Tile ${index + 1}'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .animateImplicitly(key: ValueKey(index))
                            .fade(
                              begin: 1,
                              end: dimmed ? .35 : 1,
                              duration: 450.ms,
                            )
                            .scaleXY(
                              begin: 1,
                              end: selected == index ? 1.08 : 1,
                              duration: 700.ms,
                              curve: Curves.easeInOut,
                            )
                            .move(
                              begin: Offset.zero,
                              end: Offset(0, lifted ? -10 : 0),
                              duration: 550.ms,
                            ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dim tiles'),
              subtitle: const Text('Change only opacity'),
              value: dimmed,
              onChanged: (value) => setState(() => dimmed = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Lift tiles'),
              subtitle: const Text('Change only position'),
              value: lifted,
              onChanged: (value) => setState(() => lifted = value),
            ),
            if (MediaQuery.disableAnimationsOf(context))
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Reduced motion: changes apply immediately.'),
              ),
            const Divider(height: 40),
            Text(
              'Independent destinations',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              'Fade, Scale, Slide and Move are supported. Keep the same key '
              'to animate a new end; begin applies when the chain mounts. '
              'Other effects use the regular Animate timeline.',
            ),
            const SizedBox(height: 16),
            const CodeSample(
              code: '''tile.animateImplicitly(key: ValueKey(tileId))
  .fade(begin: 1, end: dimmed ? .35 : 1,
    duration: 450.ms)
  .scaleXY(begin: 1, end: selected ? 1.08 : 1,
    duration: 700.ms, curve: Curves.easeInOut)
  .move(begin: Offset.zero,
    end: Offset(0, lifted ? -10 : 0),
    duration: 550.ms);''',
            ),
          ],
        ),
      ),
    );
  }
}
