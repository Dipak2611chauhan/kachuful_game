import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'cards.dart';

enum Phase { bidding, playing, trickDone, collecting, roundOver, gameOver }

class RoundResult {
  const RoundResult(this.bid, this.won, this.points);
  final int bid;
  final int won;
  final int points;
}

class Player {
  Player(this.name, this.colorValue, {this.isHuman = false});

  final String name;
  final int colorValue;
  final bool isHuman;
  List<PlayingCard> hand = [];
  int? bid;
  int won = 0;
  int total = 0;
  final List<RoundResult> history = [];
}

class TrickPlay {
  const TrickPlay(this.player, this.card);
  final int player;
  final PlayingCard card;
}

/// The whole Kachuful game: dealing, calls, tricks, scoring and the computer players.
/// Player 0 is always the human.
class GameController extends ChangeNotifier {
  GameController({required this.players, required this.rounds, this.speed = 1.0, this.onEvent}) {
    _dealer = players.length - 1;
  }

  /// Deals the first round. Call once after creating the controller.
  void start() => _startRound();

  /// Stops all timers (used when leaving the table).
  void halt() {
    _timer?.cancel();
    _disposed = true;
  }

  final List<Player> players;
  final List<int> rounds;
  final Random _rng = Random();

  /// 1.0 normal, 0.55 fast (computer players move quicker).
  double speed;

  /// Sounds, toasts and chat: 'roundStart', 'bid', 'card', 'trick', 'roundEnd', 'timeUp', 'myTurn'.
  final void Function(String event, Map<String, Object?> data)? onEvent;

  /// How long you get for your turn before the game plays for you.
  static const turnMs = 25000;
  DateTime? deadline;

  int roundIndex = 0;
  int _dealer = 0;
  int get dealer => _dealer;
  Suit trump = Suit.spades;
  int cardsThisRound = 0;
  Phase phase = Phase.bidding;
  int turn = 0;
  final List<TrickPlay> trick = [];
  int? trickWinner;
  String message = '';

  Timer? _timer;
  bool _disposed = false;

  int get n => players.length;
  Player get me => players[0];

  // ---------------- rounds ----------------

  void _startRound() {
    cardsThisRound = rounds[roundIndex];
    trump = Suit.values[roundIndex % 4];
    final deck = newShuffledDeck(_rng);
    for (var i = 0; i < n; i++) {
      final p = players[i];
      p.hand = deck.sublist(i * cardsThisRound, (i + 1) * cardsThisRound);
      _sortHand(p.hand);
      p.bid = null;
      p.won = 0;
    }
    trick.clear();
    trickWinner = null;
    phase = Phase.bidding;
    turn = (_dealer + 1) % n;
    message = '';
    deadline = null;
    onEvent?.call('roundStart', {});
    _notify();
    _schedule();
  }

  void _sortHand(List<PlayingCard> h) {
    final order = [Suit.spades, Suit.hearts, Suit.clubs, Suit.diamonds]
      ..remove(trump)
      ..add(trump);
    h.sort((a, b) {
      final s = order.indexOf(a.suit).compareTo(order.indexOf(b.suit));
      return s != 0 ? s : a.rank.compareTo(b.rank);
    });
  }

  void nextRound() {
    if (phase != Phase.roundOver) return;
    roundIndex++;
    _dealer = (_dealer + 1) % n;
    _startRound();
  }

  // ---------------- calls (bids) ----------------

  int get bidSum => players.fold(0, (a, p) => a + (p.bid ?? 0));

  /// The dealer may not make the total of all calls equal the number of cards.
  /// Returns the blocked number, or -1 if nothing is blocked.
  int forbiddenBid(int p) {
    if (p != _dealer) return -1;
    var others = 0;
    for (var i = 0; i < n; i++) {
      if (i != p) others += players[i].bid ?? 0;
    }
    final f = cardsThisRound - others;
    return (f >= 0 && f <= cardsThisRound) ? f : -1;
  }

  void placeBid(int p, int b) {
    if (phase != Phase.bidding || turn != p) return;
    if (b < 0 || b > cardsThisRound || b == forbiddenBid(p)) return;
    players[p].bid = b;
    deadline = null;
    onEvent?.call('bid', {'p': p, 'b': b});
    if (p == _dealer) {
      phase = Phase.playing;
      turn = (_dealer + 1) % n;
    } else {
      turn = (p + 1) % n;
    }
    _notify();
    _schedule();
  }

  // ---------------- playing ----------------

  List<PlayingCard> legalCards(int p) {
    final h = players[p].hand;
    if (trick.isEmpty) return List.of(h);
    final led = trick.first.card.suit;
    final follow = h.where((c) => c.suit == led).toList();
    return follow.isNotEmpty ? follow : List.of(h);
  }

  /// Does card a beat the current best card b?
  bool beats(PlayingCard a, PlayingCard b) => a.suit == b.suit ? a.rank > b.rank : a.suit == trump;

  TrickPlay get currentBest {
    var w = trick.first;
    for (final t in trick) {
      if (beats(t.card, w.card)) w = t;
    }
    return w;
  }

  void playCard(int p, PlayingCard c) {
    if (phase != Phase.playing || turn != p) return;
    if (!legalCards(p).contains(c)) return;
    players[p].hand.remove(c);
    trick.add(TrickPlay(p, c));
    deadline = null;
    onEvent?.call('card', {'p': p});
    if (trick.length == n) {
      trickWinner = currentBest.player;
      phase = Phase.trickDone;
    } else {
      turn = (p + 1) % n;
    }
    _notify();
    _schedule();
  }

  void _collect() {
    final w = trickWinner;
    if (w == null) return;
    players[w].won++;
    phase = Phase.collecting;
    onEvent?.call('trick', {'w': w});
    _notify();
    _schedule();
  }

  void _finishTrick() {
    final w = trickWinner;
    if (w == null) return;
    trick.clear();
    trickWinner = null;
    turn = w;
    if (me.hand.isEmpty) {
      _endRound();
      return;
    }
    phase = Phase.playing;
    _notify();
    _schedule();
  }

  void _endRound() {
    for (final p in players) {
      final bid = p.bid ?? 0;
      final pts = bid == p.won ? 10 + bid : 0;
      p.total += pts;
      p.history.add(RoundResult(bid, p.won, pts));
    }
    phase = roundIndex == rounds.length - 1 ? Phase.gameOver : Phase.roundOver;
    onEvent?.call('roundEnd', {'over': phase == Phase.gameOver});
    _notify();
  }

  int rankOf(int i) => 1 + players.where((p) => p.total > players[i].total).length;

  List<int> get standings {
    final order = List<int>.generate(n, (i) => i);
    order.sort((a, b) {
      final c = players[b].total.compareTo(players[a].total);
      return c != 0 ? c : a.compareTo(b);
    });
    return order;
  }

  // ---------------- timing ----------------

  void _schedule() {
    _timer?.cancel();
    if (_disposed) return;
    int ms(int base) => (base * speed).round();
    if ((phase == Phase.bidding || phase == Phase.playing) && turn == 0) {
      if (deadline == null) {
        deadline = DateTime.now().add(const Duration(milliseconds: turnMs));
        onEvent?.call('myTurn', {});
      }
      final left = deadline!.difference(DateTime.now());
      _timer = Timer(left.isNegative ? Duration.zero : left, _autoMove);
    } else if (phase == Phase.bidding) {
      _timer = Timer(Duration(milliseconds: ms(900)), () => placeBid(turn, botBid(turn)));
    } else if (phase == Phase.playing) {
      _timer = Timer(Duration(milliseconds: ms(750)), () {
        final p = turn;
        playCard(p, botPlay(p));
      });
    } else if (phase == Phase.trickDone) {
      _timer = Timer(Duration(milliseconds: ms(1100)), _collect);
    } else if (phase == Phase.collecting) {
      _timer = Timer(const Duration(milliseconds: 560), _finishTrick);
    }
  }

  /// Time ran out: the computer moves for you.
  void _autoMove() {
    if (turn != 0) return;
    onEvent?.call('timeUp', {});
    if (phase == Phase.bidding) {
      placeBid(0, botBid(0));
    } else if (phase == Phase.playing) {
      playCard(0, botPlay(0));
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  // ---------------- computer players ----------------

  double _estimate(List<PlayingCard> h) {
    var e = 0.0;
    final cnt = <Suit, int>{};
    for (final c in h) {
      cnt[c.suit] = (cnt[c.suit] ?? 0) + 1;
    }
    final nt = cnt[trump] ?? 0;
    for (final c in h) {
      if (c.suit == trump) {
        if (c.rank == 14) {
          e += 1.0;
        } else if (c.rank == 13) {
          e += 0.85;
        } else if (c.rank == 12) {
          e += 0.65;
        } else if (c.rank == 11) {
          e += 0.5;
        } else {
          e += nt >= 3 ? 0.45 : 0.25;
        }
      } else {
        final l = cnt[c.suit] ?? 0;
        if (c.rank == 14) {
          e += l <= 4 ? 0.85 : 0.6;
        } else if (c.rank == 13) {
          e += l <= 3 ? 0.5 : 0.3;
        } else if (c.rank == 12 && l <= 2 && cardsThisRound >= 5) {
          e += 0.2;
        }
      }
    }
    if (nt > 0 && cardsThisRound >= 4) {
      for (final s in Suit.values) {
        if (s != trump && (cnt[s] ?? 0) == 0) e += 0.35;
      }
    }
    return n >= 5 ? e * 0.85 : e;
  }

  /// A fair suggestion for the human's call (always allowed).
  int suggestBid(int p) {
    var b = max(0, min(cardsThisRound, _estimate(players[p].hand).round()));
    final f = forbiddenBid(p);
    if (b == f) b = b > 0 ? b - 1 : b + 1;
    return b;
  }

  int botBid(int p) {
    var b = max(0, min(cardsThisRound, _estimate(players[p].hand).round()));
    final f = forbiddenBid(p);
    if (b == f) {
      b = (b == cardsThisRound || (b > 0 && _rng.nextBool())) ? b - 1 : b + 1;
    }
    return max(0, min(cardsThisRound, b));
  }

  int _power(PlayingCard c) => (c.suit == trump ? 100 : 0) + c.rank;

  PlayingCard botPlay(int p) {
    final pl = players[p];
    final legal = legalCards(p)..sort((a, b) => _power(a).compareTo(_power(b)));
    final need = (pl.bid ?? 0) - pl.won;

    if (trick.isEmpty) {
      if (need > 0) {
        final aces = legal.where((c) => c.suit != trump && c.rank == 14).toList();
        return aces.isNotEmpty ? aces.first : legal.last;
      }
      final nonTrump = legal.where((c) => c.suit != trump).toList();
      return (nonTrump.isNotEmpty ? nonTrump : legal).first;
    }

    final best = currentBest.card;
    final winners = legal.where((c) => beats(c, best)).toList();
    final losers = legal.where((c) => !beats(c, best)).toList();
    final last = trick.length == n - 1;

    if (need > 0) {
      if (winners.isNotEmpty) {
        final followingSuit = winners.first.suit == trick.first.card.suit;
        return (last || !followingSuit) ? winners.first : winners.last;
      }
      return losers.first;
    }
    return losers.isNotEmpty ? losers.last : winners.first;
  }
}
