import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

void main() {
  test('only HTTPS URLs without embedded credentials are passed to host', () {
    for (final link in [null, 'javascript:alert(1)', 'file:///a',
      'http://example.com', 'https://user@example.com', 'https://example.com/a b']) {
      expect(KayanStreamingMarkdown.safeLink(link), isNull);
    }
    expect(KayanStreamingMarkdown.safeLink('https://example.com/a'),
      Uri.parse('https://example.com/a'));
  });
  test('unfinished fence stays literal until closed', () {
    const partial = 'Intro\n```dart\nvoid main()';
    expect(KayanStreamingMarkdown.splitPendingFence(partial),
      ('Intro\n', '```dart\nvoid main()'));
    const complete = '$partial\n```';
    expect(KayanStreamingMarkdown.splitPendingFence(complete), (complete, ''));
  });
  testWidgets('flushes final tokens and blocks image fetches', (tester) async {
    Widget host(String text, bool streaming) => MaterialApp(home: Scaffold(
      body: KayanStreamingMarkdown(text: text, streaming: streaming),
    ));
    await tester.pumpWidget(host('First', true));
    await tester.pumpWidget(host('First token', true));
    await tester.pump(const Duration(milliseconds: 90));
    expect(tester.widget<MarkdownBody>(find.byType(MarkdownBody)).data, 'First token');
    await tester.pumpWidget(host('First token ![Alt](https://example.com/p.png)', false));
    expect(find.byType(Image), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
