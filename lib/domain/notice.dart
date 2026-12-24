import 'package:flashwise/core/core.dart';

import 'deck.dart';
import 'exam_plan.dart';
import 'flashcard.dart';
import 'review.dart';
import 'study_stats.dart';

enum NoticeKind { due, exam, leech, streak, goal, score }

/// Inbox entry derived from decks, cards and the review log.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.targetId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;

  /// Deck or card to open.
  final String? targetId;

  @override
  List<Object?> get props => [id, kind, title, body, targetId];
}

List<Notice> noticesFor({
  required DateTime now,
  required List<Deck> decks,
  required List<Flashcard> cards,
  required List<ReviewLog> log,
  required List<DrillResult> results,
  required int dailyGoal,
}) {
  final key = Fmt.pattern('y-MM-dd', now);
  final active = {
    for (final d in decks)
      if (!d.archived) d.id: d,
  };
  final mine = cards.where((c) => active.containsKey(c.deckId)).toList();
  final due = mine.where((c) => c.isDue(now)).length;
  final stats = StudyStats(log);
  final done = stats.on(now);
  final streak = stats.streak(now);
  String count(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';
  return [
    for (final deck in active.values)
      if (ExamPlan.of(
            deck,
            mine.where((c) => c.deckId == deck.id).toList(),
            now,
          )
          case final plan? when plan.daysLeft <= 14)
        Notice(
          id: 'exam:${deck.id}:$key',
          kind: NoticeKind.exam,
          title: plan.daysLeft == 0
              ? '${deck.name} exam is today'
              : '${deck.name} exam in ${count(plan.daysLeft, 'day')}',
          body: plan.newLeft == 0
              ? 'Every card was introduced. Keep reviewing.'
              : '${count(plan.newLeft, 'card')} not seen yet. Learn '
                    '${plan.newPerDay} a day.',
          targetId: deck.id,
        ),
    if (due > 0)
      Notice(
        id: 'due:$key',
        kind: NoticeKind.due,
        title: '${count(due, 'card')} due today',
        body: 'Reviewing on time keeps the intervals growing.',
      ),
    if (done >= dailyGoal)
      Notice(
        id: 'goal:$key',
        kind: NoticeKind.goal,
        title: 'Daily goal reached',
        body: '${count(done, 'answer')} today.',
      )
    else if (streak > 1 && done == 0)
      Notice(
        id: 'streak:$key',
        kind: NoticeKind.streak,
        title: 'Your $streak-day streak ends tonight',
        body: 'One card is enough to keep it.',
      ),
    for (final card in mine)
      if (card.isLeech && !card.suspended)
        Notice(
          id: 'leech:${card.id}:${card.lapses}',
          kind: NoticeKind.leech,
          title: 'This card keeps slipping',
          body:
              '"${card.prompt}" was forgotten ${card.lapses} times. Rewrite '
              'it or add a hint.',
          targetId: card.id,
        ),
    for (final result in results)
      if (result.kind == DrillKind.test &&
          result.score == 1 &&
          calendarDays(result.at, now) <= 7)
        if (active[result.deckId] case final deck?)
          Notice(
            id: 'score:${result.id}',
            kind: NoticeKind.score,
            title: 'Perfect score in ${deck.name}',
            body: 'All ${result.total} questions right.',
            targetId: deck.id,
          ),
  ];
}
