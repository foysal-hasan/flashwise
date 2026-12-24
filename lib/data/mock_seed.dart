import 'dart:math';

import 'package:flashwise/core/core.dart';

import '../domain/flashcard.dart';
import 'seed_decks.dart';

DateTime _day(int offset, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, hour, minute);
}

String _iso(DateTime time) => time.toUtc().toIso8601String();

/// Share of each deck that has been studied, in cards.
const _studied = [9, 8, 11, 6, 7, 9, 8, 4, 6];

Json _card(int deck, int index, String line) {
  final blank = Flashcard.blankOf(line);
  final n = deck * 3 + index;
  final isNew = index >= _studied[deck];
  final interval = isNew ? 0 : const [3, 8, 21, 5, 34, 1, 13, 55][n % 8];
  final isLeech = !isNew && n % 19 == 7;
  final offset = isNew
      ? 0
      : n % 3 == 0
      ? -(n % 2)
      : 1 + n % interval.clamp(1, 13);
  return {
    'id': 'd$deck-c$index',
    'deckId': 'd$deck',
    'kind': (blank == null ? CardKind.basic : CardKind.cloze).name,
    'front': blank == null ? line.split(' = ').first : line,
    'back': blank ?? line.split(' = ').last,
    'hint': switch (line) {
      _ when line.contains('Myanmar') => 'Not Yangon, the largest city',
      _ when line.contains('Stapes') => 'In the middle ear',
      _ when line.contains('Tungsten') => 'From the German name, Wolfram',
      _ => '',
    },
    'dueAt': _iso(_day(offset, 9)),
    'intervalDays': interval,
    'ease': isLeech ? 1.5 : 2.5 - (n % 4) * 0.15,
    'reviews': isNew ? 0 : 3 + n % 6,
    'lapses': isLeech ? 5 : (isNew ? 0 : n % 3),
    'starred': n % 7 == 3,
    'suspended': n % 29 == 28,
  };
}

/// Ten weeks of study with a rest day now and then.
List<Json> _reviews() {
  final random = Random(7);
  return [
    for (var day = 0; day < 70; day++)
      if (day < 9 || day % 6 != 3)
        for (var i = 0; i < (day == 0 ? 8 : 6 + random.nextInt(13)); i++)
          () {
            final deck = random.nextInt(deckContent.length);
            final card = random.nextInt(_studied[deck]);
            final roll = random.nextInt(100);
            final wasNew = day > 0 && i < 2;
            return {
              'id': 'r$day-$i',
              'cardId': 'd$deck-c$card',
              'deckId': 'd$deck',
              'at': _iso(
                day == 0
                    ? _day(0, 0, i + 1)
                    : _day(-day, const [7, 8, 13, 19, 20][i % 5], i * 3),
              ),
              'grade':
                  (roll < 11
                          ? Grade.again
                          : roll < 26
                          ? Grade.hard
                          : roll < 82
                          ? Grade.good
                          : Grade.easy)
                      .name,
              'wasNew': wasNew,
              'intervalDays': roll < 11 ? 0 : 1 + random.nextInt(30),
            };
          }(),
  ];
}

const _results = [
  (0, 'test', 1, 9, 10, 74),
  (2, 'test', 2, 10, 10, 58),
  (6, 'match', 3, 6, 6, 21),
  (1, 'test', 5, 6, 10, 112),
  (0, 'match', 6, 6, 6, 27),
  (5, 'test', 9, 4, 5, 41),
  (0, 'test', 12, 7, 10, 96),
  (2, 'match', 14, 6, 6, 34),
  (4, 'test', 16, 5, 5, 38),
];

final MockSeed mockSeed = {
  'decks': [
    for (final (i, d) in deckContent.indexed)
      {
        'id': 'd$i',
        'name': d.$1,
        'subject': d.$2,
        'color': d.$3,
        'description': d.$4,
        'createdAt': _iso(_day(-90 + i * 9)),
        'examOn': switch (i) {
          1 => _iso(_day(9)),
          3 => _iso(_day(24)),
          _ => null,
        },
        'archived': i == 8,
      },
  ],
  'cards': [
    for (final (i, d) in deckContent.indexed)
      for (final (j, line) in d.$5.trim().split('\n').indexed)
        _card(i, j, line),
  ],
  'reviews': _reviews(),
  'results': [
    for (final (i, r) in _results.indexed)
      {
        'id': 't$i',
        'deckId': 'd${r.$1}',
        'kind': r.$2,
        'at': _iso(_day(-r.$3, 18, 20)),
        'correct': r.$4,
        'total': r.$5,
        'seconds': r.$6,
        'missed': [for (var m = 0; m < r.$5 - r.$4; m++) 'd${r.$1}-c$m'],
      },
  ],
  'library': [
    for (final (i, l) in libraryContent.indexed)
      {
        'id': 'lib$i',
        'name': l.$1,
        'subject': l.$2,
        'author': l.$3,
        'color': l.$4,
        'description': l.$5,
        'cards': [
          for (final line in l.$6.trim().split('\n'))
            {'front': line.split(' = ').first, 'back': line.split(' = ').last},
        ],
      },
  ],
};
