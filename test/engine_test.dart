import 'package:flutter_test/flutter_test.dart';
import 'package:kachuful/game/cards.dart';
import 'package:kachuful/game/game_controller.dart';
import 'package:kachuful/state/app_state.dart';

/// Plays whole games on a fast clock (nobody touches the screen, so your turns time out and are
/// played for you) and checks the rules after every change.
void main() {
  for (final n in [3, 4, 5, 6]) {
    for (final mode in kModes.entries) {
      testWidgets('$n players, ${mode.key}: 10 games follow the rules', (tester) async {
        for (var run = 0; run < 10; run++) {
          {
            final g = GameController(
              players: [for (var i = 0; i < n; i++) Player('p$i', 0, isHuman: i == 0)],
              rounds: mode.value,
            );
            // Collected here because expect() may not run inside pump().
            final wrong = <String>[];
            void check(bool ok, String what) {
              if (!ok) wrong.add(what);
            }

            g.addListener(() {
              final cards = g.cardsThisRound;
              if (g.phase == Phase.playing || g.phase == Phase.trickDone) {
                // The calls never add up to the number of cards.
                check(g.bidSum != cards, 'calls add up to the cards');
                // Nobody loses or gains cards, and no card is there twice.
                final seen = <PlayingCard>[for (final p in g.players) ...p.hand, for (final t in g.trick) t.card];
                check(seen.toSet().length == seen.length, 'a card is there twice');
                final won = g.players.fold(0, (a, p) => a + p.won);
                check(seen.length == n * (cards - won), 'wrong number of cards');
              }
              if (g.phase == Phase.roundOver || g.phase == Phase.gameOver) {
                check(g.players.fold(0, (a, p) => a + p.won) == cards, 'wrong number of hands won');
                for (final p in g.players) {
                  final r = p.history.last;
                  check(r.points == (r.bid == r.won ? 10 + r.bid : 0), 'wrong score');
                }
              }
            });
            g.start();
            for (var k = 0; k < mode.value.length; k++) {
              await tester.pump(const Duration(minutes: 8));
              if (k < mode.value.length - 1) {
                expect(g.phase, Phase.roundOver);
                g.nextRound();
              }
            }
            expect(wrong, isEmpty);
            expect(g.phase, Phase.gameOver);
            expect(g.me.history.length, mode.value.length);
            for (final p in g.players) {
              expect(p.total, p.history.fold(0, (a, r) => a + r.points));
            }
            g.dispose();
          }
        }
      });
    }
  }

  testWidgets('a suggested call is always allowed', (tester) async {
    for (var i = 0; i < 300; i++) {
      final g = GameController(players: [for (var k = 0; k < 3; k++) Player('$k', 0)], rounds: const [1, 2, 3]);
      g.start();
      for (var p = 0; p < 3; p++) {
        final b = g.suggestBid(p);
        expect(b, inInclusiveRange(0, 1));
        g.placeBid(p, b);
        expect(g.players[p].bid, b);
      }
      g.dispose();
    }
  });
}
