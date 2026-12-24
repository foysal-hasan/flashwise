import 'dart:math' as math;

import 'package:flashwise/core/core.dart';

/// Fanned pile of index cards with content on the top one.
class CardStack extends StatelessWidget {
  const CardStack({
    super.key,
    required this.color,
    required this.child,
    this.layers = 3,
    this.width = 120,
    this.height = 150,
  });

  final Color color;
  final Widget child;
  final int layers;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width * 1.32,
    height: height * 1.16,
    child: Stack(
      alignment: Alignment.center,
      children: [
        for (var i = layers - 1; i >= 0; i--)
          Transform.rotate(
            angle: (i.isEven ? 1 : -1) * i * math.pi / 34,
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: i == 0
                    ? Colors.white
                    : Color.lerp(color, Colors.white, 0.25 + i * 0.16),
                borderRadius: BorderRadius.circular(width * 0.14),
                border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: i == 0 ? Center(child: child) : null,
            ),
          ),
      ],
    ),
  );
}

/// Small deck cover: subject icon on a card with a coloured edge.
class DeckCover extends StatelessWidget {
  const DeckCover({
    super.key,
    required this.color,
    required this.icon,
    this.size = 52,
  });

  final Color color;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Transform.rotate(
          angle: 0.16,
          child: Container(
            width: size * 0.74,
            height: size * 0.9,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.32),
              borderRadius: BorderRadius.circular(size * 0.18),
            ),
          ),
        ),
        Container(
          width: size * 0.74,
          height: size * 0.9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * 0.18),
          ),
          child: Icon(icon, color: Colors.white, size: size * 0.42),
        ),
      ],
    ),
  );
}
