# FlashWise

Spaced-repetition flashcards that know when your exam is.

## Features

**Study**
- SM-2 style scheduling with Again, Hard, Good and Easy, showing where each answer leads
- Daily limits for new cards and reviews per deck; answers already given today count
- Undo for the last answer, including its schedule and log entry
- Star, edit or suspend a card in the middle of a session
- Cram mode, multiple-choice and written tests, and a timed matching game that leave the schedule alone

**Cards and decks**
- Question-and-answer cards and fill-the-blank cards with hints and live preview
- Reverse cards in one switch, duplicate detection per deck
- Import pasted notes with preview, duplicate and error reporting; copy a deck as CSV
- Search across every card with six filters and four sort orders
- Select several cards to star, suspend, move or delete, with undo
- Deck subjects, colours, archive and a library of ready-made decks to copy

**Exam plan**
- Set an exam date and new cards are spread over the days left, keeping the last two for review
- Readiness shows the share of cards expected to last until the exam

**Insight**
- Recall rate, streak, activity heatmap, seven-day forecast, answer breakdown and best hour
- Leech detection for cards that keep slipping
- Inbox with exams, due cards, leeches, streak warnings and perfect scores
- Test and match history per deck

<!-- screenshots:start -->
## Screenshots

<table>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/01_onboarding.png" alt="Onboarding" width="200"><br><sub>Onboarding</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/02_onboarding_exam.png" alt="Onboarding exam" width="200"><br><sub>Onboarding exam</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/03_sign_in.png" alt="Sign in" width="200"><br><sub>Sign in</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/04_sign_up.png" alt="Sign up" width="200"><br><sub>Sign up</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/05_today.png" alt="Today" width="200"><br><sub>Today</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/06_study_question.png" alt="Study question" width="200"><br><sub>Study question</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/07_study_answer.png" alt="Study answer" width="200"><br><sub>Study answer</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/08_session_complete.png" alt="Session complete" width="200"><br><sub>Session complete</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/09_decks.png" alt="Decks" width="200"><br><sub>Decks</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/10_deck_detail.png" alt="Deck detail" width="200"><br><sub>Deck detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/11_test_setup.png" alt="Test setup" width="200"><br><sub>Test setup</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/12_test_question.png" alt="Test question" width="200"><br><sub>Test question</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/13_test_result.png" alt="Test result" width="200"><br><sub>Test result</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/14_results.png" alt="Results" width="200"><br><sub>Results</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/15_match.png" alt="Match" width="200"><br><sub>Match</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/16_deck_form.png" alt="Deck form" width="200"><br><sub>Deck form</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/17_card_form.png" alt="Card form" width="200"><br><sub>Card form</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/18_import.png" alt="Import" width="200"><br><sub>Import</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/19_cards.png" alt="Cards" width="200"><br><sub>Cards</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/20_card_selection.png" alt="Card selection" width="200"><br><sub>Card selection</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/21_card_detail.png" alt="Card detail" width="200"><br><sub>Card detail</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/22_library.png" alt="Library" width="200"><br><sub>Library</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/23_library_deck.png" alt="Library deck" width="200"><br><sub>Library deck</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/24_stats.png" alt="Stats" width="200"><br><sub>Stats</sub></td></tr>
<tr><td align="center" valign="top" width="25%"><img src="screenshots/25_inbox.png" alt="Inbox" width="200"><br><sub>Inbox</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/26_settings.png" alt="Settings" width="200"><br><sub>Settings</sub></td><td align="center" valign="top" width="25%"><img src="screenshots/27_today_dark.png" alt="Today dark" width="200"><br><sub>Today dark</sub></td></tr>
</table>

<!-- screenshots:end -->

## Getting started

```
flutter pub get
flutter run
```

Demo account: `alex@example.com` / `demo1234` (already filled in).

## Architecture

```
lib/
  app.dart                 composition root: brand, providers, tabs
  domain/                  scheduling, daily queue, exam plan, quiz, import, stats
  data/                    JSON mappers, demo decks, mock seed
  presentation/
    cubits/                study session, preferences, deck actions with undo
    pages/                 one file per screen
    widgets/               flip card, card stack, heatmap, tiles
  core/                    REST client, mock server, theme, shared widgets
```

Scheduling, limits, planning and parsing are plain Dart in `domain/` with unit tests.
More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Connect your backend

```
flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://api.example.com/v1
```

| Collection | Access | Fields |
|---|---|---|
| `/decks` | read, write | `id, name, subject, description, color, createdAt, examOn?, archived` |
| `/cards` | read, write | `id, deckId, kind (basic, cloze), front, back, hint, dueAt, intervalDays, ease, reviews, lapses, starred, suspended` |
| `/reviews` | read, write | `id, cardId, deckId, at, grade (again, hard, good, easy), wasNew, intervalDays` |
| `/results` | read, write | `id, deckId, kind (test, match), at, correct, total, seconds, missed[cardId]` |
| `/library` | read | `id, name, subject, author, description, color, cards[{front, back}]` |

Collections are scoped to the bearer token's user. Sign-in uses `/auth/login`, `/auth/register`,
`/auth/forgot` and `/auth/me`.

## Testing

```
flutter test
UPDATE_SCREENSHOTS=true flutter test test/screenshots_test.dart
```

## Limitations

- Data lives in an in-app mock backend on the device; there is no sync.
- Cards are text only: no images, audio or formulas.
- Deleting or importing a deck sends one request per card. A real API should offer a bulk endpoint.
- Library authors are fictional and decks cannot be published.
- Reminders appear in the in-app inbox only, not as system notifications.
