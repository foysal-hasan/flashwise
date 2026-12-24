import 'dart:math';

import 'package:flashwise/core/core.dart';

import 'flashcard.dart';

enum QuizFormat {
  choice('Multiple choice'),
  written('Written'),
  mixed('Mixed');

  const QuizFormat(this.label);

  final String label;
}

/// Fewest cards for a test with three wrong options per question.
const minQuizCards = 4;

class QuizQuestion extends Equatable {
  const QuizQuestion({required this.card, this.options = const []});

  final Flashcard card;

  /// Empty for written questions.
  final List<String> options;

  bool get isWritten => options.isEmpty;

  /// Ignores case, punctuation, extra spaces and a leading article.
  bool accepts(String response) => _plain(response) == _plain(card.back);

  static String _plain(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'''[.,;:!?'"()]'''), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceFirst(RegExp(r'^(the|a|an) '), '');

  @override
  List<Object?> get props => [card, options];
}

/// Picks [count] cards and builds questions. Wrong options come from other
/// answers in the same deck.
List<QuizQuestion> buildQuiz(
  List<Flashcard> cards, {
  required int count,
  required QuizFormat format,
  required Random random,
}) {
  final pool = [...cards]..shuffle(random);
  final answers = {for (final c in cards) c.back}.toList();
  return [
    for (final (i, card) in pool.take(count).indexed)
      if (format == QuizFormat.written ||
          (format == QuizFormat.mixed && i.isOdd) ||
          answers.length < minQuizCards)
        QuizQuestion(card: card)
      else
        QuizQuestion(
          card: card,
          options: [
            card.back,
            ...([...answers]
                  ..remove(card.back)
                  ..shuffle(random))
                .take(3),
          ]..shuffle(random),
        ),
  ];
}
