import 'dart:async';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

/// Receives the complete accumulated response, never opens URLs or loads
/// remote images on its own. The host decides whether to open a safe link.
class KayanStreamingMarkdown extends StatefulWidget {
  const KayanStreamingMarkdown({
    super.key,
    required this.text,
    this.streaming = false,
    this.statusLabel = 'جارٍ الكتابة',
    this.onOpenLink,
  });

  final String text;
  final bool streaming;
  final String statusLabel;
  final ValueChanged<Uri>? onOpenLink;

  static Uri? safeLink(String? href) {
    if (href == null || href.contains(RegExp(r'[\x00-\x20\x7f]'))) {
      return null;
    }
    final uri = Uri.tryParse(href);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  /// Keeps unfinished code fences as literal text while tokens arrive.
  static (String, String) splitPendingFence(String text) {
    String? fence;
    int? start;
    var offset = 0;
    for (final line in text.split('\n')) {
      final match = RegExp(r'^ {0,3}(`{3,}|~{3,})(.*)$').firstMatch(line);
      if (match != null) {
        final marker = match.group(1)!;
        if (fence == null) {
          fence = marker;
          start = offset;
        } else if (marker[0] == fence[0] &&
            marker.length >= fence.length &&
            match.group(2)!.trim().isEmpty) {
          fence = null;
          start = null;
        }
      }
      offset += line.length + 1;
    }
    return start == null ? (text, '') : (text.substring(0, start), text.substring(start));
  }

  @override
  State<KayanStreamingMarkdown> createState() => _KayanStreamingMarkdownState();
}

class _KayanStreamingMarkdownState extends State<KayanStreamingMarkdown> {
  late String shown = widget.text;
  Timer? timer;

  @override
  void didUpdateWidget(covariant KayanStreamingMarkdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.streaming || !widget.text.startsWith(shown)) {
      timer?.cancel();
      timer = null;
      shown = widget.text;
    } else if (shown != widget.text) {
      timer ??= Timer(const Duration(milliseconds: 80), () {
        timer = null;
        if (mounted) setState(() => shown = widget.text);
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (body, pending) = widget.streaming
        ? KayanStreamingMarkdown.splitPendingFence(shown)
        : (shown, '');
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (body.isNotEmpty)
          MarkdownBody(
            data: body,
            selectable: true,
            onTapLink: (_, href, _) {
              final uri = KayanStreamingMarkdown.safeLink(href);
              if (uri != null) widget.onOpenLink?.call(uri);
            },
            imageBuilder: (_, title, alt) => Text(
              alt?.isNotEmpty == true ? alt! : (title ?? '[Image]'),
            ),
          ),
        if (pending.isNotEmpty)
          SelectableText(pending, style: const TextStyle(fontFamily: 'monospace')),
        if (widget.streaming)
          Semantics(
            label: widget.statusLabel,
            liveRegion: true,
            child: ExcludeSemantics(
              child: reduced
                  ? Text(widget.statusLabel)
                  : const SizedBox(width: 32, child: LinearProgressIndicator()),
            ),
          ),
      ],
    );
  }
}
