@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:html_clipboard/html_clipboard.dart';
import 'package:web/web.dart' as web;

void _setClipboard(JSAny? clipboard) {
  final descriptor = JSObject()
    ..setProperty('value'.toJS, clipboard)
    ..setProperty('configurable'.toJS, true.toJS);
  (globalContext['Object']! as JSObject).callMethod<JSAny?>(
    'defineProperty'.toJS,
    web.window.navigator,
    'clipboard'.toJS,
    descriptor,
  );
}

void main() {
  tearDown(() {
    (web.window.navigator as JSObject).delete('clipboard'.toJS);
  });

  test('writes both flavors in one item, before any await', () async {
    final written = <web.ClipboardItem>[];
    _setClipboard(
      JSObject()..setProperty(
        'write'.toJS,
        (JSArray<web.ClipboardItem> items) {
          written.addAll(items.toDart);
          return Future<JSAny?>.value().toJS;
        }.toJS,
      ),
    );

    final done = HtmlClipboard.write(html: '<b>é</b>', plainText: 'é');
    expect(written, hasLength(1), reason: 'Safari needs a synchronous start');
    await done;

    final item = written.single;
    expect(
      item.types.toDart.map((type) => type.toDart),
      unorderedEquals(['text/html', 'text/plain']),
    );
    Future<String> read(String type) async {
      final blob = await item.getType(type).toDart;
      return (await blob.text().toDart).toDart;
    }

    expect(await read('text/html'), '<b>é</b>');
    expect(await read('text/plain'), 'é');
  });

  test('a refused write becomes a StateError', () async {
    _setClipboard(
      JSObject()..setProperty(
        'write'.toJS,
        (JSAny? items) {
          return Future<JSAny?>.error('NotAllowedError').toJS;
        }.toJS,
      ),
    );
    await expectLater(
      HtmlClipboard.write(html: '<b>a</b>', plainText: 'a'),
      throwsStateError,
    );
  });

  test('a browser that throws at once becomes a StateError', () async {
    _setClipboard(JSObject());
    await expectLater(
      HtmlClipboard.write(html: '<b>a</b>', plainText: 'a'),
      throwsStateError,
    );
  });
}
