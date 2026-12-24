import 'package:flashwise/core/core.dart';

import '../domain/deck.dart';
import '../domain/flashcard.dart';
import '../domain/notice.dart';
import '../domain/review.dart';
import '../domain/study_queue.dart';
import 'cubits/prefs_cubit.dart';
import 'cubits/study_cubit.dart';
import 'pages/study_page.dart';

/// Derived study data. `watch` members rebuild the caller; call them in build.
extension StudyContext on BuildContext {
  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  List<T> readAll<T extends Entity>() => read<CollectionCubit<T>>().items;

  /// Cards outside archived decks.
  List<Flashcard> get watchActiveCards {
    final active = {
      for (final deck in watchAll<Deck>())
        if (!deck.archived) deck.id,
    };
    return watchAll<Flashcard>()
        .where((c) => active.contains(c.deckId))
        .toList();
  }

  StudyQueue watchQueue(Deck deck) => StudyQueue.of(
    deck: deck,
    cards: watchAll<Flashcard>(),
    log: watchAll<ReviewLog>(),
    now: DateTime.now(),
    limits: watch<PrefsCubit>().state.limits,
  );

  List<Notice> get watchNotices => noticesFor(
    now: DateTime.now(),
    decks: watchAll<Deck>(),
    cards: watchAll<Flashcard>(),
    log: watchAll<ReviewLog>(),
    results: watchAll<DrillResult>(),
    dailyGoal: watch<PrefsCubit>().state.dailyGoal,
  );

  /// Opens today's cards of [decks].
  void startReview(String title, List<Deck> decks) {
    final cards = [
      for (final deck in decks)
        ...StudyQueue.of(
          deck: deck,
          cards: readAll<Flashcard>(),
          log: readAll<ReviewLog>(),
          now: DateTime.now(),
          limits: read<PrefsCubit>().state.limits,
        ).cards,
    ];
    if (cards.isEmpty) {
      toast('Nothing due. Enjoy the break.');
      return;
    }
    push<void>(
      StudyPage(
        title: title,
        mode: StudyMode.review,
        cardIds: [for (final c in cards) c.id],
      ),
    );
  }

  /// Practises [cards] without changing their schedule.
  void startCram(String title, List<Flashcard> cards) {
    final ids = [
      for (final c in cards)
        if (!c.suspended) c.id,
    ]..shuffle();
    if (ids.isEmpty) {
      toast('No cards to practise here.');
      return;
    }
    push<void>(StudyPage(title: title, mode: StudyMode.cram, cardIds: ids));
  }
}
