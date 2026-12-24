import 'package:flashwise/app.dart';
import 'package:flashwise/data/mappers.dart';
import 'package:flashwise/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _openAnatomy(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.text('Human anatomy'));
}

Future<void> _startTest(WidgetTester t) async {
  await _openAnatomy(t);
  await t.open(find.text('Test'));
  await t.open(find.text('Start test'));
}

void main() => screenTour(
  name: 'flashwise',
  seed: mockSeed,
  app: (services) => FlashWiseApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_exam',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('study_question', (t) => t.open(find.text('Start studying'))),
    Shot('study_answer', (t) async {
      await t.open(find.text('Start studying'));
      await t.open(find.text('Show answer'));
    }),
    Shot('session_complete', (t) async {
      await t.tab(1);
      await t.open(find.text('Flutter essentials'));
      await t.open(find.text('Cram'));
      for (var i = 0; i < 10; i++) {
        await t.open(find.text('Show answer'));
        await t.open(
          find.text(
            i == 1
                ? 'Again'
                : i % 4 == 0
                ? 'Easy'
                : i % 4 == 2
                ? 'Hard'
                : 'Good',
          ),
        );
      }
    }),
    Shot('decks', (t) => t.tab(1)),
    Shot('deck_detail', _openAnatomy),
    Shot('test_setup', (t) async {
      await _openAnatomy(t);
      await t.open(find.text('Test'));
    }),
    Shot('test_question', (t) async {
      await _openAnatomy(t);
      await t.open(find.text('Test'));
      await t.open(find.text('Written'));
      await t.open(find.text('Start test'));
      await t.enterText(find.byType(TextField), 'left ventricle');
    }),
    Shot('test_result', (t) async {
      await _startTest(t);
      final cards = mockSeed['cards']!.where((c) => c['deckId'] == 'd1');
      for (var i = 0; i < 5; i++) {
        final card = cards.firstWhere(
          (c) => find
              .text(cardFromJson(c).prompt)
              .hitTestable()
              .evaluate()
              .isNotEmpty,
        );
        final options = cards
            .map((c) => c['back'] as String)
            .where(
              (back) => find.text(back).hitTestable().evaluate().isNotEmpty,
            )
            .toList();
        final wrong = options.firstWhere((o) => o != card['back']);
        await t.open(find.text(i == 2 ? wrong : card['back'] as String));
        await t.open(find.text(i == 4 ? 'See result' : 'Next question'));
      }
    }),
    Shot('results', (t) async {
      await t.tab(1);
      await t.open(find.text('World capitals'));
      await t.open(find.textContaining('Last test'));
    }),
    Shot('match', (t) async {
      await _openAnatomy(t);
      await t.open(find.text('Match'));
    }),
    Shot('deck_form', (t) async {
      await _openAnatomy(t);
      await t.open(find.byTooltip('Edit deck'));
    }),
    Shot('card_form', (t) async {
      await _openAnatomy(t);
      await t.open(find.text('Add card'));
      await t.enterText(
        find.byType(TextFormField).at(0),
        'Largest artery in the body',
      );
      await t.enterText(find.byType(TextFormField).at(1), 'Aorta');
    }),
    Shot('import', (t) async {
      await _openAnatomy(t);
      await t.open(find.text('Import'));
      await t.enterText(
        find.byType(TextField),
        'Largest artery = Aorta\nMedical name of the shin bone = Tibia\n'
        'Upper arm bone = Humerus\nribs',
      );
    }),
    Shot('cards', (t) => t.tab(2)),
    Shot('card_selection', (t) async {
      await t.tab(2);
      await t.longPress(find.text('Capital of Canada'));
      await settle(t);
      await t.open(find.text('Capital of Morocco'));
    }),
    Shot('card_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Capital of Vietnam'));
    }),
    Shot('library', (t) async {
      await t.tab(1);
      await t.open(find.text('Deck library'));
    }),
    Shot('library_deck', (t) async {
      await t.tab(1);
      await t.open(find.text('Deck library'));
      await t.open(find.text('Computing acronyms'));
    }),
    Shot('stats', (t) => t.tab(3)),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').first)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
