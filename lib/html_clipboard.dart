import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'src/web_writer_stub.dart'
    if (dart.library.js_interop) 'src/web_writer.dart';

class HtmlClipboard {
  const HtmlClipboard._();

  static const MethodChannel _channel = MethodChannel('html_clipboard');

  static Future<void> write({
    required String html,
    required String plainText,
    bool sensitive = false,
  }) {
    if (kIsWeb) {
      return writeWebClipboard(html: html, plainText: plainText);
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.android:
        return _channel.invokeMethod<void>('write', <String, Object>{
          'html': html,
          'plainText': plainText,
          'sensitive': sensitive,
        });
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return Clipboard.setData(ClipboardData(text: plainText));
    }
  }
}
