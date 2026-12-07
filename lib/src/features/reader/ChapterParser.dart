import 'consts/Constants.dart';

class ChapterRange {
  const ChapterRange({required this.start, required this.end, this.title});

  final int start;
  final int end;
  final String? title;
}

/// Returns only chapter boundaries and headings, not copies of chapter text.
/// Each entry is [start offset, end offset, heading text or null].
List<List<Object?>> indexChapters(String content) {
  final headings = RegExp(
    r'^[ \t]*chapter[ \t]+(?:[ivxlcdm]+|\d+|[a-z]+)\b[^\r\n]*',
    caseSensitive: false,
    multiLine: true,
  ).allMatches(content).toList(growable: false);

  if (headings.isNotEmpty) {
    return [
      for (var i = 0; i < headings.length; i++)
        [
          headings[i].start,
          i + 1 < headings.length ? headings[i + 1].start : content.length,
          headings[i].group(0)?.trim(),
        ],
    ];
  }

  final separators = RegExp(r'\n[ \t]*\r?\n').allMatches(content);
  final paragraphs = <(int, int)>[];
  var start = 0;
  for (final separator in separators) {
    if (content.substring(start, separator.start).trim().isNotEmpty) {
      paragraphs.add((start, separator.start));
    }
    start = separator.end;
  }
  if (content.substring(start).trim().isNotEmpty) {
    paragraphs.add((start, content.length));
  }
  if (paragraphs.isEmpty) {
    return [
      [0, content.length, null],
    ];
  }

  final groupSize = ReaderConstants.chapterGroupParagraphCount;
  return [
    for (var i = 0; i < paragraphs.length; i += groupSize)
      [
        paragraphs[i].$1,
        paragraphs[(i + groupSize).clamp(0, paragraphs.length).toInt() - 1].$2,
        null,
      ],
  ];
}

String extractChapter(List<Object?> args) {
  final content = args[0] as String;
  final start = args[1] as int;
  final end = args[2] as int;
  return content.substring(start, end).trim();
}

List<String> splitChapters(String content) => [
  for (final range in indexChapters(content))
    extractChapter([content, range[0], range[1]]),
];
