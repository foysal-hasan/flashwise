import 'package:flashwise/core/core.dart';

import '../../domain/flashcard.dart';
import '../../domain/review.dart';

/// Scheduled review, or free practice that leaves the schedule alone.
enum StudyMode { review, cram }

class StudyState extends Equatable {
  const StudyState({
    required this.queue,
    required this.total,
    this.revealed = false,
    this.showHint = false,
    this.answered = 0,
    this.counts = const {},
    this.missed = const {},
    this.canUndo = false,
  });

  /// Ids of cards still to answer; the first is on screen.
  final List<String> queue;
  final int total;
  final bool revealed;
  final bool showHint;
  final int answered;
  final Map<Grade, int> counts;

  /// Cards answered "again" at least once.
  final Set<String> missed;
  final bool canUndo;

  bool get isFinished => queue.isEmpty;
  double get progress => total == 0 ? 0 : (total - queue.length) / total;

  StudyState copyWith({
    List<String>? queue,
    bool? revealed,
    bool? showHint,
    int? answered,
    Map<Grade, int>? counts,
    Set<String>? missed,
    bool? canUndo,
  }) => StudyState(
    queue: queue ?? this.queue,
    total: total,
    revealed: revealed ?? this.revealed,
    showHint: showHint ?? this.showHint,
    answered: answered ?? this.answered,
    counts: counts ?? this.counts,
    missed: missed ?? this.missed,
    canUndo: canUndo ?? this.canUndo,
  );

  @override
  List<Object?> get props => [
    queue,
    total,
    revealed,
    showHint,
    answered,
    counts,
    missed,
    canUndo,
  ];
}

/// Runs a session over [cardIds]. Cards graded "again" return a few places
/// later. The last answer can be undone.
class StudyCubit extends Cubit<StudyState> {
  StudyCubit({
    required List<String> cardIds,
    required this.mode,
    required this.cards,
    required this.log,
    required this.maxInterval,
  }) : super(StudyState(queue: cardIds, total: cardIds.length));

  static const _againGap = 3;

  final StudyMode mode;
  final CollectionCubit<Flashcard> cards;
  final CollectionCubit<ReviewLog> log;
  final int maxInterval;

  (StudyState, Flashcard, String)? _last;

  Flashcard? get current =>
      state.isFinished ? null : cards.byId(state.queue.first);

  void flip() => emit(state.copyWith(revealed: !state.revealed));

  void hint() => emit(state.copyWith(showHint: true));

  void grade(Grade grade) {
    final card = current;
    if (card == null) return skipMissing();
    final now = DateTime.now();
    final logId = newId();
    _last = (state, card, logId);
    if (mode == StudyMode.review) {
      final next = card.graded(grade, now, maxInterval: maxInterval);
      cards.update(next);
      log.add(
        ReviewLog(
          id: logId,
          cardId: card.id,
          deckId: card.deckId,
          at: now,
          grade: grade,
          wasNew: card.isNew,
          intervalDays: next.intervalDays,
        ),
      );
    }
    final rest = state.queue.skip(1).toList();
    if (grade == Grade.again) {
      rest.insert(_againGap.clamp(0, rest.length), card.id);
    }
    emit(
      state.copyWith(
        queue: rest,
        revealed: false,
        showHint: false,
        answered: state.answered + 1,
        counts: {...state.counts, grade: (state.counts[grade] ?? 0) + 1},
        missed: {...state.missed, if (grade == Grade.again) card.id},
        canUndo: true,
      ),
    );
  }

  /// Restores the previous card with its schedule.
  void undo() {
    final last = _last;
    if (last == null) return;
    final (previous, card, logId) = last;
    _last = null;
    if (mode == StudyMode.review) {
      cards.update(card);
      log.remove(logId);
    }
    emit(previous.copyWith(revealed: true, canUndo: false));
  }

  /// Drops a card that was deleted or suspended during the session.
  void skipMissing() => emit(
    state.copyWith(
      queue: state.queue.skip(1).toList(),
      revealed: false,
      showHint: false,
    ),
  );
}
