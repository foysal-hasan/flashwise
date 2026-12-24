import 'package:flashwise/core/core.dart';

import '../../domain/exam_plan.dart';
import '../../domain/flashcard.dart';
import '../pages/card_page.dart';
import 'style.dart';

/// Next review in words.
String dueLabel(Flashcard card, DateTime now) {
  if (card.suspended) return 'Suspended';
  if (card.isNew) return 'New';
  final days = calendarDays(now, card.dueAt);
  if (days <= 0) return 'Due';
  return days < 14 ? '$days d' : '${(days / 7).round()} wk';
}

class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    required this.card,
    this.onTap,
    this.onLongPress,
    this.selected,
  });

  final Flashcard card;

  /// Defaults to opening the card.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Shows a selection mark when not null.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final color = card.suspended
        ? context.colors.onSurfaceVariant
        : card.isDue(now)
        ? context.colors.tertiary
        : stageColor(card.stage);
    return ListTile(
      selected: selected ?? false,
      selectedTileColor: context.colors.primary.withValues(alpha: 0.10),
      selectedColor: context.colors.onSurface,
      onTap: onTap ?? () => context.push<void>(CardPage(cardId: card.id)),
      onLongPress: onLongPress,
      leading: selected == null
          ? null
          : Icon(
              selected!
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected! ? context.colors.primary : null,
            ),
      title: Text(card.prompt, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(card.back, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (card.isLeech)
            Icon(
              Icons.bug_report_rounded,
              size: 18,
              color: gradeColor(Grade.again),
              semanticLabel: 'Leech',
            ),
          if (card.starred)
            const Icon(
              Icons.star_rounded,
              size: 18,
              color: Color(0xFFF0A020),
              semanticLabel: 'Starred',
            ),
          Pill(dueLabel(card, now), color: color),
        ],
      ),
    );
  }
}
