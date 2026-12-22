import 'dart:math';

enum Suit { spades, diamonds, clubs, hearts }

extension SuitInfo on Suit {
  String get symbol => const ['♠', '♦', '♣', '♥'][index];
  bool get isRed => this == Suit.diamonds || this == Suit.hearts;

  /// Kachuful names: Kaali, Chukat, Fuli, Laal.
  String get localName => const ['Kaali', 'Chukat', 'Fuli', 'Laal'][index];
}

class PlayingCard {
  const PlayingCard(this.suit, this.rank);

  final Suit suit;

  /// 2 to 14, where 11 = J, 12 = Q, 13 = K, 14 = A.
  final int rank;

  String get rankLabel => switch (rank) {
    11 => 'J',
    12 => 'Q',
    13 => 'K',
    14 => 'A',
    _ => '$rank',
  };

  bool get isFace => rank >= 11 && rank <= 13;

  @override
  bool operator ==(Object other) => other is PlayingCard && other.suit == suit && other.rank == rank;

  @override
  int get hashCode => suit.index * 100 + rank;

  @override
  String toString() => '$rankLabel${suit.symbol}';
}

List<PlayingCard> newShuffledDeck(Random rng) {
  final deck = <PlayingCard>[
    for (final s in Suit.values)
      for (var r = 2; r <= 14; r++) PlayingCard(s, r),
  ];
  deck.shuffle(rng);
  return deck;
}
