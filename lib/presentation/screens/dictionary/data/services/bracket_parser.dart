/// Splits a raw dictionary entry into segments and marks which parts sit
/// inside brackets - ( ) [ ] { } « » ﴾ ﴿ - so the UI can give them a
/// distinctive color. Pure Dart (no Flutter) so it stays testable.
///
/// Nested brackets are supported (everything is "inside" until its opener
/// closes). A closer with no matching opener is treated as plain text, and
/// unclosed brackets simply run to the end of the text.
class BracketSegment {
  const BracketSegment(this.text, this.inBrackets);

  final String text;

  /// True when this segment (bracket glyphs included) is inside brackets.
  final bool inBrackets;

  @override
  String toString() => inBrackets ? '[$text]' : text;
}

const Map<String, String> _closers = {
  '(': ')',
  '[': ']',
  '{': '}',
  '«': '»',
  '﴾': '﴿',
};

List<BracketSegment> parseBracketSegments(String text) {
  final segments = <BracketSegment>[];
  final stack = <String>[];
  final buf = StringBuffer();
  var inside = false;

  void flush() {
    if (buf.isEmpty) return;
    final s = buf.toString();
    buf.clear();
    if (segments.isNotEmpty && segments.last.inBrackets == inside) {
      segments[segments.length - 1] =
          BracketSegment(segments.last.text + s, inside);
    } else {
      segments.add(BracketSegment(s, inside));
    }
  }

  for (final r in text.runes) {
    final ch = String.fromCharCode(r);
    final closer = _closers[ch];
    if (closer != null) {
      flush();
      stack.add(closer);
      inside = true;
      buf.write(ch);
    } else if (stack.isNotEmpty && ch == stack.last) {
      buf.write(ch);
      flush();
      stack.removeLast();
      inside = stack.isNotEmpty;
    } else {
      buf.write(ch);
    }
  }
  flush();
  return segments;
}
