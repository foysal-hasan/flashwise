import 'package:flashwise/core/core.dart';

import '../domain/deck.dart';
import '../domain/flashcard.dart';
import '../domain/review.dart';

DateTime _time(Object? value) => DateTime.parse(value! as String).toLocal();
String _iso(DateTime value) => value.toUtc().toIso8601String();
int _int(Object? value) => (value! as num).toInt();

Deck deckFromJson(Json json) => Deck(
  id: json['id'] as String,
  name: json['name'] as String,
  subject: json['subject'] as String,
  description: json['description'] as String? ?? '',
  color: _int(json['color']),
  createdAt: _time(json['createdAt']),
  examOn: json['examOn'] == null ? null : _time(json['examOn']),
  archived: json['archived'] as bool? ?? false,
);

Json deckToJson(Deck deck) => {
  'id': deck.id,
  'name': deck.name,
  'subject': deck.subject,
  'description': deck.description,
  'color': deck.color,
  'createdAt': _iso(deck.createdAt),
  'examOn': deck.examOn == null ? null : _iso(deck.examOn!),
  'archived': deck.archived,
};

Flashcard cardFromJson(Json json) => Flashcard(
  id: json['id'] as String,
  deckId: json['deckId'] as String,
  kind: CardKind.values.byName(json['kind'] as String),
  front: json['front'] as String,
  back: json['back'] as String,
  hint: json['hint'] as String? ?? '',
  dueAt: _time(json['dueAt']),
  intervalDays: _int(json['intervalDays']),
  ease: (json['ease'] as num).toDouble(),
  reviews: _int(json['reviews']),
  lapses: _int(json['lapses']),
  starred: json['starred'] as bool? ?? false,
  suspended: json['suspended'] as bool? ?? false,
);

Json cardToJson(Flashcard card) => {
  'id': card.id,
  'deckId': card.deckId,
  'kind': card.kind.name,
  'front': card.front,
  'back': card.back,
  'hint': card.hint,
  'dueAt': _iso(card.dueAt),
  'intervalDays': card.intervalDays,
  'ease': card.ease,
  'reviews': card.reviews,
  'lapses': card.lapses,
  'starred': card.starred,
  'suspended': card.suspended,
};

ReviewLog reviewFromJson(Json json) => ReviewLog(
  id: json['id'] as String,
  cardId: json['cardId'] as String,
  deckId: json['deckId'] as String,
  at: _time(json['at']),
  grade: Grade.values.byName(json['grade'] as String),
  wasNew: json['wasNew'] as bool,
  intervalDays: _int(json['intervalDays']),
);

Json reviewToJson(ReviewLog log) => {
  'id': log.id,
  'cardId': log.cardId,
  'deckId': log.deckId,
  'at': _iso(log.at),
  'grade': log.grade.name,
  'wasNew': log.wasNew,
  'intervalDays': log.intervalDays,
};

DrillResult resultFromJson(Json json) => DrillResult(
  id: json['id'] as String,
  deckId: json['deckId'] as String,
  kind: DrillKind.values.byName(json['kind'] as String),
  at: _time(json['at']),
  correct: _int(json['correct']),
  total: _int(json['total']),
  seconds: _int(json['seconds']),
  missed: (json['missed'] as List<dynamic>).cast<String>(),
);

Json resultToJson(DrillResult result) => {
  'id': result.id,
  'deckId': result.deckId,
  'kind': result.kind.name,
  'at': _iso(result.at),
  'correct': result.correct,
  'total': result.total,
  'seconds': result.seconds,
  'missed': result.missed,
};

LibraryDeck libraryFromJson(Json json) => LibraryDeck(
  id: json['id'] as String,
  name: json['name'] as String,
  subject: json['subject'] as String,
  author: json['author'] as String,
  description: json['description'] as String,
  color: _int(json['color']),
  cards: [
    for (final card in (json['cards'] as List<dynamic>).cast<Json>())
      (card['front'] as String, card['back'] as String),
  ],
);

/// The library is read-only.
Json readOnly(Object _) => throw UnsupportedError('Library content');
