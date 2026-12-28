@TestOn('vm')
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html_clipboard/html_clipboard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('html_clipboard');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final pluginCalls = <MethodCall>[];
  final platformCalls = <MethodCall>[];

  setUp(() {
    pluginCalls.clear();
    platformCalls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      pluginCalls.add(call);
      return null;
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCalls.add(call);
      return null;
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test('${platform.name} sends both flavors to the plugin', () async {
      debugDefaultTargetPlatformOverride = platform;
      await HtmlClipboard.write(
        html: '<b>a</b>',
        plainText: 'a',
        sensitive: true,
      );
      expect(pluginCalls.single.method, 'write');
      expect(pluginCalls.single.arguments, {
        'html': '<b>a</b>',
        'plainText': 'a',
        'sensitive': true,
      });
      expect(platformCalls, isEmpty);
    });
  }

  test('content is not sensitive by default', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await HtmlClipboard.write(html: '<b>a</b>', plainText: 'a');
    expect((pluginCalls.single.arguments as Map)['sensitive'], isFalse);
  });

  test('a native failure reaches the caller', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'write_failed');
    });
    await expectLater(
      HtmlClipboard.write(html: '<b>a</b>', plainText: 'a'),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'write_failed'),
      ),
    );
  });

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    test('${platform.name} writes the plain text only', () async {
      debugDefaultTargetPlatformOverride = platform;
      await HtmlClipboard.write(html: '<b>a</b>', plainText: 'a');
      expect(pluginCalls, isEmpty);
      expect(platformCalls.single.method, 'Clipboard.setData');
      expect(platformCalls.single.arguments, {'text': 'a'});
    });
  }
}
