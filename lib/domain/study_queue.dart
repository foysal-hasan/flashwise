import 'package:flashwise/core/core.dart';

import 'deck.dart';
import 'exam_plan.dart';
import 'flashcard.dart';
import 'review.dart';

/// Daily limits per deck.
class StudyLimits extends Equatable {
  const StudyLimits({this.newPerDay = 5, this.reviewsPerDay = 100});

  final int newPerDay;
  final int reviewsPerDay;

  @override
  List<Object?> get props => [newPerDay, reviewsPerDay];
}

/// Cards of one deck to study today: due reviews first, then new cards.
class StudyQueue extends Equatable {
  const StudyQueue({this.reviews = const [], this.fresh = const []});

  /// Both limits apply per calendar day, so cards already answered today use
  /// them up. An exam date can raise the number of new cards, never lower it.
  factory StudyQueue.of({
    required Deck deck,
    required List<Flashcard> cards,
    required List<ReviewLog> log,
    required DateTime now,
    StudyLimits limits = const StudyLimits(),
  }) {
    if (deck.archived) return const StudyQueue();
    final today = log.where((r) => r.deckId == deck.id && r.at.isSameDay(now));
    final newDone = today.where((r) => r.wasNew).length;
    final reviewsDone = today.length - newDone;
    final active = cards
        .where((c) => c.deckId == deck.id && !c.suspended)
        .toList();
    final plan = ExamPlan.of(deck, active, now, newDoneToday: newDone);
    final newLimit = [
      limits.newPerDay,
      ?plan?.newPerDay,
    ].reduce((a, b) => a > b ? a : b);
    final due = active.where((c) => c.isDue(now)).toList()
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return StudyQueue(
      reviews: due
          .take((limits.reviewsPerDay - reviewsDone).clamp(0, due.length))
          .toList(),
      fresh: active
          .where((c) => c.isNew)
          .take((newLimit - newDone).clamp(0, active.length))
          .toList(),
    );
  }

  final List<Flashcard> reviews;
  final List<Flashcard> fresh;

  int get length => reviews.length + fresh.length;
  bool get isEmpty => length == 0;
  List<Flashcard> get cards => [...reviews, ...fresh];

  @override
  List<Object?> get props => [reviews, fresh];
}
