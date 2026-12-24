import 'package:flashwise/core/core.dart';

import '../../domain/flashcard.dart';
import '../cubits/prefs_cubit.dart';
import 'style.dart';

/// Four answers with the interval each one leads to.
class GradeBar extends StatelessWidget {
  const GradeBar({
    super.key,
    required this.card,
    required this.showIntervals,
    required this.onGrade,
  });

  final Flashcard card;
  final bool showIntervals;
  final ValueChanged<Grade> onGrade;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>().state;
    return Row(
      spacing: 8,
      children: [
        for (final grade in Grade.values)
          Expanded(
            child: _GradeButton(
              grade: grade,
              caption: showIntervals && prefs.showIntervals
                  ? _caption(grade, prefs.maxInterval)
                  : null,
              onTap: () => onGrade(grade),
            ),
          ),
      ],
    );
  }

  String _caption(Grade grade, int maxInterval) {
    final days = card.nextInterval(grade, maxInterval: maxInterval);
    return days == 0
        ? 'soon'
        : days < 30
        ? '$days d'
        : '${(days / 30).round()} mo';
  }
}

class _GradeButton extends StatelessWidget {
  const _GradeButton({
    required this.grade,
    required this.caption,
    required this.onTap,
  });

  final Grade grade;
  final String? caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = gradeColor(grade);
    return Material(
      color: tone.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(grade.label, style: context.text.titleSmall),
              if (caption != null)
                Text(caption!, style: context.text.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
