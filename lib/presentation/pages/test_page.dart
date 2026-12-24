import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/quiz.dart';
import '../../domain/review.dart';
import 'test_result_page.dart';

/// Asks each question once and records the score.
class TestPage extends StatefulWidget {
  const TestPage({super.key, required this.deck, required this.questions});

  final Deck deck;
  final List<QuizQuestion> questions;

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  final _written = TextEditingController();
  final _startedAt = DateTime.now();
  final Map<String, String> _answers = {};
  int _index = 0;
  String? _picked;

  QuizQuestion get _question => widget.questions[_index];
  bool get _isAnswered => _answers.containsKey(_question.card.id);
  bool get _isRight =>
      _isAnswered && _question.accepts(_answers[_question.card.id]!);

  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }

  String get _response =>
      _question.isWritten ? _written.text.trim() : _picked ?? '';

  void _submit([String? response]) {
    FocusScope.of(context).unfocus();
    setState(() => _answers[_question.card.id] = response ?? _response);
  }

  void _next() {
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _picked = null;
        _written.clear();
      });
      return;
    }
    final missed = [
      for (final q in widget.questions)
        if (!q.accepts(_answers[q.card.id]!)) q.card.id,
    ];
    final result = DrillResult(
      id: newId(),
      deckId: widget.deck.id,
      kind: DrillKind.test,
      at: DateTime.now(),
      correct: widget.questions.length - missed.length,
      total: widget.questions.length,
      seconds: DateTime.now().difference(_startedAt).inSeconds,
      missed: missed,
    );
    context.read<CollectionCubit<DrillResult>>().add(result);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TestResultPage(
          result: result,
          questions: widget.questions,
          answers: _answers,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Question ${_index + 1} of ${widget.questions.length}'),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(6),
        child: LinearProgressIndicator(
          value: _index / widget.questions.length,
          minHeight: 6,
          backgroundColor: context.colors.outlineVariant,
        ),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Text(
          _question.isWritten ? 'Write the answer' : 'Pick the answer',
          style: context.text.labelLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _question.card.prompt,
          style: context.text.headlineSmall?.copyWith(height: 1.3),
        ),
        const SizedBox(height: 28),
        if (_question.isWritten)
          TextField(
            controller: _written,
            readOnly: _isAnswered,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(hintText: 'Your answer'),
            onChanged: (_) => setState(() {}),
            onSubmitted: (value) {
              if (!_isAnswered && value.trim().isNotEmpty) _submit();
            },
          )
        else
          for (final option in _question.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Option(
                label: option,
                isPicked: _picked == option,
                isRight: _isAnswered ? _question.accepts(option) : null,
                onTap: _isAnswered
                    ? null
                    : () {
                        _picked = option;
                        _submit(option);
                      },
              ),
            ),
        if (_isAnswered) ...[
          const SizedBox(height: 12),
          _Verdict(isRight: _isRight, answer: _question.card.solution),
        ],
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: _question.isWritten && !_isAnswered
          ? Row(
              spacing: 10,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _submit(''),
                    child: const Text('I do not know'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: _response.isEmpty ? null : _submit,
                    child: const Text('Check'),
                  ),
                ),
              ],
            )
          : FilledButton(
              onPressed: _isAnswered ? _next : null,
              child: Text(
                _index == widget.questions.length - 1
                    ? 'See result'
                    : 'Next question',
              ),
            ),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.isPicked,
    required this.isRight,
    required this.onTap,
  });

  final String label;
  final bool isPicked;

  /// Null until the question is answered.
  final bool? isRight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tone = isRight ?? false
        ? const Color(0xFF12A594)
        : isPicked && isRight != null
        ? context.colors.error
        : null;
    return AppCard(
      onTap: onTap,
      color: tone == null
          ? null
          : Color.alphaBlend(
              tone.withValues(alpha: 0.14),
              context.colors.surfaceContainerLow,
            ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.text.titleMedium)),
          if (tone != null)
            Icon(
              isRight! ? Icons.check_circle_rounded : Icons.cancel_rounded,
              color: tone,
            ),
        ],
      ),
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict({required this.isRight, required this.answer});

  final bool isRight;
  final String answer;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: isRight ? 'Right. ' : 'Not quite. ',
      style: context.text.titleMedium?.copyWith(
        color: isRight ? const Color(0xFF0E8577) : context.colors.error,
      ),
      children: [
        TextSpan(
          text: answer,
          style: TextStyle(color: context.colors.onSurface),
        ),
      ],
    ),
  );
}
