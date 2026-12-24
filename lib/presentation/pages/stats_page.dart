import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../../domain/review.dart';
import '../../domain/study_stats.dart';
import '../study_context.dart';
import '../widgets/heatmap.dart';
import '../widgets/style.dart';
import 'deck_page.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final stats = StudyStats(context.watchAll<ReviewLog>());
    final cards = context.watchActiveCards;
    final retention = stats.retention(now);
    final upcoming = forecast(cards, now);
    final hour = stats.bestHour();
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: stats.log.isEmpty
          ? const EmptyState(
              icon: Icons.insights_rounded,
              title: 'No answers yet',
              message: 'Study a few cards and your progress shows up here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: StatTile(
                        label: 'Recall',
                        value: retention == null ? '-' : Fmt.percent(retention),
                        icon: Icons.psychology_rounded,
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Day streak',
                        value: '${stats.streak(now)}',
                        icon: Icons.local_fire_department_rounded,
                        color: context.colors.tertiary,
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: 'Answers',
                        value: Fmt.compact(stats.log.length),
                        icon: Icons.touch_app_rounded,
                        color: stageColor(CardStage.mature),
                      ),
                    ),
                  ],
                ),
                const SectionHeader('Activity'),
                AppCard(child: ActivityHeatmap(stats: stats)),
                const SectionHeader('Coming up'),
                AppCard(
                  child: BarChart(
                    height: 140,
                    highlight: 0,
                    format: (v) => '${v.round()}',
                    points: [
                      for (final (i, count) in upcoming.indexed)
                        ChartPoint(
                          i == 0
                              ? 'Today'
                              : Fmt.pattern('E', daysBefore(now, -i)),
                          count.toDouble(),
                        ),
                    ],
                  ),
                ),
                const SectionHeader('Answers, last 30 days'),
                _Grades(grades: stats.grades(now)),
                if (hour != null) ...[
                  const SizedBox(height: 12),
                  AppCard(
                    child: Row(
                      spacing: 12,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          color: context.colors.primary,
                        ),
                        Expanded(
                          child: Text(
                            'You remember best around $hour:00.',
                            style: context.text.titleSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SectionHeader('Mature cards by deck'),
                _DeckProgress(cards: cards),
              ],
            ),
    );
  }
}

class _Grades extends StatelessWidget {
  const _Grades({required this.grades});

  final Map<Grade, int> grades;

  @override
  Widget build(BuildContext context) {
    final total = grades.values.fold(0, (a, b) => a + b);
    return AppCard(
      child: Row(
        spacing: 22,
        children: [
          DonutChart(
            size: 116,
            thickness: 16,
            points: [
              for (final MapEntry(:key, :value) in grades.entries)
                ChartPoint(key.label, value.toDouble(), color: gradeColor(key)),
            ],
            center: Text('$total', style: context.text.titleLarge),
          ),
          Expanded(
            child: Column(
              spacing: 8,
              children: [
                for (final MapEntry(:key, :value) in grades.entries)
                  Row(
                    spacing: 8,
                    children: [
                      CircleAvatar(radius: 5, backgroundColor: gradeColor(key)),
                      Expanded(child: Text(key.label)),
                      Text(
                        total == 0 ? '0%' : Fmt.percent(value / total),
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckProgress extends StatelessWidget {
  const _DeckProgress({required this.cards});

  final List<Flashcard> cards;

  @override
  Widget build(BuildContext context) {
    double mature(Deck deck) {
      final own = cards.where((c) => c.deckId == deck.id);
      return own.isEmpty
          ? 0
          : own.where((c) => c.stage == CardStage.mature).length / own.length;
    }

    final decks = context.watchAll<Deck>().where((d) => !d.archived).toList()
      ..sort((a, b) => mature(b).compareTo(mature(a)));
    return Card(
      child: Column(
        children: [
          for (final deck in decks)
            InkWell(
              onTap: () => context.push<void>(DeckPage(deckId: deck.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  spacing: 8,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            deck.name,
                            style: context.text.titleSmall,
                          ),
                        ),
                        Text(
                          Fmt.percent(mature(deck)),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                    LinearProgressIndicator(
                      value: mature(deck),
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(7),
                      color: Color(deck.color),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
