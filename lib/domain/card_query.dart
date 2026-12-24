import 'package:flashwise/core/core.dart';

import 'flashcard.dart';

enum CardFilter {
  all('All'),
  due('Due'),
  fresh('New'),
  starred('Starred'),
  leech('Leeches'),
  suspended('Suspended');

  const CardFilter(this.label);

  final String label;
}

enum CardSort {
  added('Order added'),
  nextReview('Next review'),
  hardest('Hardest first'),
  question('Question A to Z');

  const CardSort(this.label);

  final String label;
}

/// Search over cards, optionally inside one deck.
class CardQuery extends Equatable {
  const CardQuery({
    this.text = '',
    this.filter = CardFilter.all,
    this.sort = CardSort.added,
    this.deckId,
  });

  final String text;
  final CardFilter filter;
  final CardSort sort;
  final String? deckId;

  bool get isActive =>
      text.trim().isNotEmpty || filter != CardFilter.all || deckId != null;

  CardQuery copyWith({
    String? text,
    CardFilter? filter,
    CardSort? sort,
    String? Function()? deckId,
  }) => CardQuery(
    text: text ?? this.text,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    deckId: deckId == null ? this.deckId : deckId(),
  );

  List<Flashcard> apply(List<Flashcard> cards, DateTime now) {
    final needle = text.trim().toLowerCase();
    final found = cards
        .where((c) => deckId == null || c.deckId == deckId)
        .where(
          (c) => '${c.solution} ${c.front} ${c.back}'.toLowerCase().contains(
            needle,
          ),
        )
        .where(
          (c) => switch (filter) {
            CardFilter.all => true,
            CardFilter.due => c.isDue(now),
            CardFilter.fresh => c.isNew && !c.suspended,
            CardFilter.starred => c.starred,
            CardFilter.leech => c.isLeech,
            CardFilter.suspended => c.suspended,
          },
        )
        .toList();
    switch (sort) {
      case CardSort.added:
        break;
      case CardSort.nextReview:
        found.sort((a, b) {
          if (a.isNew != b.isNew) return a.isNew ? 1 : -1;
          return a.dueAt.compareTo(b.dueAt);
        });
      case CardSort.hardest:
        found.sort((a, b) {
          final byLapses = b.lapses.compareTo(a.lapses);
          return byLapses != 0 ? byLapses : a.ease.compareTo(b.ease);
        });
      case CardSort.question:
        found.sort(
          (a, b) => a.prompt.toLowerCase().compareTo(b.prompt.toLowerCase()),
        );
    }
    return found;
  }

  @override
  List<Object?> get props => [text, filter, sort, deckId];
}
