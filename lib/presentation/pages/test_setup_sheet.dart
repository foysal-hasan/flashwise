import 'dart:math';

import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../../domain/quiz.dart';
import 'test_page.dart';

/// Chooses length and format of a test.
class TestSetupSheet extends StatefulWidget {
  const TestSetupSheet({
    super.key,
    required this.deck,
    required this.cards,
    required this.opener,
  });

  final Deck deck;
  final List<Flashcard> cards;

  /// Context below the sheet, used to push the test.
  final BuildContext opener;

  @override
  State<TestSetupSheet> createState() => _TestSetupSheetState();
}

class _TestSetupSheetState extends State<TestSetupSheet> {
  QuizFormat _format = QuizFormat.choice;
  bool _starredOnly = false;
  late int _count = _lengths.first;

  int get _starred => widget.cards.where((c) => c.starred).length;
  int get _pool => _starredOnly ? _starred : widget.cards.length;

  List<int> get _lengths => {
    for (final n in const [5, 10, 20])
      if (n < _pool) n,
    _pool,
  }.toList();

  void _start() {
    final pool = _starredOnly
        ? widget.cards.where((c) => c.starred).toList()
        : widget.cards;
    final questions = buildQuiz(
      pool,
      count: _count,
      format: _format,
      random: Random(),
    );
    context.pop<void>();
    if (widget.opener.mounted) {
      widget.opener.push<void>(
        TestPage(deck: widget.deck, questions: questions),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Test yourself', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'A score for you. It does not change the review schedule.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SectionHeader('Questions'),
      ChoiceChips<int>(
        values: _lengths,
        selected: _count,
        labelOf: (n) => n == _pool ? 'All $n' : '$n',
        onSelected: (n) => setState(() => _count = n),
      ),
      const SectionHeader('Format'),
      ChoiceChips<QuizFormat>(
        values: QuizFormat.values,
        selected: _format,
        labelOf: (f) => f.label,
        onSelected: (f) => setState(() => _format = f),
      ),
      const SizedBox(height: 12),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Starred cards only'),
        subtitle: Text('$_starred starred in this deck'),
        value: _starredOnly,
        onChanged: _starred == 0
            ? null
            : (v) => setState(() {
                _starredOnly = v;
                _count = _lengths.first;
              }),
      ),
      const SizedBox(height: 12),
      FilledButton(onPressed: _start, child: const Text('Start test')),
    ],
  );
}
