/// One dictionary entry: a root or a headword, with its raw text.
class DictionaryEntry {
  const DictionaryEntry({
    required this.id,
    required this.bookName,
    required this.headword,
    required this.text,
  });

  final int id;
  final String bookName;
  final String headword;
  final String text;
}
