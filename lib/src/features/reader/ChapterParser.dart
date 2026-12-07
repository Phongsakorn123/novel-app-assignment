import 'consts/Constants.dart';

List<String> splitChapters(String content) {
  final lines = content.replaceAll('\r', '').split('\n');
  final headings = <int>[];
  final heading = RegExp(
    r'^\s*chapter\s+(?:[ivxlcdm]+|\d+|[a-z]+)\b',
    caseSensitive: false,
  );
  for (var i = 0; i < lines.length; i++) {
    if (heading.hasMatch(lines[i])) headings.add(i);
  }
  if (headings.isNotEmpty) {
    return [
      for (var i = 0; i < headings.length; i++)
        lines
            .sublist(
              headings[i],
              i + 1 < headings.length ? headings[i + 1] : lines.length,
            )
            .join('\n')
            .trim(),
    ];
  }
  final paragraphs = content.replaceAll('\r', '').split(RegExp(r'\n\s*\n'));
  final groups = <String>[];
  for (
    var i = 0;
    i < paragraphs.length;
    i += ReaderConstants.chapterGroupParagraphCount
  ) {
    final group = paragraphs
        .skip(i)
        .take(ReaderConstants.chapterGroupParagraphCount)
        .join('\n\n')
        .trim();
    if (group.isNotEmpty) groups.add(group);
  }
  return groups.isEmpty ? [content] : groups;
}
