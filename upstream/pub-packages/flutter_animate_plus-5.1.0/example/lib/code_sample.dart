import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CodeSample extends StatelessWidget {
  const CodeSample({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF10151C),
      border: Border.all(color: const Color(0xFF2D3A4A)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Code copied')));
              }
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy code'),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SelectableText(
            code,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: Color(0xFF80DDFF),
              height: 1.6,
            ),
          ),
        ),
      ],
    ),
  );
}
