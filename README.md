# html_clipboard

Write `text/html` and `text/plain` to the clipboard in one call. A paste into Word, Gmail or Google Docs keeps the formatting. A paste into a plain field gets the text.

```dart
await HtmlClipboard.write(
  html: '<h2>Title</h2><p>Body</p>',
  plainText: 'Title\nBody',
);
```

## Install

```
flutter pub add html_clipboard
```

It needs Flutter 3.44 or later.

## Why

Flutter's `Clipboard.setData` writes plain text only. This package adds the HTML flavor, and does nothing else:

- It works in web builds compiled to JavaScript and to wasm.
- It supports Swift Package Manager and CocoaPods, and downloads no prebuilt binary.
- It can mark the content as sensitive on Android 13 and later.
- It keeps no copy of the content.

It does not read the clipboard, and it does not write HTML on macOS, Windows or Linux. If you need that, or images and files, use [`super_clipboard`](https://pub.dev/packages/super_clipboard) or [`clipboard`](https://pub.dev/packages/clipboard).

## API

`HtmlClipboard.write({required String html, required String plainText, bool sensitive = false})` returns a `Future<void>`.

- It puts both flavors on the clipboard in one operation.
- A paste target that reads HTML gets `html`. Any other target gets `plainText`.
- On a platform without HTML support, only `plainText` is written.

## Platforms

| Platform | Implementation |
| --- | --- |
| Web | `navigator.clipboard.write` with a `ClipboardItem` holding both types; `writeText` when the browser has no HTML `ClipboardItem` |
| iOS | `UIPasteboard.setItems` with `public.html` and `public.utf8-plain-text` |
| Android | `ClipData.newHtmlText` |
| Others | `Clipboard.setData` with the plain text |

## Safari

Safari accepts the write only inside a user gesture. Call `HtmlClipboard.write` straight from the tap handler, with no `await` before it. The web code starts the write synchronously, then awaits the result.

## Errors

- Web: the future completes with a `StateError` when `navigator.clipboard` is missing (insecure context), or when the browser refuses the write.
- Android: the future completes with a `PlatformException` when the clipboard service is missing or the write fails. iOS writes never fail.

## Sensitive content

Pass `sensitive: true` for personal or health data. On Android 13+ the system then hides the content in its clipboard preview. Other platforms ignore it.
