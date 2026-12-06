import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Flutter Animate Plus',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Explore animation effects, adapters and practical examples for Flutter.',
                ),
                const SizedBox(height: 32),
                Text(
                  'Maintained by Hensell',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Find more of my work or support continued maintenance of this fork.',
                ),
                const SizedBox(height: 16),
                const _AboutLink(
                  label: 'Visit my portfolio',
                  address: 'https://hensell.dev',
                  domain: 'hensell.dev',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 8),
                const _AboutLink(
                  label: 'Support on Ko-fi',
                  address: 'https://ko-fi.com/hensell',
                  domain: 'ko-fi.com/hensell',
                  icon: Icons.favorite_border,
                ),
                const SizedBox(height: 32),
                Text(
                  'Get the package',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                const _AboutLink(
                  label: 'Package on pub.dev',
                  address: 'https://pub.dev/packages/flutter_animate_plus',
                  domain: 'pub.dev',
                  icon: Icons.inventory_2_outlined,
                ),
                const SizedBox(height: 8),
                const _AboutLink(
                  label: 'Source and issues',
                  address: 'https://github.com/Hensell/flutter_animate_plus',
                  domain: 'github.com/Hensell',
                  icon: Icons.code,
                ),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Built on Flutter Animate',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Flutter Animate Plus is a maintained fork of Flutter Animate, the original animation library by gskinner. Thank you to the original authors and contributors.',
                ),
                const SizedBox(height: 16),
                const _AboutLink(
                  label: 'Original project by gskinner',
                  address: 'https://github.com/gskinner/flutter_animate',
                  domain: 'github.com/gskinner',
                  icon: Icons.history,
                ),
                const SizedBox(height: 16),
                Text(
                  'Links open in your browser or a new tab.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _AboutLink extends StatelessWidget {
  const _AboutLink({
    required this.label,
    required this.address,
    required this.domain,
    required this.icon,
  });

  final String label;
  final String address;
  final String domain;
  final IconData icon;

  Future<void> _open(BuildContext context, FollowLink? followLink) async {
    try {
      if (kIsWeb && followLink != null) {
        await followLink();
        return;
      }
      if (await launchUrl(
        Uri.parse(address),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } on Exception {
      // An unavailable platform handler has the same useful fallback as false.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Could not open the link. Copy it and try your browser.',
        ),
        action: SnackBarAction(
          label: 'Copy link',
          onPressed: () {
            Clipboard.setData(ClipboardData(text: address));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Link(
    uri: Uri.parse(address),
    target: LinkTarget.blank,
    builder: (context, followLink) => Semantics(
      link: true,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context, followLink),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        domain,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.open_in_new, size: 18),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
