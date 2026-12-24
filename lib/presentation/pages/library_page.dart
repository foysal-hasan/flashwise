import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../cubits/deck_actions.dart';
import '../study_context.dart';
import '../widgets/card_stack.dart';
import '../widgets/style.dart';
import 'deck_page.dart';

/// Ready-made decks to copy.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Deck library')),
    body: CollectionView<LibraryDeck>(
      builder: (context, all) {
        final needle = _query.trim().toLowerCase();
        final found = all.where(
          (d) => '${d.name} ${d.subject} ${d.author}'.toLowerCase().contains(
            needle,
          ),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            SearchField(
              hint: 'Search by topic or author',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 14),
            if (found.isEmpty)
              const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing matches',
                message: 'Try a subject such as science or arts.',
              ),
            for (final deck in found)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.push<void>(LibraryDeckPage(deck: deck)),
                  child: Row(
                    spacing: 14,
                    children: [
                      DeckCover(
                        color: Color(deck.color),
                        icon: subjectIcon(deck.subject),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(deck.name, style: context.text.titleMedium),
                            Text(
                              '${deck.cards.length} cards by ${deck.author}',
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// Preview of a library deck with a copy action.
class LibraryDeckPage extends StatelessWidget {
  const LibraryDeckPage({super.key, required this.deck});

  final LibraryDeck deck;

  Future<void> _copy(BuildContext context) async {
    final copy = await DeckActions.of(context).copy(deck);
    if (!context.mounted) return;
    context.toast('${deck.name} added to your decks');
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => DeckPage(deckId: copy.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final owned = context
        .watchAll<Deck>()
        .where((d) => d.name == deck.name)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            spacing: 18,
            children: [
              DeckCover(
                color: Color(deck.color),
                icon: subjectIcon(deck.subject),
                size: 96,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(deck.name, style: context.text.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      'By ${deck.author}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(deck.description, style: context.text.bodyLarge),
          SectionHeader('${deck.cards.length} cards'),
          Card(
            child: Column(
              children: [
                for (final (front, back) in deck.cards)
                  ListTile(
                    dense: true,
                    title: Text(front, style: context.text.titleSmall),
                    subtitle: Text(back),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: owned == null
            ? FilledButton(
                onPressed: () => _copy(context),
                child: const Text('Add to my decks'),
              )
            : OutlinedButton(
                onPressed: () => context.push<void>(DeckPage(deckId: owned.id)),
                child: const Text('Open my copy'),
              ),
      ),
    );
  }
}
