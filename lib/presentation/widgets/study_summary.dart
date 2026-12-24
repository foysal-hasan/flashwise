import 'package:flashwise/core/core.dart';

import '../../domain/flashcard.dart';
import '../cubits/study_cubit.dart';
import '../study_context.dart';
import 'card_stack.dart';
import 'card_tile.dart';
import 'style.dart';

/// End of a study session.
class StudySummary extends StatelessWidget {
  const StudySummary({
    super.key,
    required this.title,
    required this.state,
    required this.mode,
  });

  final String title;
  final StudyState state;
  final StudyMode mode;

  @override
  Widget build(BuildContext context) {
    final missed = context
        .watchAll<Flashcard>()
        .where((c) => state.missed.contains(c.id))
        .toList();
    final passed = state.total == 0
        ? 0.0
        : (state.total - missed.length) / state.total;
    final most = state.counts.values.fold(1, (a, b) => a > b ? a : b);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: CardStack(
              color: context.colors.primary,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Fmt.percent(passed),
                    style: context.text.headlineMedium?.copyWith(
                      color: const Color(0xFF26285E),
                    ),
                  ),
                  Text(
                    'first try',
                    style: context.text.labelMedium?.copyWith(
                      color: const Color(0xFF6B6D94),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Session complete',
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            mode == StudyMode.review
                ? '${state.total} cards, ${state.answered} answers. The next '
                      'reviews are planned.'
                : '${state.total} cards practised. The schedule did not change.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          AppCard(
            child: Column(
              spacing: 12,
              children: [
                for (final grade in Grade.values)
                  Row(
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text(
                          grade.label,
                          style: context.text.bodyMedium,
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: (state.counts[grade] ?? 0) / most,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(10),
                          color: gradeColor(grade),
                          backgroundColor: context.colors.outlineVariant,
                        ),
                      ),
                      SizedBox(
                        width: 34,
                        child: Text(
                          '${state.counts[grade] ?? 0}',
                          textAlign: TextAlign.end,
                          style: context.text.titleSmall,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (missed.isNotEmpty) ...[
            SectionHeader(
              'Missed cards',
              actionLabel: 'Practise again',
              onAction: () {
                context.pop<void>();
                context.startCram('Missed cards', missed);
              },
            ),
            Card(
              child: Column(
                children: [for (final card in missed) CardTile(card: card)],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: () => context.pop<void>(),
          child: const Text('Done'),
        ),
      ),
    );
  }
}
