import 'package:flashwise/core/core.dart';

import 'deck.dart';
import 'flashcard.dart';

/// Pace needed to see every card before an exam, leaving the last two days
/// for review only.
class ExamPlan extends Equatable {
  const ExamPlan({
    required this.daysLeft,
    required this.newLeft,
    required this.newPerDay,
    required this.readiness,
  });

  static const reviewOnlyDays = 2;

  /// Null when the deck has no exam or the exam has passed.
  static ExamPlan? of(
    Deck deck,
    List<Flashcard> cards,
    DateTime now, {
    int newDoneToday = 0,
  }) {
    final exam = deck.examOn;
    if (exam == null) return null;
    final daysLeft = calendarDays(now, exam);
    if (daysLeft < 0) return null;
    final active = cards.where((c) => !c.suspended).toList();
    final newLeft = active.where((c) => c.isNew).length;
    // Cards introduced today belong to today's share, so the pace does not
    // shift while studying.
    final open = newLeft == 0 ? 0 : newLeft + newDoneToday;
    final learningDays = (daysLeft - reviewOnlyDays).clamp(1, 100000);
    final ready = active.where(
      (c) =>
          !c.isNew &&
          c.intervalDays > 0 &&
          calendarDays(now, c.dueAt) + c.intervalDays >= daysLeft,
    );
    return ExamPlan(
      daysLeft: daysLeft,
      newLeft: newLeft,
      newPerDay: (open / learningDays).ceil(),
      readiness: active.isEmpty ? 0 : ready.length / active.length,
    );
  }

  final int daysLeft;
  final int newLeft;
  final int newPerDay;

  /// Share of cards expected to still be remembered on exam day.
  final double readiness;

  @override
  List<Object?> get props => [daysLeft, newLeft, newPerDay, readiness];
}

/// Whole calendar days from [from] to [to], unaffected by clock changes.
int calendarDays(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
