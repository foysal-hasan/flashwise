import 'package:flashwise/core/core.dart';

import '../../domain/flashcard.dart';

Color gradeColor(Grade grade) => switch (grade) {
  Grade.again => const Color(0xFFE5484D),
  Grade.hard => const Color(0xFFE08600),
  Grade.good => const Color(0xFF6366F1),
  Grade.easy => const Color(0xFF12A594),
};

Color stageColor(CardStage stage) => switch (stage) {
  CardStage.fresh => const Color(0xFF38A3F5),
  CardStage.learning => const Color(0xFFF0A020),
  CardStage.mature => const Color(0xFF12A594),
};

IconData subjectIcon(String subject) => switch (subject) {
  'Geography' => Icons.public_rounded,
  'Science' => Icons.science_rounded,
  'Medicine' => Icons.monitor_heart_rounded,
  'Technology' => Icons.code_rounded,
  'Arts' => Icons.palette_rounded,
  'Languages' => Icons.translate_rounded,
  _ => Icons.style_rounded,
};

/// `1 day`, `3 weeks` or `5 months`.
String spanLabel(int days) => switch (days) {
  0 => 'today',
  1 => '1 day',
  < 14 => '$days days',
  < 60 => '${(days / 7).round()} weeks',
  _ => '${(days / 30).round()} months',
};
