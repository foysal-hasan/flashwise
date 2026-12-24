import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';

/// Changes that touch both decks and cards.
class DeckActions {
  const DeckActions({required this.decks, required this.cards});

  factory DeckActions.of(BuildContext context) => DeckActions(
    decks: context.read<CollectionCubit<Deck>>(),
    cards: context.read<CollectionCubit<Flashcard>>(),
  );

  final CollectionCubit<Deck> decks;
  final CollectionCubit<Flashcard> cards;

  List<Flashcard> cardsOf(String deckId) =>
      cards.items.where((c) => c.deckId == deckId).toList();

  /// Deletes a deck with its cards and returns a function that restores both.
  Future<Future<void> Function()> delete(Deck deck) async {
    final owned = cardsOf(deck.id);
    if (!await decks.remove(deck.id)) return () async {};
    for (final card in owned) {
      await cards.remove(card.id);
    }
    return () async {
      if (await decks.add(deck)) await _addAll(owned);
    };
  }

  /// Creates a deck from a library deck and returns it.
  Future<Deck> copy(LibraryDeck source) async {
    final now = DateTime.now();
    final deck = Deck(
      id: newId(),
      name: source.name,
      subject: source.subject,
      description: 'By ${source.author}. ${source.description}',
      color: source.color,
      createdAt: now,
    );
    if (await decks.add(deck)) await addPairs(deck.id, source.cards);
    return deck;
  }

  Future<void> addPairs(String deckId, List<(String, String)> pairs) =>
      _addAll([
        for (final (front, back) in pairs)
          Flashcard(
            id: newId(),
            deckId: deckId,
            front: front,
            back: back,
            dueAt: DateTime.now(),
          ),
      ]);

  /// [CollectionCubit.add] inserts at the front, so the last goes first.
  Future<void> _addAll(List<Flashcard> items) async {
    for (final card in items.reversed) {
      await cards.add(card);
    }
  }

  /// Applies [change] to every card in [ids].
  Future<void> changeCards(
    Set<String> ids,
    Flashcard Function(Flashcard card) change,
  ) async {
    for (final card in cards.items.where((c) => ids.contains(c.id)).toList()) {
      await cards.update(change(card));
    }
  }

  /// Deletes cards and returns a function that restores them.
  Future<Future<void> Function()> deleteCards(Set<String> ids) async {
    final removed = cards.items.where((c) => ids.contains(c.id)).toList();
    for (final card in removed) {
      await cards.remove(card.id);
    }
    return () => _addAll(removed);
  }
}

/// Snack bar with an undo action.
void showUndo(
  BuildContext context,
  String message,
  Future<void> Function() undo,
) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 5),
      persist: false,
      action: SnackBarAction(label: 'Undo', onPressed: undo),
    ),
  );
