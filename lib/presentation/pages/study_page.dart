import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../../domain/review.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/study_cubit.dart';
import '../widgets/flip_card.dart';
import '../widgets/grade_bar.dart';
import '../widgets/study_summary.dart';
import 'card_form_page.dart';

class StudyPage extends StatelessWidget {
  const StudyPage({
    super.key,
    required this.title,
    required this.mode,
    required this.cardIds,
  });

  final String title;
  final StudyMode mode;
  final List<String> cardIds;

  @override
  Widget build(BuildContext context) => BlocProvider<StudyCubit>(
    create: (context) => StudyCubit(
      cardIds: cardIds,
      mode: mode,
      cards: context.read<CollectionCubit<Flashcard>>(),
      log: context.read<CollectionCubit<ReviewLog>>(),
      maxInterval: context.read<PrefsCubit>().state.maxInterval,
    ),
    child: _StudyView(title: title),
  );
}

enum _StudyAction { star, edit, suspend }

class _StudyView extends StatelessWidget {
  const _StudyView({required this.title});

  final String title;

  void _run(BuildContext context, _StudyAction action, Flashcard card) {
    final cards = context.read<CollectionCubit<Flashcard>>();
    switch (action) {
      case _StudyAction.star:
        cards.update(card.copyWith(starred: !card.starred));
      case _StudyAction.edit:
        context.push<void>(CardFormPage(deckId: card.deckId, card: card));
      case _StudyAction.suspend:
        cards.update(card.copyWith(suspended: true));
        context.read<StudyCubit>().skipMissing();
        context.toast('Suspended. Find it under Cards to resume it.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final study = context.watch<StudyCubit>();
    final state = study.state;
    // Rebuilds after the card is starred or edited.
    context.watch<CollectionCubit<Flashcard>>();
    final card = study.current;
    if (state.isFinished) {
      return StudySummary(title: title, state: state, mode: study.mode);
    }
    final deck = card == null
        ? null
        : context.read<CollectionCubit<Deck>>().byId(card.deckId);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'End session',
          onPressed: () => context.pop<void>(),
          icon: const Icon(Icons.close_rounded),
        ),
        titleSpacing: 0,
        title: Text(title, style: context.text.titleMedium),
        actions: [
          IconButton(
            tooltip: 'Undo last answer',
            onPressed: state.canUndo ? study.undo : null,
            icon: const Icon(Icons.undo_rounded),
          ),
          if (card != null)
            PopupMenuButton<_StudyAction>(
              tooltip: 'Card options',
              onSelected: (action) => _run(context, action, card),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _StudyAction.star,
                  child: Text(card.starred ? 'Remove star' : 'Star card'),
                ),
                const PopupMenuItem(
                  value: _StudyAction.edit,
                  child: Text('Edit card'),
                ),
                const PopupMenuItem(
                  value: _StudyAction.suspend,
                  child: Text('Suspend card'),
                ),
              ],
            ),
        ],
      ),
      body: card == null
          ? EmptyState(
              icon: Icons.style_rounded,
              title: 'This card is gone',
              actionLabel: 'Next card',
              onAction: study.skipMissing,
            )
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: state.progress,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: context.colors.outlineVariant,
                        ),
                      ),
                      Text(
                        '${state.queue.length} left',
                        style: context.text.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (deck != null)
                        Flexible(
                          child: Pill(deck.name, color: Color(deck.color)),
                        ),
                      const Spacer(),
                      if (study.mode == StudyMode.cram)
                        const Pill('Schedule unchanged')
                      else if (card.isNew)
                        const Pill('New card', color: Color(0xFF1D8DE0)),
                      if (card.starred) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star_rounded,
                          size: 20,
                          color: Color(0xFFF0A020),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: FlipCard(
                      key: ValueKey('${card.id}${state.answered}'),
                      card: card,
                      color: Color(deck?.color ?? 0xFF6366F1),
                      revealed: state.revealed,
                      showHint: state.showHint,
                      onTap: study.flip,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (state.revealed)
                    GradeBar(
                      card: card,
                      showIntervals: study.mode == StudyMode.review,
                      onGrade: study.grade,
                    )
                  else
                    Row(
                      spacing: 10,
                      children: [
                        if (card.hint.isNotEmpty && !state.showHint)
                          SizedBox(
                            height: 64,
                            child: OutlinedButton(
                              onPressed: study.hint,
                              child: const Text('Hint'),
                            ),
                          ),
                        Expanded(
                          child: SizedBox(
                            height: 64,
                            child: FilledButton(
                              onPressed: study.flip,
                              child: const Text('Show answer'),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}
