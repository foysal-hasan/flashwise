import 'package:flashwise/core/core.dart';

import 'data/mappers.dart';
import 'domain/deck.dart';
import 'domain/flashcard.dart';
import 'domain/review.dart';
import 'presentation/cubits/prefs_cubit.dart';
import 'presentation/pages/cards_page.dart';
import 'presentation/pages/decks_page.dart';
import 'presentation/pages/stats_page.dart';
import 'presentation/pages/today_page.dart';
import 'presentation/widgets/intro_artwork.dart';

const _brand = Brand(
  color: Color(0xFF6366F1),
  accent: Color(0xFFFB7185),
  font: BrandFont.plusJakartaSans,
  radius: 20,
);

class FlashWiseApp extends StatelessWidget {
  const FlashWiseApp({super.key, required this.services});

  final AppServices services;

  BlocProvider<CollectionCubit<T>> _collection<T extends Entity>(
    String path,
    T Function(Json json) fromJson, [
    Json Function(T item) toJson = readOnly,
  ]) => BlocProvider<CollectionCubit<T>>(
    lazy: false,
    create: (_) => CollectionCubit<T>(
      RestRepository<T>(
        api: services.api,
        path: path,
        fromJson: fromJson,
        toJson: toJson,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => BrandedApp(
    services: services,
    title: 'FlashWise',
    brand: _brand,
    requiresAccount: true,
    authArtwork: const AuthArtwork(),
    intro: const [
      IntroSlide(
        icon: Icons.style_rounded,
        title: 'Remember what you learn',
        body:
            'Rate how well you knew each card. FlashWise brings it back just '
            'before you forget.',
        artwork: CardsArtwork(),
      ),
      IntroSlide(
        icon: Icons.event_rounded,
        title: 'Arrive ready for the exam',
        body:
            'Set a date and new cards are spread over the days you have left.',
        artwork: ExamArtwork(),
      ),
    ],
    providers: [
      _collection<Deck>('/decks', deckFromJson, deckToJson),
      _collection<Flashcard>('/cards', cardFromJson, cardToJson),
      _collection<ReviewLog>('/reviews', reviewFromJson, reviewToJson),
      _collection<DrillResult>('/results', resultFromJson, resultToJson),
      _collection<LibraryDeck>('/library', libraryFromJson),
      BlocProvider<PrefsCubit>(create: (_) => PrefsCubit(services)),
      BlocProvider<ReadNoticesCubit>(create: (_) => ReadNoticesCubit(services)),
    ],
    home: const AppShell(
      tabs: [
        ShellTab(label: 'Today', icon: Icons.bolt_outlined, page: TodayPage()),
        ShellTab(label: 'Decks', icon: Icons.style_outlined, page: DecksPage()),
        ShellTab(
          label: 'Cards',
          icon: Icons.manage_search_rounded,
          page: CardsPage(),
        ),
        ShellTab(
          label: 'Stats',
          icon: Icons.insights_rounded,
          page: StatsPage(),
        ),
      ],
    ),
  );
}
