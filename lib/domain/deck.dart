import 'package:flashwise/core/core.dart';

const subjects = [
  'Geography',
  'Science',
  'Medicine',
  'Technology',
  'Arts',
  'Languages',
  'Other',
];

class Deck extends Entity {
  const Deck({
    required this.id,
    required this.name,
    required this.subject,
    required this.color,
    required this.createdAt,
    this.description = '',
    this.examOn,
    this.archived = false,
  });

  @override
  final String id;
  final String name;
  final String subject;
  final String description;
  final int color;
  final DateTime createdAt;

  /// Turns on the exam plan when set.
  final DateTime? examOn;

  /// Archived decks keep their cards but are left out of daily study.
  final bool archived;

  Deck copyWith({
    String? name,
    String? subject,
    String? description,
    int? color,
    DateTime? Function()? examOn,
    bool? archived,
  }) => Deck(
    id: id,
    name: name ?? this.name,
    subject: subject ?? this.subject,
    description: description ?? this.description,
    color: color ?? this.color,
    createdAt: createdAt,
    examOn: examOn == null ? this.examOn : examOn(),
    archived: archived ?? this.archived,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    subject,
    description,
    color,
    createdAt,
    examOn,
    archived,
  ];
}

/// A ready-made deck that can be copied.
class LibraryDeck extends Entity {
  const LibraryDeck({
    required this.id,
    required this.name,
    required this.subject,
    required this.author,
    required this.description,
    required this.color,
    required this.cards,
  });

  @override
  final String id;
  final String name;
  final String subject;
  final String author;
  final String description;
  final int color;
  final List<(String, String)> cards;

  @override
  List<Object?> get props => [
    id,
    name,
    subject,
    author,
    description,
    color,
    cards,
  ];
}
