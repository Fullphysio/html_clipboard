import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Starts the browser write before returning, so it stays in the user gesture.
Future<void> writeWebClipboard({
  required String html,
  required String plainText,
}) {
  final JSPromise<JSAny?> promise;
  try {
    if (!web.window.navigator.has('clipboard')) {
      throw StateError(
        'navigator.clipboard is missing: the page needs a secure context.',
      );
    }
    final clipboard = web.window.navigator.clipboard;
    if (globalContext.has('ClipboardItem') && _supportsHtml()) {
      final record = JSObject()
        ..setProperty('text/html'.toJS, _blob(html, 'text/html'))
        ..setProperty('text/plain'.toJS, _blob(plainText, 'text/plain'));
      promise = clipboard.write([web.ClipboardItem(record)].toJS);
    } else {
      promise = clipboard.writeText(plainText);
    }
  } catch (error) {
    return Future<void>.error(
      error is StateError
          ? error
          : StateError(
              'The browser could not start the clipboard write: $error',
            ),
    );
  }
  return _await(promise);
}

bool _supportsHtml() {
  final itemClass = globalContext['ClipboardItem'] as JSObject;
  if (!itemClass.has('supports')) return true;
  return (itemClass.callMethod<JSBoolean>(
    'supports'.toJS,
    'text/html'.toJS,
  )).toDart;
}

Future<void> _await(JSPromise<JSAny?> promise) async {
  try {
    await promise.toDart;
  } catch (error) {
    throw StateError('The browser refused the clipboard write: $error');
  }
}

web.Blob _blob(String content, String type) =>
    web.Blob([content.toJS].toJS, web.BlobPropertyBag(type: type));
