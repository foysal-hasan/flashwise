import 'package:flashwise/core/core.dart';

import 'flashcard.dart';

/// Result of reading pasted notes.
class ImportPreview extends Equatable {
  const ImportPreview({
    required this.pairs,
    required this.duplicates,
    required this.invalidLines,
  });

  final List<(String, String)> pairs;

  /// Lines skipped because the question exists already.
  final int duplicates;

  /// One-based numbers of lines without a separator or with an empty side.
  final List<int> invalidLines;

  @override
  List<Object?> get props => [pairs, duplicates, invalidLines];
}

final _separator = RegExp(r'\t|\s*=\s*|\s*;\s*|\s+-\s+');

/// Reads one card per line. The first tab, `=`, `;` or ` - ` separates the
/// question from the answer. Blank lines are ignored.
ImportPreview parseCards(String text, Iterable<Flashcard> existing) {
  final known = {for (final c in existing) _key(c.front)};
  final pairs = <(String, String)>[];
  final invalid = <int>[];
  var duplicates = 0;
  for (final (i, raw) in text.split('\n').indexed) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final match = _separator.firstMatch(line);
    final front = match == null ? '' : line.substring(0, match.start).trim();
    final back = match == null ? '' : line.substring(match.end).trim();
    if (front.isEmpty || back.isEmpty) {
      invalid.add(i + 1);
    } else if (!known.add(_key(front))) {
      duplicates++;
    } else {
      pairs.add((front, back));
    }
  }
  return ImportPreview(
    pairs: pairs,
    duplicates: duplicates,
    invalidLines: invalid,
  );
}

String _key(String front) => front.trim().toLowerCase();

/// Cards as CSV with a header row, quoted where needed.
String cardsToCsv(List<Flashcard> cards) {
  String cell(String value) => value.contains(RegExp('[",\n]'))
      ? '"${value.replaceAll('"', '""')}"'
      : value;
  return [
    'question,answer,hint',
    for (final c in cards)
      [cell(c.front), cell(c.back), cell(c.hint)].join(','),
  ].join('\n');
}
