import 'dart:math';

import 'package:flutter/material.dart';

import '../game/cards.dart';
import '../theme.dart';
import '../widgets/painters.dart';
import '../widgets/playing_card.dart';

Widget subtitleJudgement() {
  Widget line(bool flip) => Container(
    width: 34,
    height: 1,
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: flip ? [KC.gold, Colors.transparent] : [Colors.transparent, KC.gold]),
    ),
  );
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      line(false),
      const SizedBox(width: 10),
      Text('JUDGEMENT', style: display(13, color: KC.gold).copyWith(letterSpacing: 6)),
      const SizedBox(width: 10),
      line(true),
    ],
  );
}

Widget cardFan({double cw = 84}) {
  const cards = [
    (PlayingCard(Suit.clubs, 13), -24.0),
    (PlayingCard(Suit.spades, 14), -8.0),
    (PlayingCard(Suit.hearts, 14), 8.0),
    (PlayingCard(Suit.diamonds, 12), 24.0),
  ];
  return SizedBox(
    width: cw * 3.1,
    height: cw * 2.0,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: [
        for (var i = 0; i < cards.length; i++)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: cards[i].$2),
            duration: Duration(milliseconds: 900 + i * 120),
            curve: Curves.easeOutBack,
            builder: (context, deg, child) => Transform.rotate(
              angle: deg * pi / 180,
              alignment: Alignment.bottomCenter,
              origin: Offset(0, cw * .48),
              child: child,
            ),
            child: CardFace(card: cards[i].$1, width: cw),
          ),
      ],
    ),
  );
}

/// Slowly turning light rays behind the logo.
class Rays extends StatefulWidget {
  const Rays({super.key});

  @override
  State<Rays> createState() => _RaysState();
}

class _RaysState extends State<Rays> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: CustomPaint(painter: RaysPainter(), size: Size.infinite),
  );
}

Widget label(String text) => Padding(
  padding: const EdgeInsets.only(left: 2, bottom: 6),
  child: Text(text.toUpperCase(), style: body(11.5, color: KC.mute, weight: FontWeight.w600).copyWith(letterSpacing: 1.2)),
);

/// Page body for menu screens: scrolls, centred, max 560 wide.
Widget menuPage(BuildContext context, List<Widget> children, {double bottomPad = 14}) {
  final pad = MediaQuery.paddingOf(context);
  return ListView(
    padding: EdgeInsets.fromLTRB(16 + pad.left, pad.top + 10, 16 + pad.right, pad.bottom + bottomPad),
    children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    ],
  );
}
