/// Write HTML and plain text to the system clipboard in one call.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'src/web_writer_stub.dart'
    if (dart.library.js_interop) 'src/web_writer.dart';

/// Writes formatted content to the system clipboard.
abstract final class HtmlClipboard {
  static const MethodChannel _channel = MethodChannel('html_clipboard');

  /// Puts [html] and [plainText] on the clipboard in one operation.
  ///
  /// A paste target that reads HTML gets [html]. Any other target gets
  /// [plainText]. On macOS, Windows and Linux only [plainText] is written.
  ///
  /// Set [sensitive] for personal or health data: Android 13 and later then
  /// hide the content in the clipboard preview. Other platforms ignore it.
  ///
  /// On the web, call this straight from a tap handler, with no `await` before
  /// it: Safari refuses a clipboard write outside a user gesture.
  ///
  /// The future completes with a [StateError] on the web when the page is not
  /// in a secure context or the browser refuses the write, and with a
  /// [PlatformException] on Android when the write fails.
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
