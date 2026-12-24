import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../../domain/review.dart';
import '../cubits/deck_actions.dart';
import '../study_context.dart';
import '../widgets/card_tile.dart';
import '../widgets/flip_card.dart';
import '../widgets/style.dart';
import 'card_form_page.dart';
import 'deck_page.dart';

enum _CardAction { suspend, reset, delete }

/// One card with its schedule and review history.
class CardPage extends StatefulWidget {
  const CardPage({super.key, required this.cardId});

  final String cardId;

  @override
  State<CardPage> createState() => _CardPageState();
}

class _CardPageState extends State<CardPage> {
  bool _revealed = false;

  Future<void> _run(_CardAction action, Flashcard card) async {
    final cards = context.read<CollectionCubit<Flashcard>>();
    switch (action) {
      case _CardAction.suspend:
        await cards.update(card.copyWith(suspended: !card.suspended));
      case _CardAction.reset:
        final sure = await context.confirm(
          title: 'Start this card over?',
          message: 'It becomes a new card. Its history is kept.',
          action: 'Reset',
        );
        if (sure) await cards.update(card.reset(DateTime.now()));
      case _CardAction.delete:
        final undo = DeckActions.of(context).deleteCards({card.id});
        showUndo(context, 'Card deleted', () async => (await undo)());
        context.pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = context.watch<CollectionCubit<Flashcard>>();
    final card = cards.byId(widget.cardId);
    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.style_rounded,
          title: 'This card was deleted',
        ),
      );
    }
    final deck = context.watch<CollectionCubit<Deck>>().byId(card.deckId);
    final color = Color(deck?.color ?? 0xFF6366F1);
    final history =
        context.watchAll<ReviewLog>().where((r) => r.cardId == card.id).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card'),
        actions: [
          IconButton(
            tooltip: card.starred ? 'Remove star' : 'Star card',
            onPressed: () =>
                cards.update(card.copyWith(starred: !card.starred)),
            icon: Icon(
              card.starred ? Icons.star_rounded : Icons.star_outline_rounded,
              color: card.starred ? const Color(0xFFF0A020) : null,
            ),
          ),
          IconButton(
            tooltip: 'Edit card',
            onPressed: () => context.push<void>(
              CardFormPage(deckId: card.deckId, card: card),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<_CardAction>(
            tooltip: 'More',
            onSelected: (action) => _run(action, card),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _CardAction.suspend,
                child: Text(card.suspended ? 'Resume card' : 'Suspend card'),
              ),
              const PopupMenuItem(
                value: _CardAction.reset,
                child: Text('Start over'),
              ),
              const PopupMenuItem(
                value: _CardAction.delete,
                child: Text('Delete card'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SizedBox(
            height: 280,
            child: FlipCard(
              card: card,
              color: color,
              revealed: _revealed,
              showHint: true,
              onTap: () => setState(() => _revealed = !_revealed),
            ),
          ),
          const SizedBox(height: 16),
          if (card.isLeech) ...[
            _LeechNote(card: card),
            const SizedBox(height: 12),
          ],
          AppCard(
            child: Column(
              spacing: 12,
              children: [
                if (deck != null)
                  _Fact(
                    'Deck',
                    deck.name,
                    onTap: () => context.push<void>(DeckPage(deckId: deck.id)),
                  ),
                _Fact('Status', card.stage.label),
                _Fact('Next review', dueLabel(card, DateTime.now())),
                if (!card.isNew) ...[
                  _Fact('Interval', spanLabel(card.intervalDays)),
                  _Fact('Ease', Fmt.percent(card.ease)),
                  _Fact('Answers', '${card.reviews}'),
                  _Fact(
                    'Forgotten',
                    card.lapses == 1 ? 'Once' : '${card.lapses} times',
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('History'),
          if (history.isEmpty)
            Text(
              'Answers are listed here once you study this card.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final entry in history.take(12))
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 6,
                        backgroundColor: gradeColor(entry.grade),
                      ),
                      title: Text(entry.grade.label),
                      subtitle: Text(
                        '${Fmt.weekday(entry.at)}, ${Fmt.time(entry.at)}',
                      ),
                      trailing: Text(
                        entry.intervalDays == 0
                            ? 'Relearn'
                            : 'Next in ${spanLabel(entry.intervalDays)}',
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LeechNote extends StatelessWidget {
  const _LeechNote({required this.card});

  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    final tone = gradeColor(Grade.again);
    return AppCard(
      color: Color.alphaBlend(
        tone.withValues(alpha: 0.10),
        context.colors.surfaceContainerLow,
      ),
      child: Row(
        spacing: 12,
        children: [
          Icon(Icons.bug_report_rounded, color: tone),
          Expanded(
            child: Text(
              'Forgotten ${card.lapses} times. Shorter wording or a hint '
              'usually helps more than extra reviews.',
              style: context.text.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: context.text.titleSmall?.copyWith(
            color: onTap == null ? null : context.colors.primary,
          ),
        ),
      ],
    ),
  );
}
