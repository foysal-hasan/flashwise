import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/exam_plan.dart';
import '../../domain/review.dart';
import '../../domain/study_queue.dart';
import '../../domain/study_stats.dart';
import '../cubits/prefs_cubit.dart';
import '../study_context.dart';
import '../widgets/card_stack.dart';
import '../widgets/deck_tile.dart';
import '../widgets/exam_card.dart';
import '../widgets/inbox_button.dart';
import 'deck_form_page.dart';
import 'settings_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  String _greeting(DateTime now) => switch (now.hour) {
    < 5 => 'Good evening',
    < 12 => 'Good morning',
    < 18 => 'Good afternoon',
    _ => 'Good evening',
  };

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final name = context.watch<AccountCubit>().state.user?.name ?? '';
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Fmt.weekday(now),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Text('${_greeting(now)}, ${name.split(' ').first}'),
          ],
        ),
        actions: [
          const InboxButton(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const StudySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: CollectionView<Deck>(
        empty: EmptyState(
          icon: Icons.style_rounded,
          title: 'Make your first deck',
          message:
              'Add cards yourself, paste notes or copy one from the '
              'library.',
          actionLabel: 'New deck',
          onAction: () => context.push<void>(const DeckFormPage()),
        ),
        builder: (context, all) {
          final decks = all.where((d) => !d.archived).toList();
          final queues = {for (final d in decks) d: context.watchQueue(d)};
          final open = decks.where((d) => !queues[d]!.isEmpty).toList()
            ..sort((a, b) => queues[b]!.length.compareTo(queues[a]!.length));
          final exams =
              decks
                  .where(
                    (d) =>
                        d.examOn != null && calendarDays(now, d.examOn!) >= 0,
                  )
                  .toList()
                ..sort((a, b) => a.examOn!.compareTo(b.examOn!));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _Hero(
                queues: queues.values.toList(),
                onStart: () => context.startReview('Today', open),
              ),
              const SizedBox(height: 12),
              const _GoalRow(),
              if (exams.isNotEmpty) ...[
                const SectionHeader('Upcoming exams'),
                for (final deck in exams)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ExamCard(deck: deck),
                  ),
              ],
              SectionHeader(
                'Decks for today',
                actionLabel: 'All decks',
                onAction: () => AppShell.goTo(context, 1),
              ),
              if (open.isEmpty)
                Text(
                  'Every deck is done for today.',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              for (final deck in open)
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
}

class _Hero extends StatelessWidget {
  const _Hero({required this.queues, required this.onStart});

  final List<StudyQueue> queues;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF5457E5);
    final reviews = queues.fold(0, (sum, q) => sum + q.reviews.length);
    final fresh = queues.fold(0, (sum, q) => sum + q.fresh.length);
    final total = reviews + fresh;
    final soft = Colors.white.withValues(alpha: 0.86);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  total == 0 ? 'All done for today' : 'Ready to study',
                  style: context.text.titleLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  total == 0
                      ? 'Your next cards arrive tomorrow.'
                      : '$reviews to review\n$fresh new cards',
                  style: context.text.bodyLarge?.copyWith(
                    color: soft,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF3437B8),
                    disabledBackgroundColor: Colors.white24,
                    disabledForegroundColor: soft,
                  ),
                  onPressed: total == 0 ? null : onStart,
                  child: const Text('Start studying'),
                ),
              ],
            ),
          ),
          CardStack(
            color: color,
            width: 104,
            height: 132,
            child: total == 0
                ? const Icon(
                    Icons.check_rounded,
                    size: 52,
                    color: Color(0xFF12A594),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$total',
                        style: context.text.displaySmall?.copyWith(
                          color: const Color(0xFF26285E),
                        ),
                      ),
                      Text(
                        total == 1 ? 'card' : 'cards',
                        style: context.text.labelLarge?.copyWith(
                          color: const Color(0xFF6B6D94),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final stats = StudyStats(context.watchAll<ReviewLog>());
    final goal = context.watch<PrefsCubit>().state.dailyGoal;
    final done = stats.on(now);
    final forecastTomorrow = forecast(
      context.watchActiveCards,
      now,
      days: 2,
    ).last;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                spacing: 12,
                children: [
                  ProgressRing(
                    value: done / goal,
                    size: 50,
                    thickness: 6,
                    child: Text('$done', style: context.text.titleSmall),
                  ),
                  Expanded(
                    child: Text(
                      'of $goal answers',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => AppShell.goTo(context, 3),
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 34,
                    color: context.colors.tertiary,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${stats.streak(now)} days',
                          style: context.text.titleMedium,
                        ),
                        Text(
                          '$forecastTomorrow tomorrow',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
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
