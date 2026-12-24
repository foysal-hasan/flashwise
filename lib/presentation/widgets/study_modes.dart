import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../../domain/quiz.dart';
import '../pages/match_page.dart';
import '../pages/test_setup_sheet.dart';
import '../study_context.dart';

/// Extra ways to practise a deck. None of them changes the schedule.
class StudyModes extends StatelessWidget {
  const StudyModes({super.key, required this.deck, required this.cards});

  final Deck deck;
  final List<Flashcard> cards;

  @override
  Widget build(BuildContext context) {
    final active = cards.where((c) => !c.suspended).toList();
    final enough = {for (final c in active) c.back}.length >= minQuizCards;
    void needMore() =>
        context.toast('Add at least $minQuizCards cards for this mode.');
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: _Mode(
            icon: Icons.checklist_rounded,
            label: 'Test',
            onTap: enough
                ? () => context.sheet<void>(
                    (_) => TestSetupSheet(
                      deck: deck,
                      cards: active,
                      opener: context,
                    ),
                  )
                : needMore,
          ),
        ),
        Expanded(
          child: _Mode(
            icon: Icons.extension_rounded,
            label: 'Match',
            onTap: enough
                ? () => context.push<void>(MatchPage(deck: deck, cards: active))
                : needMore,
          ),
        ),
        Expanded(
          child: _Mode(
            icon: Icons.shuffle_rounded,
            label: 'Cram',
            onTap: () => context.startCram('Cram ${deck.name}', active),
          ),
        ),
      ],
    );
  }
}

class _Mode extends StatelessWidget {
  const _Mode({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 14),
    onTap: onTap,
    child: Column(
      spacing: 6,
      children: [
        Icon(icon, color: context.colors.primary),
        Text(label, style: context.text.titleSmall),
      ],
    ),
  );
}
