import 'package:flashwise/core/core.dart';

import '../../domain/flashcard.dart';
import 'card_stack.dart';
import 'style.dart';

class _Panel extends StatelessWidget {
  const _Panel({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(32),
    ),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: 280, child: child),
      ),
    ),
  );
}

const _ink = Color(0xFF26285E);

/// A pile of cards with a question on top and the answer buttons below.
class CardsArtwork extends StatelessWidget {
  const CardsArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFF5457E5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CardStack(
          color: context.colors.tertiary,
          layers: 4,
          width: 180,
          height: 210,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              'Capital of New Zealand?',
              textAlign: TextAlign.center,
              style: context.text.titleLarge?.copyWith(color: _ink),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          spacing: 8,
          children: [
            for (final grade in Grade.values)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    grade.label,
                    style: context.text.titleSmall?.copyWith(
                      color: gradeColor(grade),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

/// Countdown card for the exam plan.
class ExamArtwork extends StatelessWidget {
  const ExamArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFFFFD9DE),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        CardStack(
          color: const Color(0xFFE5484D),
          width: 150,
          height: 160,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '9',
                style: context.text.displayLarge?.copyWith(color: _ink),
              ),
              Text(
                'days to go',
                style: context.text.titleSmall?.copyWith(color: _ink),
              ),
            ],
          ),
        ),
        for (final (label, value) in const [
          ('Bones', 0.9),
          ('Muscles', 0.6),
          ('Organs', 0.35),
        ])
          Row(
            children: [
              SizedBox(
                width: 78,
                child: Text(
                  label,
                  style: context.text.titleSmall?.copyWith(color: _ink),
                ),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFE5484D),
                  backgroundColor: Colors.white,
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

class AuthArtwork extends StatelessWidget {
  const AuthArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: const Color(0xFF5457E5),
    child: Center(
      child: CardStack(
        color: context.colors.tertiary,
        layers: 4,
        width: 96,
        height: 112,
        child: const Icon(Icons.bolt_rounded, size: 48, color: _ink),
      ),
    ),
  );
}
