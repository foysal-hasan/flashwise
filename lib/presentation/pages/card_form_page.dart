import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../widgets/style.dart';

/// Creates or edits a card. New cards can be added one after another.
class CardFormPage extends StatefulWidget {
  const CardFormPage({super.key, required this.deckId, this.card});

  final String deckId;
  final Flashcard? card;

  @override
  State<CardFormPage> createState() => _CardFormPageState();
}

class _CardFormPageState extends State<CardFormPage> {
  final _form = GlobalKey<FormState>();
  final _focus = FocusNode();
  late final _front = TextEditingController(text: widget.card?.front);
  late final _back = TextEditingController(text: widget.card?.back);
  late final _hint = TextEditingController(text: widget.card?.hint);
  late CardKind _kind = widget.card?.kind ?? CardKind.basic;
  bool _addReverse = false;

  bool get _isCloze => _kind == CardKind.cloze;

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    _hint.dispose();
    _focus.dispose();
    super.dispose();
  }

  String? _validateFront(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required';
    if (_isCloze && Flashcard.blankOf(text) == null) {
      return 'Mark exactly one word with {{ }}';
    }
    final isTaken = context.read<CollectionCubit<Flashcard>>().items.any(
      (c) =>
          c.deckId == widget.deckId &&
          c.id != widget.card?.id &&
          c.front.toLowerCase() == text.toLowerCase(),
    );
    return isTaken ? 'This deck already has that card' : null;
  }

  /// Wraps the selected words in cloze braces.
  void _hideSelection() {
    final selection = _front.selection;
    if (!selection.isValid || selection.isCollapsed) {
      context.toast('Select the words to hide first.');
      return;
    }
    final text = _front.text.replaceAll(RegExp(r'\{\{|\}\}'), '');
    final word = selection.textInside(_front.text);
    setState(() => _front.text = text.replaceFirst(word, '{{$word}}'));
  }

  Flashcard _build() {
    final base =
        widget.card ??
        Flashcard(
          id: newId(),
          deckId: widget.deckId,
          front: '',
          back: '',
          dueAt: DateTime.now(),
        );
    final front = _front.text.trim();
    return base.copyWith(
      kind: _kind,
      front: front,
      back: _isCloze ? Flashcard.blankOf(front) : _back.text.trim(),
      hint: _hint.text.trim(),
    );
  }

  void _save({bool another = false}) {
    if (!_form.currentState!.validate()) return;
    final cards = context.read<CollectionCubit<Flashcard>>();
    final card = _build();
    if (widget.card != null) {
      cards.update(card);
      context
        ..pop<void>()
        ..toast('Card saved');
      return;
    }
    cards.add(card);
    if (_addReverse && !_isCloze) {
      cards.add(
        Flashcard(
          id: newId(),
          deckId: widget.deckId,
          front: card.back,
          back: card.front,
          hint: card.hint,
          dueAt: DateTime.now(),
        ),
      );
    }
    context.toast('Card added');
    if (!another) return context.pop<void>();
    setState(() {
      _front.clear();
      _back.clear();
      _hint.clear();
    });
    _form.currentState!.reset();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final deck = context.read<CollectionCubit<Deck>>().byId(widget.deckId);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.card == null ? 'New card' : 'Edit card'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            if (deck != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Pill(
                  deck.name,
                  icon: subjectIcon(deck.subject),
                  color: Color(deck.color),
                ),
              ),
            const SizedBox(height: 14),
            SegmentedButton<CardKind>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: CardKind.basic, label: Text('Q and A')),
                ButtonSegment(
                  value: CardKind.cloze,
                  label: Text('Fill the blank'),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (kinds) =>
                  setState(() => _kind = kinds.first),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _front,
              focusNode: _focus,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              validator: _validateFront,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _isCloze ? 'Sentence' : 'Question',
                hintText: _isCloze ? 'Water boils at {{100}} °C.' : null,
              ),
            ),
            const SizedBox(height: 12),
            if (_isCloze)
              OutlinedButton.icon(
                onPressed: _hideSelection,
                icon: const Icon(Icons.visibility_off_outlined, size: 18),
                label: const Text('Hide selected words'),
              )
            else
              TextFormField(
                controller: _back,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                validator: Validators.required,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Answer'),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _hint,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Hint (optional)'),
            ),
            if (widget.card == null && !_isCloze) ...[
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  title: const Text('Also add the reverse'),
                  subtitle: const Text('A second card asks from the answer'),
                  value: _addReverse,
                  onChanged: (v) => setState(() => _addReverse = v),
                ),
              ),
            ],
            const SectionHeader('Preview'),
            _Preview(card: _build(), color: Color(deck?.color ?? 0xFF6366F1)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Row(
          spacing: 10,
          children: [
            if (widget.card == null)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _save(another: true),
                  child: const Text('Add another'),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: _save,
                child: Text(widget.card == null ? 'Add card' : 'Save changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.card, required this.color});

  final Flashcard card;
  final Color color;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final (text, fill, ink) in [
          (
            card.prompt,
            context.colors.surfaceContainerLow,
            context.colors.onSurface,
          ),
          (card.back, color, Colors.white),
        ])
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 110),
              padding: const EdgeInsets.all(14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.colors.outlineVariant),
              ),
              child: Text(
                text.isEmpty ? '...' : text,
                textAlign: TextAlign.center,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall?.copyWith(color: ink),
              ),
            ),
          ),
      ],
    ),
  );
}
