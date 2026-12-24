import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../pages/deck_page.dart';
import '../study_context.dart';
import 'card_stack.dart';
import 'style.dart';

/// Share of new, learning and mature cards as one bar.
class StageBar extends StatelessWidget {
  const StageBar({super.key, required this.cards, this.height = 8});

  final List<Flashcard> cards;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: SizedBox(
      height: height,
      child: Row(
        spacing: 2,
        children: [
          if (cards.isEmpty)
            Expanded(child: ColoredBox(color: context.colors.outlineVariant)),
          for (final stage in CardStage.values.reversed)
            if (cards.where((c) => c.stage == stage).length case final n
                when n > 0)
              Expanded(
                flex: n,
                child: ColoredBox(
                  color: stageColor(stage),
                  child: const SizedBox.expand(),
                ),
              ),
        ],
      ),
    ),
  );
}

class DeckTile extends StatelessWidget {
  const DeckTile({super.key, required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context) {
    final cards = context
        .watchAll<Flashcard>()
        .where((c) => c.deckId == deck.id)
        .toList();
    final queue = context.watchQueue(deck);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(DeckPage(deckId: deck.id)),
      child: Row(
        children: [
          DeckCover(color: Color(deck.color), icon: subjectIcon(deck.subject)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deck.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${cards.length} cards, ${deck.subject}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 9),
                StageBar(cards: cards, height: 6),
              ],
            ),
          ),
          const SizedBox(width: 14),
          if (deck.archived)
            const Icon(Icons.inventory_2_outlined, size: 20)
          else if (queue.isEmpty)
            Icon(
              Icons.check_circle_rounded,
              color: stageColor(CardStage.mature),
              semanticLabel: 'Done for today',
            )
          else
            Container(
              constraints: const BoxConstraints(minWidth: 38),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${queue.length}',
                semanticsLabel: '${queue.length} cards for today',
                style: context.text.titleMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
