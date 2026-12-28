import 'package:flutter/widgets.dart';
import 'package:html_clipboard/html_clipboard.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  String _status = 'Tap here, then paste into Word, Gmail or Docs.';

  Future<void> _copy() async {
    String status;
    try {
      await HtmlClipboard.write(
        html: '<h2>Title</h2><p>Some <b>bold</b> text</p>',
        plainText: 'Title\nSome bold text',
      );
      status = 'Copied. Now paste into Word, Gmail or Docs.';
    } catch (error) {
      status = 'Copy failed: $error';
    }
    if (mounted) setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'html_clipboard',
    color: const Color(0xFF1A73E8),
    builder: (context, _) => GestureDetector(
      onTap: _copy,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: Text(
            _status,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF202124), fontSize: 20),
          ),
        ),
      ),
    ),
  );
}
