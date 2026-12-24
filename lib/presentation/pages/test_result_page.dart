import 'package:flashwise/core/core.dart';

import '../../domain/quiz.dart';
import '../../domain/review.dart';
import '../study_context.dart';
import 'card_page.dart';

class TestResultPage extends StatelessWidget {
  const TestResultPage({
    super.key,
    required this.result,
    required this.questions,
    required this.answers,
  });

  final DrillResult result;
  final List<QuizQuestion> questions;

  /// Card id to given answer.
  final Map<String, String> answers;

  @override
  Widget build(BuildContext context) {
    final missed = [
      for (final q in questions)
        if (result.missed.contains(q.card.id)) q.card,
    ];
    final tone = result.score >= 0.8
        ? const Color(0xFF12A594)
        : result.score >= 0.5
        ? const Color(0xFFF0A020)
        : context.colors.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Test result')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            spacing: 20,
            children: [
              ProgressRing(
                value: result.score,
                size: 124,
                thickness: 13,
                color: tone,
                child: Text(
                  Fmt.percent(result.score),
                  style: context.text.headlineSmall,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${result.correct} of ${result.total} right',
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'in ${Fmt.clock(Duration(seconds: result.seconds))}',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SectionHeader('Your answers'),
          Card(
            child: Column(
              children: [
                for (final question in questions)
                  _AnswerRow(
                    question: question,
                    given: answers[question.card.id] ?? '',
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Row(
          spacing: 10,
          children: [
            if (missed.isNotEmpty)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.startCram('Missed cards', missed),
                  child: const Text('Practise missed'),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.pop<void>(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({required this.question, required this.given});

  final QuizQuestion question;
  final String given;

  @override
  Widget build(BuildContext context) {
    final isRight = question.accepts(given);
    return ListTile(
      onTap: () => context.push<void>(CardPage(cardId: question.card.id)),
      leading: Icon(
        isRight ? Icons.check_circle_rounded : Icons.cancel_rounded,
        color: isRight ? const Color(0xFF12A594) : context.colors.error,
      ),
      title: Text(question.card.prompt),
      subtitle: Text(
        isRight
            ? question.card.back
            : given.isEmpty
            ? 'No answer. It is ${question.card.back}.'
            : 'You said $given. It is ${question.card.back}.',
      ),
    );
  }
}
