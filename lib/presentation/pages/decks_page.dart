import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../study_context.dart';
import '../widgets/deck_tile.dart';
import '../widgets/inbox_button.dart';
import 'deck_form_page.dart';
import 'library_page.dart';

enum _DeckSort {
  recent('Newest first'),
  name('Name'),
  due('Most cards today');

  const _DeckSort(this.label);

  final String label;
}

class DecksPage extends StatefulWidget {
  const DecksPage({super.key});

  @override
  State<DecksPage> createState() => _DecksPageState();
}

class _DecksPageState extends State<DecksPage> {
  static const _all = 'All';
  static const _archived = 'Archived';

  final _search = TextEditingController();
  String _group = _all;
  _DeckSort _sort = _DeckSort.due;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _group = _all);
  }

  List<Deck> _visible(BuildContext context, List<Deck> decks) {
    final needle = _search.text.trim().toLowerCase();
    final found = decks
        .where((d) => d.archived == (_group == _archived))
        .where(
          (d) => _group == _all || _group == _archived || d.subject == _group,
        )
        .where(
          (d) => '${d.name} ${d.description}'.toLowerCase().contains(needle),
        )
        .toList();
    switch (_sort) {
      case _DeckSort.recent:
        found.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _DeckSort.name:
        found.sort((a, b) => a.name.compareTo(b.name));
      case _DeckSort.due:
        final counts = {for (final d in found) d: context.watchQueue(d).length};
        found.sort((a, b) => counts[b]!.compareTo(counts[a]!));
    }
    return found;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Decks'),
      actions: [
        PopupMenuButton<_DeckSort>(
          tooltip: 'Sort decks',
          icon: const Icon(Icons.sort_rounded),
          initialValue: _sort,
          onSelected: (sort) => setState(() => _sort = sort),
          itemBuilder: (_) => [
            for (final sort in _DeckSort.values)
              PopupMenuItem(value: sort, child: Text(sort.label)),
          ],
        ),
        const InboxButton(),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: null,
      onPressed: () => context.push<void>(const DeckFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New deck'),
    ),
    body: CollectionView<Deck>(
      builder: (context, decks) {
        final groups = [
          _all,
          for (final s in subjects)
            if (decks.any((d) => d.subject == s && !d.archived)) s,
          if (decks.any((d) => d.archived)) _archived,
        ];
        final visible = _visible(context, decks);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            SearchField(
              controller: _search,
              hint: 'Search decks',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            ChoiceChips<String>(
              values: groups,
              selected: _group,
              onSelected: (group) => setState(() => _group = group),
            ),
            const SizedBox(height: 14),
            const _LibraryBanner(),
            const SizedBox(height: 14),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No decks found',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final deck in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DeckTile(deck: deck),
              ),
          ],
        );
      },
    ),
  );
}

class _LibraryBanner extends StatelessWidget {
  const _LibraryBanner();

  @override
  Widget build(BuildContext context) => AppCard(
    color: Color.alphaBlend(
      context.colors.tertiary.withValues(alpha: 0.14),
      context.colors.surfaceContainerLow,
    ),
    padding: const EdgeInsets.all(14),
    onTap: () => context.push<void>(const LibraryPage()),
    child: Row(
      spacing: 12,
      children: [
        Icon(Icons.local_library_rounded, color: context.colors.tertiary),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Deck library', style: context.text.titleSmall),
              Text(
                'Copy a ready-made deck and start today',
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
  );
}
