import 'package:flashwise/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/card_import.dart';
import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../cubits/deck_actions.dart';

/// Turns pasted notes into cards.
class ImportPage extends StatefulWidget {
  const ImportPage({super.key, required this.deck});

  final Deck deck;

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text;
    if (text == null || text.isEmpty) {
      context.toast('The clipboard has no text.');
    } else {
      setState(() => _text.text = text);
    }
  }

  void _import(ImportPreview preview) {
    DeckActions.of(context).addPairs(widget.deck.id, preview.pairs);
    context
      ..pop<void>()
      ..toast('${preview.pairs.length} cards added to ${widget.deck.name}');
  }

  @override
  Widget build(BuildContext context) {
    final existing = context.read<CollectionCubit<Flashcard>>().items.where(
      (c) => c.deckId == widget.deck.id,
    );
    final preview = parseCards(_text.text, existing);
    final count = preview.pairs.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import cards'),
        actions: [TextButton(onPressed: _paste, child: const Text('Paste'))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'One card per line. Put a tab, =, ; or a spaced dash between the '
            'question and the answer.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _text,
            minLines: 6,
            maxLines: 10,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Capital of Peru = Lima\nCapital of Chile = Santiago',
            ),
          ),
          if (preview.duplicates > 0 || preview.invalidLines.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (preview.duplicates > 0)
                  Pill(
                    '${preview.duplicates} already in this deck',
                    icon: Icons.content_copy_rounded,
                  ),
                if (preview.invalidLines.isNotEmpty)
                  Pill(
                    'No answer found: line ${preview.invalidLines.take(5).join(', ')}',
                    icon: Icons.error_outline_rounded,
                    color: context.colors.error,
                  ),
              ],
            ),
          ],
          if (count > 0) ...[
            SectionHeader('$count ${count == 1 ? 'card' : 'cards'} found'),
            Card(
              child: Column(
                children: [
                  for (final (front, back) in preview.pairs.take(30))
                    ListTile(
                      dense: true,
                      title: Text(front),
                      subtitle: Text(back),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: count == 0 ? null : () => _import(preview),
          child: Text(count == 0 ? 'Import' : 'Import $count cards'),
        ),
      ),
    );
  }
}
