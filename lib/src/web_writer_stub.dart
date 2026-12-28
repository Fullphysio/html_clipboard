/// Stands in for the web implementation on native platforms.
Future<void> writeWebClipboard({
  required String html,
  required String plainText,
}) {
  throw UnsupportedError('writeWebClipboard is only available on the web.');
}
