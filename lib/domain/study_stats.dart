import 'package:flashwise/core/core.dart';

import 'flashcard.dart';
import 'review.dart';

DateTime daysBefore(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

/// Figures derived from the review log.
class StudyStats {
  StudyStats(this.log) {
    for (final entry in log) {
      final day = entry.at.dateOnly;
      _perDay[day] = (_perDay[day] ?? 0) + 1;
    }
  }

  final List<ReviewLog> log;
  final Map<DateTime, int> _perDay = {};

  int on(DateTime day) => _perDay[day.dateOnly] ?? 0;

  /// Consecutive study days ending today, or yesterday if today is open.
  int streak(DateTime now) {
    var day = now.dateOnly;
    if (on(day) == 0) day = daysBefore(day, 1);
    var count = 0;
    while (on(day) > 0) {
      count++;
      day = daysBefore(day, 1);
    }
    return count;
  }

  /// Share of known cards recalled in the last [days] days, or null without
  /// any review. First looks at new cards do not count.
  double? retention(DateTime now, {int days = 30}) {
    final since = daysBefore(now, days - 1);
    final known = log.where((r) => !r.wasNew && !r.at.isBefore(since)).toList();
    return known.isEmpty
        ? null
        : known.where((r) => r.grade != Grade.again).length / known.length;
  }

  Map<Grade, int> grades(DateTime now, {int days = 30}) {
    final since = daysBefore(now, days - 1);
    final recent = log.where((r) => !r.at.isBefore(since));
    return {
      for (final grade in Grade.values)
        grade: recent.where((r) => r.grade == grade).length,
    };
  }

  /// Hour of the day with the best recall among hours with enough answers.
  int? bestHour({int minimum = 5}) {
    int? best;
    var bestRate = -1.0;
    for (var hour = 0; hour < 24; hour++) {
      final answers = log.where((r) => !r.wasNew && r.at.hour == hour).toList();
      if (answers.length < minimum) continue;
      final rate =
          answers.where((r) => r.grade != Grade.again).length / answers.length;
      if (rate > bestRate) {
        bestRate = rate;
        best = hour;
      }
    }
    return best;
  }
}

/// Reviews coming up on each of the next [days] days. Overdue cards are
/// counted today.
List<int> forecast(List<Flashcard> cards, DateTime now, {int days = 7}) => [
  for (var i = 0; i < days; i++)
    cards.where((c) {
      if (c.suspended || c.isNew) return false;
      final due = c.dueAt.dateOnly;
      return i == 0 ? !due.isAfter(now.dateOnly) : due == daysBefore(now, -i);
    }).length,
];
