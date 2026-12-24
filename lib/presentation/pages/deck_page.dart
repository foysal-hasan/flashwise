import 'package:flashwise/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/card_import.dart';
import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../../domain/review.dart';
import '../cubits/deck_actions.dart';
import '../study_context.dart';
import '../widgets/card_tile.dart';
import '../widgets/deck_tile.dart';
import '../widgets/exam_card.dart';
import '../widgets/study_modes.dart';
import '../widgets/style.dart';
import 'card_form_page.dart';
import 'deck_form_page.dart';
import 'import_page.dart';
import 'results_page.dart';

enum _DeckAction { edit, import, export, archive, delete }

class DeckPage extends StatelessWidget {
  const DeckPage({super.key, required this.deckId});

  final String deckId;

  Future<void> _run(
    BuildContext context,
    _DeckAction action,
    Deck deck,
    List<Flashcard> cards,
  ) async {
    switch (action) {
      case _DeckAction.edit:
        await context.push<void>(DeckFormPage(deck: deck));
      case _DeckAction.import:
        await context.push<void>(ImportPage(deck: deck));
      case _DeckAction.export:
        await Clipboard.setData(ClipboardData(text: cardsToCsv(cards)));
        if (context.mounted) {
          context.toast('${cards.length} cards copied as CSV');
        }
      case _DeckAction.archive:
        await context.read<CollectionCubit<Deck>>().update(
          deck.copyWith(archived: !deck.archived),
        );
        if (context.mounted) {
          context.toast(
            deck.archived ? 'Deck is active again' : 'Deck archived',
          );
        }
      case _DeckAction.delete:
        final sure = await context.confirm(
          title: 'Delete ${deck.name}?',
          message: 'Its ${cards.length} cards are deleted too.',
          action: 'Delete',
        );
        if (!sure || !context.mounted) return;
        final undo = DeckActions.of(context).delete(deck);
        showUndo(context, '${deck.name} deleted', () async => (await undo)());
        context.pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final deck = context.watch<CollectionCubit<Deck>>().byId(deckId);
    if (deck == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.style_rounded,
          title: 'This deck was deleted',
        ),
      );
    }
    final cards = context
        .watchAll<Flashcard>()
        .where((c) => c.deckId == deckId)
        .toList();
    final queue = context.watchQueue(deck);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit deck',
            onPressed: () => context.push<void>(DeckFormPage(deck: deck)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<_DeckAction>(
            tooltip: 'More',
            onSelected: (a) => _run(context, a, deck, cards),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _DeckAction.import,
                child: Text('Import cards'),
              ),
              const PopupMenuItem(
                value: _DeckAction.export,
                child: Text('Copy as CSV'),
              ),
              PopupMenuItem(
                value: _DeckAction.archive,
                child: Text(deck.archived ? 'Unarchive' : 'Archive'),
              ),
              const PopupMenuItem(
                value: _DeckAction.delete,
                child: Text('Delete deck'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          _DeckHeader(deck: deck, cards: cards),
          const SizedBox(height: 14),
          if (deck.examOn != null) ...[
            ExamCard(deck: deck, isLink: false),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: queue.isEmpty
                ? null
                : () => context.startReview(deck.name, [deck]),
            child: Text(
              deck.archived
                  ? 'Archived'
                  : queue.isEmpty
                  ? 'Done for today'
                  : 'Study ${queue.length} cards',
            ),
          ),
          const SizedBox(height: 10),
          StudyModes(deck: deck, cards: cards),
          _Results(deckId: deckId),
          SectionHeader(
            '${cards.length} cards',
            actionLabel: 'Import',
            onAction: () => context.push<void>(ImportPage(deck: deck)),
          ),
          if (cards.isEmpty)
            Text(
              'Add a card, or import a list of notes in one go.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (i, card) in cards.indexed) ...[
                    if (i > 0) const Divider(indent: 16, endIndent: 16),
                    CardTile(card: card),
                  ],
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => context.push<void>(CardFormPage(deckId: deckId)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add card'),
      ),
    );
  }
}

class _DeckHeader extends StatelessWidget {
  const _DeckHeader({required this.deck, required this.cards});

  final Deck deck;
  final List<Flashcard> cards;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Pill(
        deck.subject,
        icon: subjectIcon(deck.subject),
        color: Color(deck.color),
      ),
      const SizedBox(height: 8),
      Text(deck.name, style: context.text.headlineMedium),
      if (deck.description.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(
          deck.description,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
      const SizedBox(height: 16),
      StageBar(cards: cards, height: 12),
      const SizedBox(height: 8),
      Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          for (final stage in CardStage.values.reversed)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                CircleAvatar(radius: 4, backgroundColor: stageColor(stage)),
                Text(
                  '${stage.label} ${cards.where((c) => c.stage == stage).length}',
                  style: context.text.labelMedium,
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

/// Latest test and best match time of the deck.
class _Results extends StatelessWidget {
  const _Results({required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context) {
    final results = context
        .watchAll<DrillResult>()
        .where((r) => r.deckId == deckId)
        .toList();
    if (results.isEmpty) return const SizedBox.shrink();
    final tests = results.where((r) => r.kind == DrillKind.test);
    final matches = results.where((r) => r.kind == DrillKind.match);
    final best = matches.isEmpty
        ? null
        : matches.map((r) => r.seconds).reduce((a, b) => a < b ? a : b);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: () => context.push<void>(ResultsPage(deckId: deckId)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                [
                  if (tests.isNotEmpty)
                    'Last test ${Fmt.percent(tests.first.score)}',
                  if (best != null) 'Best match $best s',
                ].join('   '),
                style: context.text.titleSmall,
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
