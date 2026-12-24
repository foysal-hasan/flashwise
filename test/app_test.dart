import 'dart:math';

import 'package:flashwise/app.dart';
import 'package:flashwise/data/mappers.dart';
import 'package:flashwise/data/mock_seed.dart';
import 'package:flashwise/domain/card_import.dart';
import 'package:flashwise/domain/card_query.dart';
import 'package:flashwise/domain/deck.dart';
import 'package:flashwise/domain/exam_plan.dart';
import 'package:flashwise/domain/flashcard.dart';
import 'package:flashwise/domain/notice.dart';
import 'package:flashwise/domain/quiz.dart';
import 'package:flashwise/domain/review.dart';
import 'package:flashwise/domain/study_queue.dart';
import 'package:flashwise/domain/study_stats.dart';
import 'support/test_app.dart';

void main() {
  smokeTest(
    name: 'flashwise',
    seed: mockSeed,
    app: (s) => FlashWiseApp(services: s),
  );

  final now = DateTime(2026, 3, 11, 15);
  DateTime day(int offset) => DateTime(2026, 3, 11 + offset);

  Flashcard card(
    String id, {
    int interval = 10,
    int due = 0,
    bool isNew = false,
    String front = 'q',
    String back = 'a',
  }) => Flashcard(
    id: id,
    deckId: 'd',
    front: front,
    back: back,
    dueAt: day(due),
    intervalDays: isNew ? 0 : interval,
    reviews: isNew ? 0 : 3,
  );

  Deck deck({DateTime? exam, bool archived = false}) => Deck(
    id: 'd',
    name: 'Deck',
    subject: 'Other',
    color: 0,
    createdAt: now,
    examOn: exam,
    archived: archived,
  );

  ReviewLog log(
    int offset, {
    Grade grade = Grade.good,
    bool wasNew = false,
    int hour = 9,
  }) => ReviewLog(
    id: 'r$offset$grade$wasNew$hour',
    cardId: 'c',
    deckId: 'd',
    at: day(offset).add(Duration(hours: hour)),
    grade: grade,
    wasNew: wasNew,
    intervalDays: 3,
  );

  group('scheduling', () {
    test('good multiplies the interval by ease', () {
      final next = card('c').graded(Grade.good, now);
      expect(next.intervalDays, 25);
      expect(next.dueAt, day(25));
      expect(next.stage, CardStage.mature);
    });

    test('again resets the interval, lowers ease and counts a lapse', () {
      final next = card('c').graded(Grade.again, now);
      expect(next.intervalDays, 0);
      expect(next.ease, closeTo(2.3, 0.001));
      expect(next.lapses, 1);
      expect(next.isDue(now), isTrue);
      expect(card('n', isNew: true).graded(Grade.again, now).lapses, 0);
    });

    test('ease stays within its bounds', () {
      var hard = card('c').copyWith(ease: 1.35);
      hard = hard.graded(Grade.again, now);
      expect(hard.ease, 1.3);
      final easy = card('c').copyWith(ease: 2.95).graded(Grade.easy, now);
      expect(easy.ease, 3);
    });

    test('the longest interval is respected', () {
      expect(card('c').nextInterval(Grade.easy, maxInterval: 30), 30);
      expect(
        card('c', interval: 30).nextInterval(Grade.hard, maxInterval: 30),
        30,
      );
    });

    test('a card is due from the start of its day', () {
      final tomorrow = Flashcard(
        id: 'c',
        deckId: 'd',
        front: 'q',
        back: 'a',
        dueAt: DateTime(2026, 3, 12, 23),
        reviews: 1,
      );
      expect(tomorrow.isDue(DateTime(2026, 3, 11, 23, 59)), isFalse);
      expect(tomorrow.isDue(DateTime(2026, 3, 12)), isTrue);
      expect(
        tomorrow.copyWith(suspended: true).isDue(DateTime(2026, 3, 13)),
        isFalse,
      );
    });
  });

  group('cloze cards', () {
    test('need exactly one blank', () {
      expect(Flashcard.blankOf('The {{heart}} pumps.'), 'heart');
      expect(Flashcard.blankOf('No blank'), isNull);
      expect(Flashcard.blankOf('{{a}} and {{b}}'), isNull);
    });
    test('hide and reveal the blank', () {
      final cloze = card('c').copyWith(
        kind: CardKind.cloze,
        front: 'Bile is stored in the {{gallbladder}}.',
        back: 'gallbladder',
      );
      expect(cloze.prompt, 'Bile is stored in the [ ... ].');
      expect(cloze.solution, 'Bile is stored in the gallbladder.');
    });
  });

  group('daily queue', () {
    final cards = [
      for (var i = 0; i < 10; i++) card('new$i', isNew: true),
      for (var i = 0; i < 6; i++) card('due$i', due: -i),
      card('later', due: 4),
    ];
    StudyQueue queue({
      List<ReviewLog> log = const [],
      DateTime? exam,
      bool archived = false,
      StudyLimits limits = const StudyLimits(newPerDay: 4, reviewsPerDay: 5),
    }) => StudyQueue.of(
      deck: deck(exam: exam, archived: archived),
      cards: cards,
      log: log,
      now: now,
      limits: limits,
    );

    test('applies both limits, most overdue first', () {
      final today = queue();
      expect(today.fresh, hasLength(4));
      expect(today.reviews, hasLength(5));
      expect(today.reviews.first.id, 'due5');
    });

    test('answers given today use up the limits', () {
      final today = queue(
        log: [
          log(0, wasNew: true),
          log(0, wasNew: true, hour: 10),
          log(0),
          log(-1),
        ],
      );
      expect(today.fresh, hasLength(2));
      expect(today.reviews, hasLength(4));
    });

    test('an exam raises the number of new cards', () {
      expect(queue(exam: day(4)).fresh, hasLength(5));
      expect(queue(exam: day(30)).fresh, hasLength(4));
    });

    test('archived decks are not studied', () {
      expect(queue(archived: true).isEmpty, isTrue);
    });
  });

  group('exam plan', () {
    test('keeps two days for review and handles the last days', () {
      final cards = [for (var i = 0; i < 12; i++) card('$i', isNew: true)];
      ExamPlan? plan(int days) =>
          ExamPlan.of(deck(exam: day(days)), cards, now);
      expect(plan(6)!.newPerDay, 3);
      expect(plan(1)!.newPerDay, 12);
      expect(plan(0)!.daysLeft, 0);
      expect(plan(-1), isNull);
    });
    test('the pace does not change while studying today', () {
      final left = [for (var i = 0; i < 9; i++) card('$i', isNew: true)];
      final plan = ExamPlan.of(deck(exam: day(6)), left, now, newDoneToday: 3);
      expect(plan!.newPerDay, 3);
    });
    test('readiness counts cards that last until the exam', () {
      final plan = ExamPlan.of(deck(exam: day(10)), [
        card('a', interval: 20, due: 5),
        card('b', interval: 2, due: 1),
      ], now);
      expect(plan!.readiness, 0.5);
    });
  });

  group('stats', () {
    test('retention ignores new cards and old answers', () {
      final stats = StudyStats([
        log(0),
        log(-1, grade: Grade.again),
        log(-2, wasNew: true, grade: Grade.again),
        log(-40, grade: Grade.again),
      ]);
      expect(stats.retention(now), 0.5);
      expect(StudyStats(const []).retention(now), isNull);
    });
    test('the streak survives until tonight', () {
      expect(StudyStats([log(-1), log(-2)]).streak(now), 2);
      expect(StudyStats([log(-2)]).streak(now), 0);
    });
    test('forecast puts overdue cards on today', () {
      final counts = forecast([
        card('a', due: -5),
        card('b'),
        card('c', due: 2),
        card('n', isNew: true),
      ], now);
      expect(counts, [2, 0, 1, 0, 0, 0, 0]);
    });
  });

  group('import and export', () {
    test('reads several separators and reports problems', () {
      final preview = parseCards(
        'Capital of Peru = Lima\n\nsol;sun\nluna\tmoon\nice - cold\nbroken\nQ = \nCAPITAL of peru = Cusco',
        const [],
      );
      expect(preview.pairs, [
        ('Capital of Peru', 'Lima'),
        ('sol', 'sun'),
        ('luna', 'moon'),
        ('ice', 'cold'),
      ]);
      expect(preview.invalidLines, [6, 7]);
      expect(preview.duplicates, 1);
    });
    test('hyphenated words are not split', () {
      expect(
        parseCards('well-known = famous', const []).pairs.single.$1,
        'well-known',
      );
    });
    test('CSV quotes commas and quotes', () {
      final csv = cardsToCsv([card('c', front: 'a, "b"', back: 'c')]);
      expect(csv, 'question,answer,hint\n"a, ""b""",c,');
    });
  });

  group('tests', () {
    final cards = [
      for (var i = 0; i < 8; i++) card('$i', front: 'q$i', back: 'a$i'),
    ];
    test('choices are distinct and contain the answer', () {
      final quiz = buildQuiz(
        cards,
        count: 5,
        format: QuizFormat.choice,
        random: Random(1),
      );
      expect(quiz, hasLength(5));
      for (final question in quiz) {
        expect(question.options.toSet(), hasLength(4));
        expect(question.options, contains(question.card.back));
      }
    });
    test('small decks fall back to written questions', () {
      final quiz = buildQuiz(
        cards.take(3).toList(),
        count: 3,
        format: QuizFormat.choice,
        random: Random(1),
      );
      expect(quiz.every((q) => q.isWritten), isTrue);
    });
    test('written answers ignore case, punctuation and articles', () {
      final question = QuizQuestion(card: card('c', back: 'The Milky Way'));
      expect(question.accepts(' milky way. '), isTrue);
      expect(question.accepts('andromeda'), isFalse);
      expect(question.accepts(''), isFalse);
    });
  });

  test('card search combines text, filter, deck and order', () {
    final cards = [
      card('a', front: 'Femur').copyWith(starred: true),
      card('b', front: 'Patella').copyWith(lapses: 5),
      card('c', front: 'Fibula').copyWith(deckId: 'other'),
    ];
    List<String> ids(CardQuery q) => [
      for (final c in q.apply(cards, now)) c.id,
    ];
    expect(ids(const CardQuery(text: 'f')), ['a', 'c']);
    expect(ids(const CardQuery(filter: CardFilter.starred)), ['a']);
    expect(ids(const CardQuery(deckId: 'other')), ['c']);
    expect(ids(const CardQuery(sort: CardSort.hardest)).first, 'b');
  });

  test('inbox reports exams, due cards, leeches and an open streak', () {
    final notices = noticesFor(
      now: now,
      decks: [deck(exam: day(3))],
      cards: [
        card('due'),
        card('leech', due: 9).copyWith(lapses: 4),
        card('new', isNew: true),
      ],
      log: [log(-1), log(-2)],
      results: const [],
      dailyGoal: 20,
    );
    expect(notices.map((n) => n.kind), [
      NoticeKind.exam,
      NoticeKind.due,
      NoticeKind.streak,
      NoticeKind.leech,
    ]);
  });

  test('seed decks have valid, distinct cards', () {
    final cards = mockSeed['cards']!.map(cardFromJson).toList();
    expect(cards.map((c) => c.id).toSet(), hasLength(cards.length));
    for (final c in cards) {
      expect(c.back, isNotEmpty);
      expect(c.prompt, isNot(contains('{{')));
      expect(cardFromJson(cardToJson(c)), c);
    }
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'flashwise',
    seed: mockSeed,
    app: (s) => FlashWiseApp(services: s),
  );
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  }

  testWidgets('grades a card and undoes the answer', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Start studying'));
    await settle(tester);
    final before = (tester.widget(find.textContaining(' left')) as Text).data;
    await tester.tap(find.text('Show answer'));
    await settle(tester);
    expect(find.text('ANSWER'), findsOneWidget);
    await tester.tap(find.text('Good'));
    await settle(tester);
    expect(find.text(before!), findsNothing);
    await tester.tap(find.byTooltip('Undo last answer'));
    await settle(tester);
    expect(find.text(before), findsOneWidget);
    expect(find.text('ANSWER'), findsOneWidget);
    await close(tester);
  });

  testWidgets('imports cards into a new deck and deletes it with undo', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Decks'));
    await settle(tester);
    await tester.tap(find.text('New deck'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Rivers');
    await tester.tap(find.text('Create deck'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'rivers');
    await settle(tester);
    await tester.open(find.text('Rivers'));
    await tester.open(find.text('Import'));
    await tester.enterText(
      find.byType(TextField),
      'Longest river in Europe = Volga\nRiver through Paris = Seine',
    );
    await settle(tester);
    await tester.tap(find.text('Import 2 cards'));
    await settle(tester);
    expect(find.text('2 cards'), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Delete deck'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(find.text('Rivers deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('2 cards, Geography'), findsOneWidget);
    await close(tester);
  });

  testWidgets('selects several cards and stars them', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Cards'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'moons of mars');
    await settle(tester);
    await tester.longPress(find.text('Moons of Mars'));
    await settle(tester);
    await tester.tap(find.byTooltip('Suspend or resume selected'));
    await settle(tester);
    await tester.tap(find.text('Suspended').first);
    await settle(tester);
    expect(find.text('Moons of Mars'), findsOneWidget);
    await close(tester);
  });
}
