import 'dart:async';
import 'dart:math';

import 'package:flashwise/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/flashcard.dart';
import '../../domain/review.dart';

/// Timed game: pair every question with its answer.
class MatchPage extends StatefulWidget {
  const MatchPage({super.key, required this.deck, required this.cards});

  final Deck deck;
  final List<Flashcard> cards;

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  static const _pairs = 6;

  final _watch = Stopwatch();
  Timer? _timer;
  List<({String cardId, String text})> _tiles = const [];
  final Set<String> _solved = {};
  int? _first;
  (int, int)? _missed;
  int _misses = 0;
  int? _previousBest;

  int get _pairCount => _tiles.length ~/ 2;
  bool get _isDone => _tiles.isNotEmpty && _solved.length == _pairCount;
  int get _seconds => _watch.elapsed.inSeconds + _misses;

  @override
  void initState() {
    super.initState();
    _deal();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_isDone) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _deal() {
    final results = context.read<CollectionCubit<DrillResult>>().items.where(
      (r) => r.deckId == widget.deck.id && r.kind == DrillKind.match,
    );
    _previousBest = results.isEmpty
        ? null
        : results.map((r) => r.seconds).reduce(min);
    final answers = <String>{};
    final picked = ([
      ...widget.cards,
    ]..shuffle()).where((c) => answers.add(c.back)).take(_pairs);
    _tiles = [
      for (final c in picked) ...[
        (cardId: c.id, text: c.prompt),
        (cardId: c.id, text: c.back),
      ],
    ]..shuffle();
    _solved.clear();
    _first = _missed = null;
    _misses = 0;
    _watch
      ..reset()
      ..start();
  }

  void _tap(int index) {
    if (_solved.contains(_tiles[index].cardId)) return;
    setState(() {
      _missed = null;
      final first = _first;
      if (first == null) {
        _first = index;
      } else if (first == index) {
        _first = null;
      } else {
        _first = null;
        if (_tiles[first].cardId == _tiles[index].cardId) {
          _solved.add(_tiles[index].cardId);
        } else {
          _missed = (first, index);
          _misses++;
        }
      }
    });
    if (_isDone) _finish();
  }

  void _finish() {
    _watch.stop();
    context.read<CollectionCubit<DrillResult>>().add(
      DrillResult(
        id: newId(),
        deckId: widget.deck.id,
        kind: DrillKind.match,
        at: DateTime.now(),
        correct: _pairCount,
        total: _pairCount,
        seconds: max(1, _seconds),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.deck.name),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Pill(
            Fmt.clock(Duration(seconds: _seconds)),
            icon: Icons.timer_outlined,
          ),
        ),
      ],
    ),
    body: _isDone
        ? EmptyState(
            icon: Icons.emoji_events_rounded,
            title: 'Matched in $_seconds s',
            message: switch (_previousBest) {
              null => 'Your first time with this deck.',
              final best when _seconds < best =>
                'New record. Before it was $best s.',
              final best => 'Your best is $best s.',
            },
            actionLabel: 'Play again',
            onAction: () => setState(_deal),
          )
        : SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _misses == 0
                      ? 'Tap a question and its answer.'
                      : '$_misses wrong, 1 second added each time.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (var row = 0; row < _tiles.length; row += 3)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          for (var i = row; i < row + 3; i++)
                            Expanded(
                              child: i < _tiles.length
                                  ? _Tile(
                                      text: _tiles[i].text,
                                      isSolved: _solved.contains(
                                        _tiles[i].cardId,
                                      ),
                                      isPicked: _first == i,
                                      isWrong:
                                          _missed?.$1 == i || _missed?.$2 == i,
                                      onTap: () => _tap(i),
                                    )
                                  : const SizedBox(),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.text,
    required this.isSolved,
    required this.isPicked,
    required this.isWrong,
    required this.onTap,
  });

  final String text;
  final bool isSolved;
  final bool isPicked;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = isWrong
        ? context.colors.error
        : isPicked
        ? context.colors.primary
        : null;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 260),
      opacity: isSolved ? 0 : 1,
      child: AppCard(
        padding: const EdgeInsets.all(8),
        onTap: isSolved ? null : onTap,
        color: tone == null
            ? null
            : Color.alphaBlend(
                tone.withValues(alpha: 0.2),
                context.colors.surfaceContainerLow,
              ),
        child: Center(
          child: Text(
            text,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(fontSize: 13),
          ),
        ),
      ),
    );
  }
}
