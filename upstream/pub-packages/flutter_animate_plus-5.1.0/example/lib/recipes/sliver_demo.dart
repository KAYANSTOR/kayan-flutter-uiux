import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../code_sample.dart';

void main() => runApp(const MaterialApp(home: SliverDemoPage()));

/// Animates complete sliver sections while preserving lazy list/grid layout.
class SliverDemoPage extends StatefulWidget {
  const SliverDemoPage({super.key});

  @override
  State<SliverDemoPage> createState() => _SliverDemoPageState();
}

class _SliverDemoPageState extends State<SliverDemoPage> {
  int replay = 0;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final sections = <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        sliver: SliverList.builder(
          itemCount: 2,
          itemBuilder: (context, index) => Card(
            child: ListTile(
              leading: const Icon(Icons.view_list_outlined),
              title: Text('List item ${index + 1}'),
              subtitle: const Text('One shared entrance.'),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        sliver: SliverGrid.builder(
          itemCount: 6,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisExtent: 140,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) => Card(
            margin: EdgeInsets.zero,
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Grid ${index + 1}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sliver animations'),
        actions: [
          IconButton(
            tooltip: 'Replay sliver animations',
            onPressed: reducedMotion ? null : () => setState(() => replay++),
            icon: const Icon(Icons.replay),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          key: ValueKey((replay, reducedMotion)),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Move and fade entire sections',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      reducedMotion
                          ? 'Reduced motion: both sections stay visible. Scroll for code.'
                          : 'The list and grid enter 150 ms apart. Replay starts at the top.',
                    ),
                  ],
                ),
              ),
            ),
            ...reducedMotion
                ? sections
                : sections
                      .animate(interval: 150.ms)
                      .sliverMove(
                        begin: const Offset(0, 32),
                        end: Offset.zero,
                        duration: 600.ms,
                        curve: Curves.easeOutCubic,
                      )
                      .sliverFade(),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How these sections animate',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Each section animates once, rather than replaying for '
                      'every lazy item. Its scroll space stays the same while '
                      'it moves and fades. Use ordinary effects inside list '
                      'or grid items for per-item animation.',
                    ),
                    SizedBox(height: 16),
                    CodeSample(
                      code:
                          '[listSliver, gridSliver]\n'
                          '  .animate(interval: 150.ms)\n'
                          '  .sliverMove(\n'
                          '    begin: const Offset(0, 32),\n'
                          '    end: Offset.zero,\n'
                          '    duration: 600.ms,\n'
                          '    curve: Curves.easeOutCubic,\n'
                          '  )\n'
                          '  .sliverFade();',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
