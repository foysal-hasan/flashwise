import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/notice.dart';
import '../cubits/prefs_cubit.dart';
import '../study_context.dart';
import 'card_page.dart';
import 'deck_page.dart';

/// Reminders computed from decks, cards and the review log.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  (IconData, Color) _style(BuildContext context, NoticeKind kind) =>
      switch (kind) {
        NoticeKind.due => (Icons.style_rounded, context.colors.primary),
        NoticeKind.exam => (Icons.event_rounded, const Color(0xFFE08600)),
        NoticeKind.leech => (Icons.bug_report_rounded, const Color(0xFFE5484D)),
        NoticeKind.streak => (
          Icons.local_fire_department_rounded,
          context.colors.tertiary,
        ),
        NoticeKind.goal => (Icons.flag_rounded, const Color(0xFF12A594)),
        NoticeKind.score => (
          Icons.emoji_events_rounded,
          const Color(0xFFE08600),
        ),
      };

  void _open(BuildContext context, Notice notice) {
    context.read<ReadNoticesCubit>().markRead([notice.id]);
    switch (notice.kind) {
      case NoticeKind.due || NoticeKind.streak:
        context.startReview(
          'Today',
          context.readAll<Deck>().where((d) => !d.archived).toList(),
        );
      case NoticeKind.exam || NoticeKind.score:
        context.push<void>(DeckPage(deckId: notice.targetId!));
      case NoticeKind.leech:
        context.push<void>(CardPage(cardId: notice.targetId!));
      case NoticeKind.goal:
        context.pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices;
    final read = context.watch<ReadNoticesCubit>();
    final hasUnread = notices.any((n) => !read.state.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => read.markRead([for (final n in notices) n.id])
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing needs you',
              message: 'Due cards, exams and tricky cards show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final notice = notices[i];
                final (icon, color) = _style(context, notice.kind);
                final isUnread = !read.state.contains(notice.id);
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, notice),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Icon(icon, color: color, size: 22),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              notice.title,
                              style: context.text.titleSmall?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            Text(
                              notice.body,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUnread)
                        CircleAvatar(
                          radius: 5,
                          backgroundColor: context.colors.primary,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
