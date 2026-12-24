import 'package:flashwise/core/core.dart';

import 'flashcard.dart';

/// One graded answer.
class ReviewLog extends Entity {
  const ReviewLog({
    required this.id,
    required this.cardId,
    required this.deckId,
    required this.at,
    required this.grade,
    required this.wasNew,
    required this.intervalDays,
  });

  @override
  final String id;
  final String cardId;
  final String deckId;
  final DateTime at;
  final Grade grade;
  final bool wasNew;

  /// Interval assigned by this answer.
  final int intervalDays;

  @override
  List<Object?> get props => [
    id,
    cardId,
    deckId,
    at,
    grade,
    wasNew,
    intervalDays,
  ];
}

enum DrillKind {
  test('Test'),
  match('Match');

  const DrillKind(this.label);

  final String label;
}

/// Result of a test or a matching game. Neither changes the schedule.
class DrillResult extends Entity {
  const DrillResult({
    required this.id,
    required this.deckId,
    required this.kind,
    required this.at,
    required this.correct,
    required this.total,
    required this.seconds,
    this.missed = const [],
  });

  @override
  final String id;
  final String deckId;
  final DrillKind kind;
  final DateTime at;
  final int correct;
  final int total;
  final int seconds;

  /// Ids of cards answered wrong.
  final List<String> missed;

  double get score => total == 0 ? 0 : correct / total;

  @override
  List<Object?> get props => [
    id,
    deckId,
    kind,
    at,
    correct,
    total,
    seconds,
    missed,
  ];
}
