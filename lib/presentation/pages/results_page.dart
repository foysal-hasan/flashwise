import 'package:flashwise/core/core.dart';

import '../../domain/flashcard.dart';
import '../../domain/review.dart';
import '../study_context.dart';

/// Tests and match games of one deck.
class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key, required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context) {
    final results =
        context
            .watchAll<DrillResult>()
            .where((r) => r.deckId == deckId)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final tests = results.where((r) => r.kind == DrillKind.test).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          if (tests.length > 1) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Test scores', style: context.text.titleMedium),
                  const SizedBox(height: 14),
                  BarChart(
                    height: 130,
                    format: (v) => '${v.round()}%',
                    points: [
                      for (final test in tests.take(6).toList().reversed)
                        ChartPoint(Fmt.dayMonth(test.at), test.score * 100),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Card(
            child: Column(
              children: [
                for (final result in results)
                  ListTile(
                    onTap: result.missed.isEmpty
                        ? null
                        : () => context.startCram('Missed cards', [
                            for (final c in context.readAll<Flashcard>())
                              if (result.missed.contains(c.id)) c,
                          ]),
                    leading: Icon(
                      result.kind == DrillKind.test
                          ? Icons.checklist_rounded
                          : Icons.extension_rounded,
                      color: context.colors.primary,
                    ),
                    title: Text(
                      result.kind == DrillKind.test
                          ? '${result.correct} of ${result.total} right'
                          : '${result.total} pairs in ${result.seconds} s',
                    ),
                    subtitle: Text(
                      '${result.kind.label}, ${Fmt.weekday(result.at)}',
                    ),
                    trailing: result.missed.isEmpty
                        ? null
                        : const Pill('Practise missed'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
