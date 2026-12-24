import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/exam_plan.dart';
import '../../domain/flashcard.dart';
import '../pages/deck_page.dart';
import '../study_context.dart';

/// Countdown and pace for a deck with an exam date.
class ExamCard extends StatelessWidget {
  const ExamCard({super.key, required this.deck, this.isLink = true});

  final Deck deck;

  /// Opens the deck when tapped.
  final bool isLink;

  String _advice(ExamPlan plan) {
    if (plan.newLeft == 0) return 'All cards seen. Keep up with reviews.';
    final cards = plan.newLeft == 1 ? 'card' : 'cards';
    return '${plan.newLeft} $cards not seen yet, '
        '${plan.newPerDay} a day keeps you on track.';
  }

  @override
  Widget build(BuildContext context) {
    final plan = ExamPlan.of(
      deck,
      context.watchAll<Flashcard>().where((c) => c.deckId == deck.id).toList(),
      DateTime.now(),
    );
    if (plan == null) return const SizedBox.shrink();
    final color = Color(deck.color);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: isLink
          ? () => context.push<void>(DeckPage(deckId: deck.id))
          : null,
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text('${plan.daysLeft}', style: context.text.titleLarge),
                Text(
                  plan.daysLeft == 1 ? 'day' : 'days',
                  style: context.text.labelMedium,
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLink ? deck.name : 'Exam on ${Fmt.date(deck.examOn!)}',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  _advice(plan),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: plan.readiness,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(7),
                        color: color,
                        backgroundColor: context.colors.outlineVariant,
                      ),
                    ),
                    Text(
                      '${Fmt.percent(plan.readiness)} ready',
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
