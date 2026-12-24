import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../widgets/card_stack.dart';
import '../widgets/style.dart';

/// Creates or edits a deck, including its exam date.
class DeckFormPage extends StatefulWidget {
  const DeckFormPage({super.key, this.deck});

  final Deck? deck;

  @override
  State<DeckFormPage> createState() => _DeckFormPageState();
}

class _DeckFormPageState extends State<DeckFormPage> {
  static const _colors = [
    0xFF6366F1,
    0xFFE5484D,
    0xFFD97706,
    0xFF65A30D,
    0xFF12A594,
    0xFF0284C7,
    0xFF8E4EC6,
    0xFFDB2777,
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.deck?.name);
  late final _about = TextEditingController(text: widget.deck?.description);
  late String _subject = widget.deck?.subject ?? subjects.first;
  late int _color = widget.deck?.color ?? _colors.first;
  late DateTime? _exam = widget.deck?.examOn;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _pickExam() async {
    final now = DateTime.now();
    final current = _exam;
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      initialDate: current != null && current.isAfter(now)
          ? current
          : DateTime(now.year, now.month, now.day + 14),
      helpText: 'Exam date',
    );
    if (picked != null && mounted) setState(() => _exam = picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final decks = context.read<CollectionCubit<Deck>>();
    final base =
        widget.deck ??
        Deck(
          id: newId(),
          name: '',
          subject: _subject,
          color: _color,
          createdAt: DateTime.now(),
        );
    final deck = base.copyWith(
      name: _name.text.trim(),
      description: _about.text.trim(),
      subject: _subject,
      color: _color,
      examOn: () => _exam,
    );
    widget.deck == null ? decks.add(deck) : decks.update(deck);
    context
      ..pop<void>()
      ..toast(widget.deck == null ? 'Deck created' : 'Deck saved');
  }

  String? _validateName(String? value) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Required';
    final taken = context.read<CollectionCubit<Deck>>().items.any(
      (d) => d.id != widget.deck?.id && d.name.toLowerCase() == name,
    );
    return taken ? 'You already have a deck with this name' : null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.deck == null ? 'New deck' : 'Edit deck')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: DeckCover(
              color: Color(_color),
              icon: subjectIcon(_subject),
              size: 112,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            validator: _validateName,
            decoration: const InputDecoration(labelText: 'Deck name'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _about,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _subject,
            decoration: const InputDecoration(labelText: 'Subject'),
            items: [
              for (final s in subjects)
                DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (s) => setState(() => _subject = s ?? _subject),
          ),
          const SectionHeader('Colour'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, color) in _colors.indexed)
                IconButton.filled(
                  tooltip: 'Colour ${i + 1}',
                  style: IconButton.styleFrom(backgroundColor: Color(color)),
                  onPressed: () => setState(() => _color = color),
                  icon: Icon(
                    Icons.check_rounded,
                    color: color == _color ? Colors.white : Colors.transparent,
                  ),
                ),
            ],
          ),
          const SectionHeader('Exam'),
          Card(
            child: ListTile(
              onTap: _pickExam,
              leading: const Icon(Icons.event_rounded),
              title: Text(_exam == null ? 'No exam date' : Fmt.date(_exam!)),
              subtitle: const Text('Spreads new cards over the days left'),
              trailing: _exam == null
                  ? const Icon(Icons.chevron_right_rounded)
                  : IconButton(
                      tooltip: 'Remove exam date',
                      onPressed: () => setState(() => _exam = null),
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: FilledButton(
        onPressed: _save,
        child: Text(widget.deck == null ? 'Create deck' : 'Save changes'),
      ),
    ),
  );
}
