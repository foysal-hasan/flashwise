import 'package:flashwise/core/core.dart';

enum Grade {
  again('Again'),
  hard('Hard'),
  good('Good'),
  easy('Easy');

  const Grade(this.label);

  final String label;
}

enum CardKind {
  basic('Question and answer'),
  cloze('Fill the blank');

  const CardKind(this.label);

  final String label;
}

enum CardStage {
  fresh('New'),
  learning('Learning'),
  mature('Mature');

  const CardStage(this.label);

  final String label;
}

/// Lapses after which a card counts as a leech and should be rewritten.
const leechLapses = 4;

/// A card scheduled with a simplified SM-2 algorithm.
class Flashcard extends Entity {
  const Flashcard({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    required this.dueAt,
    this.kind = CardKind.basic,
    this.hint = '',
    this.intervalDays = 0,
    this.ease = 2.5,
    this.reviews = 0,
    this.lapses = 0,
    this.starred = false,
    this.suspended = false,
  });

  @override
  final String id;
  final String deckId;
  final CardKind kind;

  /// The question, or a sentence with one `{{blank}}` for cloze cards.
  final String front;

  /// The answer. For cloze cards, the hidden text.
  final String back;
  final String hint;
  final DateTime dueAt;

  /// Zero for new cards and while relearning.
  final int intervalDays;
  final double ease;
  final int reviews;

  /// Times the card was forgotten after having been learned.
  final int lapses;
  final bool starred;

  /// Suspended cards are never scheduled.
  final bool suspended;

  bool get isNew => reviews == 0;
  bool get isLeech => lapses >= leechLapses;

  /// The question as shown before the answer.
  String get prompt =>
      kind == CardKind.cloze ? front.replaceAll(_blank, '[ ... ]') : front;

  /// The answer in context.
  String get solution =>
      kind == CardKind.cloze ? front.replaceAll(_braces, '') : back;

  static final _blank = RegExp(r'\{\{(.+?)\}\}');
  static final _braces = RegExp(r'\{\{|\}\}');

  /// Hidden text of a cloze sentence, or null unless there is exactly one.
  static String? blankOf(String sentence) {
    final matches = _blank.allMatches(sentence).toList();
    return matches.length == 1 ? matches.single.group(1)!.trim() : null;
  }

  CardStage get stage => isNew
      ? CardStage.fresh
      : intervalDays < 21
      ? CardStage.learning
      : CardStage.mature;

  /// Cards become due at the start of their day, not at the exact time.
  bool isDue(DateTime now) =>
      !suspended && !isNew && !dueAt.dateOnly.isAfter(now.dateOnly);

  int nextInterval(Grade grade, {int maxInterval = 365}) {
    if (grade == Grade.again) return 0;
    if (intervalDays == 0) return grade == Grade.easy ? 4 : 1;
    final factor = switch (grade) {
      Grade.hard => 1.2,
      Grade.easy => ease * 1.3,
      _ => ease,
    };
    final next = (intervalDays * factor).round();
    return next.clamp(intervalDays + 1, 100000).clamp(1, maxInterval);
  }

  Flashcard graded(Grade grade, DateTime now, {int maxInterval = 365}) {
    final days = nextInterval(grade, maxInterval: maxInterval);
    final change = switch (grade) {
      Grade.again => -0.2,
      Grade.hard => -0.15,
      Grade.good => 0.0,
      Grade.easy => 0.15,
    };
    return copyWith(
      intervalDays: days,
      ease: (ease + change).clamp(1.3, 3.0),
      dueAt: DateTime(now.year, now.month, now.day + days),
      reviews: reviews + 1,
      lapses: lapses + (grade == Grade.again && intervalDays > 0 ? 1 : 0),
    );
  }

  /// Forgets the schedule but keeps the content.
  Flashcard reset(DateTime now) =>
      copyWith(intervalDays: 0, ease: 2.5, reviews: 0, lapses: 0, dueAt: now);

  Flashcard copyWith({
    String? deckId,
    CardKind? kind,
    String? front,
    String? back,
    String? hint,
    DateTime? dueAt,
    int? intervalDays,
    double? ease,
    int? reviews,
    int? lapses,
    bool? starred,
    bool? suspended,
  }) => Flashcard(
    id: id,
    deckId: deckId ?? this.deckId,
    kind: kind ?? this.kind,
    front: front ?? this.front,
    back: back ?? this.back,
    hint: hint ?? this.hint,
    dueAt: dueAt ?? this.dueAt,
    intervalDays: intervalDays ?? this.intervalDays,
    ease: ease ?? this.ease,
    reviews: reviews ?? this.reviews,
    lapses: lapses ?? this.lapses,
    starred: starred ?? this.starred,
    suspended: suspended ?? this.suspended,
  );

  @override
  List<Object?> get props => [
    id,
    deckId,
    kind,
    front,
    back,
    hint,
    dueAt,
    intervalDays,
    ease,
    reviews,
    lapses,
    starred,
    suspended,
  ];
}
