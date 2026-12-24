import 'package:flashwise/core/core.dart';

import '../../domain/study_stats.dart';

/// Answers per day over the last weeks, one column per week from Monday.
class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({super.key, required this.stats, this.weeks = 13});

  final StudyStats stats;
  final int weeks;

  Color _color(BuildContext context, int count) {
    if (count == 0) return context.colors.outlineVariant;
    final strength = (count / 18).clamp(0.25, 1.0);
    return context.colors.primary.withValues(alpha: strength);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().dateOnly;
    final monday = daysBefore(now, now.weekday - 1);
    final first = daysBefore(monday, (weeks - 1) * 7);
    final active = [
      for (var i = 0; i < weeks * 7; i++) stats.on(daysBefore(first, -i)),
    ].where((n) => n > 0).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$active active days in $weeks weeks',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 4,
          children: [
            for (var week = 0; week < weeks; week++)
              Expanded(
                child: Column(
                  spacing: 4,
                  children: [
                    for (var day = 0; day < 7; day++)
                      _cell(context, daysBefore(first, -(week * 7 + day)), now),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(Fmt.dayMonth(first), style: context.text.labelSmall),
            const Spacer(),
            Text('Less ', style: context.text.labelSmall),
            for (final count in const [0, 5, 9, 14, 18])
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: _color(context, count),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            Text(' More', style: context.text.labelSmall),
          ],
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, DateTime day, DateTime today) =>
      AspectRatio(
        aspectRatio: 1,
        child: day.isAfter(today)
            ? const SizedBox()
            : Tooltip(
                message: '${Fmt.dayMonth(day)}: ${stats.on(day)} answers',
                triggerMode: TooltipTriggerMode.tap,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _color(context, stats.on(day)),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
      );
}
