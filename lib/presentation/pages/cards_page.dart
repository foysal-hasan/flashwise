import 'package:flashwise/core/core.dart';

import '../../domain/card_query.dart';
import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../cubits/deck_actions.dart';
import '../study_context.dart';
import '../widgets/card_tile.dart';
import '../widgets/style.dart';

/// Searches every card and edits several at once.
class CardsPage extends StatefulWidget {
  const CardsPage({super.key});

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  final _search = TextEditingController();
  final Set<String> _selected = {};
  CardQuery _query = const CardQuery();

  bool get _isSelecting => _selected.isNotEmpty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggle(String id) => setState(
    () => _selected.contains(id) ? _selected.remove(id) : _selected.add(id),
  );

  void _clearFilters() {
    _search.clear();
    setState(() => _query = CardQuery(sort: _query.sort));
  }

  void _apply(Flashcard Function(Flashcard card) change, String done) {
    final ids = {..._selected};
    DeckActions.of(context).changeCards(ids, change);
    setState(_selected.clear);
    context.toast('$done ${ids.length}');
  }

  void _delete() {
    final ids = {..._selected};
    final undo = DeckActions.of(context).deleteCards(ids);
    setState(_selected.clear);
    showUndo(context, '${ids.length} deleted', () async => (await undo)());
  }

  Future<void> _move() async {
    final decks = context.readAll<Deck>();
    final target = await context.sheet<Deck>(
      (_) => _DeckPicker(title: 'Move to', decks: decks),
    );
    if (target != null && mounted) {
      _apply((c) => c.copyWith(deckId: target.id), 'Cards moved:');
    }
  }

  Future<void> _pickDeck() async {
    final picked = await context.sheet<Deck>(
      (_) =>
          _DeckPicker(title: 'Show one deck', decks: context.readAll<Deck>()),
    );
    if (picked != null && mounted) {
      setState(() => _query = _query.copyWith(deckId: () => picked.id));
    }
  }

  AppBar _selectionBar(List<Flashcard> found) => AppBar(
    leading: IconButton(
      tooltip: 'Clear selection',
      onPressed: () => setState(_selected.clear),
      icon: const Icon(Icons.close_rounded),
    ),
    titleSpacing: 0,
    title: Text('${_selected.length}'),
    actions: [
      IconButton(
        tooltip: 'Select all',
        onPressed: () =>
            setState(() => _selected.addAll([for (final c in found) c.id])),
        icon: const Icon(Icons.select_all_rounded),
      ),
      IconButton(
        tooltip: 'Star selected',
        onPressed: () => _apply((c) => c.copyWith(starred: true), 'Starred'),
        icon: const Icon(Icons.star_outline_rounded),
      ),
      IconButton(
        tooltip: 'Suspend or resume selected',
        onPressed: () =>
            _apply((c) => c.copyWith(suspended: !c.suspended), 'Changed'),
        icon: const Icon(Icons.pause_circle_outline_rounded),
      ),
      IconButton(
        tooltip: 'Move selected',
        onPressed: _move,
        icon: const Icon(Icons.drive_file_move_outline),
      ),
      IconButton(
        tooltip: 'Delete selected',
        onPressed: _delete,
        icon: const Icon(Icons.delete_outline_rounded),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final cards = context.watchAll<Flashcard>();
    final found = _query.apply(cards, DateTime.now());
    final deck = _query.deckId == null
        ? null
        : context.watch<CollectionCubit<Deck>>().byId(_query.deckId!);
    return Scaffold(
      appBar: _isSelecting
          ? _selectionBar(found)
          : AppBar(
              title: const Text('Cards'),
              actions: [
                IconButton(
                  tooltip: 'Filter by deck',
                  onPressed: _pickDeck,
                  icon: const Icon(Icons.filter_list_rounded),
                ),
                PopupMenuButton<CardSort>(
                  tooltip: 'Sort cards',
                  icon: const Icon(Icons.sort_rounded),
                  initialValue: _query.sort,
                  onSelected: (sort) =>
                      setState(() => _query = _query.copyWith(sort: sort)),
                  itemBuilder: (_) => [
                    for (final sort in CardSort.values)
                      PopupMenuItem(value: sort, child: Text(sort.label)),
                  ],
                ),
              ],
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SearchField(
              controller: _search,
              hint: 'Search ${cards.length} cards',
              onChanged: (text) =>
                  setState(() => _query = _query.copyWith(text: text)),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: ChoiceChips<CardFilter>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              values: CardFilter.values,
              selected: _query.filter,
              labelOf: (f) => f.label,
              onSelected: (filter) =>
                  setState(() => _query = _query.copyWith(filter: filter)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    found.length == 1 ? '1 card' : '${found.length} cards',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (deck != null)
                  InputChip(
                    label: Text(deck.name),
                    onDeleted: () => setState(
                      () => _query = _query.copyWith(deckId: () => null),
                    ),
                  )
                else
                  Text(
                    'Hold to select',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: found.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No cards here',
                    actionLabel: _query.isActive ? 'Clear filters' : null,
                    onAction: _clearFilters,
                  )
                : Material(
                    color: context.colors.surfaceContainerLow,
                    child: ListView.separated(
                      itemCount: found.length,
                      separatorBuilder: (_, _) =>
                          const Divider(indent: 16, endIndent: 16),
                      itemBuilder: (context, i) => CardTile(
                        card: found[i],
                        selected: _isSelecting
                            ? _selected.contains(found[i].id)
                            : null,
                        onTap: _isSelecting ? () => _toggle(found[i].id) : null,
                        onLongPress: () => _toggle(found[i].id),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DeckPicker extends StatelessWidget {
  const _DeckPicker({required this.title, required this.decks});

  final String title;
  final List<Deck> decks;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final deck in decks)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: Color(deck.color),
            child: Icon(subjectIcon(deck.subject), color: Colors.white),
          ),
          title: Text(deck.name),
          onTap: () => context.pop(deck),
        ),
    ],
  );
}
