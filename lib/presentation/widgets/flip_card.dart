import 'dart:math' as math;

import 'package:flashwise/core/core.dart';

import '../../domain/flashcard.dart';

/// Index card that turns to show its answer.
class FlipCard extends StatelessWidget {
  const FlipCard({
    super.key,
    required this.card,
    required this.color,
    required this.revealed,
    required this.showHint,
    required this.onTap,
  });

  final Flashcard card;
  final Color color;
  final bool revealed;
  final bool showHint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: revealed ? 1 : 0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
      builder: (context, t, _) {
        final showBack = t > 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY((showBack ? t - 1 : t) * math.pi),
          child: showBack
              ? _Back(card: card, color: color)
              : _Front(card: card, color: color, showHint: showHint),
        );
      },
    ),
  );
}

class _Front extends StatelessWidget {
  const _Front({
    required this.card,
    required this.color,
    required this.showHint,
  });

  final Flashcard card;
  final Color color;
  final bool showHint;

  @override
  Widget build(BuildContext context) => _Face(
    label: card.kind == CardKind.cloze ? 'FILL THE BLANK' : 'QUESTION',
    fill: context.colors.surfaceContainerLow,
    ink: context.colors.onSurface,
    edge: color,
    footer: showHint && card.hint.isNotEmpty
        ? 'Hint: ${card.hint}'
        : 'Tap to flip',
    child: Text(
      card.prompt,
      textAlign: TextAlign.center,
      style: context.text.headlineSmall?.copyWith(height: 1.35),
    ),
  );
}

class _Back extends StatelessWidget {
  const _Back({required this.card, required this.color});

  final Flashcard card;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isCloze = card.kind == CardKind.cloze;
    final small = context.text.bodyLarge?.copyWith(
      color: Colors.white.withValues(alpha: 0.88),
      height: 1.4,
    );
    return _Face(
      label: 'ANSWER',
      fill: color,
      ink: Colors.white,
      edge: Colors.white.withValues(alpha: 0.4),
      footer: isCloze ? '' : card.hint,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(
            card.back,
            textAlign: TextAlign.center,
            style: context.text.headlineLarge?.copyWith(color: Colors.white),
          ),
          Text(
            isCloze ? card.solution : card.front,
            textAlign: TextAlign.center,
            style: small,
          ),
        ],
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({
    required this.label,
    required this.fill,
    required this.ink,
    required this.edge,
    required this.footer,
    required this.child,
  });

  final String label;
  final Color fill;
  final Color ink;
  final Color edge;
  final String footer;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: context.colors.outlineVariant),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Column(
      children: [
        ColoredBox(color: edge, child: const SizedBox(height: 8, width: 900)),
        const SizedBox(height: 18),
        Text(
          label,
          style: context.text.labelMedium?.copyWith(
            color: ink.withValues(alpha: 0.75),
            letterSpacing: 2,
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: child,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          child: Text(
            footer,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: ink.withValues(alpha: 0.75),
            ),
          ),
        ),
      ],
    ),
  );
}
