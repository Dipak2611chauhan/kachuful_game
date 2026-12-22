import 'dart:math';

import 'package:flutter/material.dart';

import '../cosmetics/cosmetics.dart';
import '../game/cards.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'painters.dart';

/// The front of a playing card, drawn in the equipped (or given) card design.
/// The design only changes colours and decoration. Rank and suit always read the same.
class CardFace extends StatelessWidget {
  const CardFace({
    super.key,
    required this.card,
    required this.width,
    this.isTrump = false,
    this.dimmed = false,
    this.glow = false,
    this.design,
  });
  final PlayingCard card;
  final double width;
  final bool isTrump;
  final bool dimmed;
  final bool glow;
  final CardDesign? design;

  @override
  Widget build(BuildContext context) {
    final d = design ?? cardDesignById(AppState.I.p.cardDesign);
    final h = width * 1.4;
    final color = d.ink(card.suit.isRed);
    final radius = BorderRadius.circular(width * 0.11);
    final inkShadow = d.glowInk ? [Shadow(color: color, blurRadius: width * .08)] : null;

    TextStyle rankStyle(double f) => display(f / KT.scale, color: color, height: .95).copyWith(shadows: inkShadow);
    TextStyle suitStyle(double f) => body(f / KT.scale, color: color, height: 1).copyWith(shadows: inkShadow);

    Widget corner() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(card.rankLabel, style: rankStyle(width * 0.27)),
            Text(card.suit.symbol, style: suitStyle(width * 0.2)),
          ],
        );

    final Widget middle = card.isFace
        ? Container(
            width: width * 0.56,
            height: h * 0.56,
            decoration: BoxDecoration(
              border: Border.all(color: color.withValues(alpha: .8), width: max(1, width * .015)),
              borderRadius: BorderRadius.circular(width * .07),
              gradient: RadialGradient(
                colors: [d.faceAccent.withValues(alpha: .45), d.faceAccent.withValues(alpha: .06)],
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(size: Size.square(width * 0.26), painter: CrownPainter()),
                    Text(card.rankLabel, style: rankStyle(width * 0.32)),
                    Text(card.suit.symbol, style: suitStyle(width * 0.18)),
                  ],
                ),
              ),
            ),
          )
        : card.rank == 14
            ? Text(card.suit.symbol, style: suitStyle(width * 0.62))
            : Text(card.suit.symbol, style: suitStyle(width * 0.48));

    return RepaintBoundary(
      child: Container(
        width: width,
        height: h,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: d.face),
          border: Border.all(color: isTrump ? KC.gold : d.border, width: isTrump ? 2 : 1),
          boxShadow: [
            if (glow) BoxShadow(color: KC.gold.withValues(alpha: 0.75), blurRadius: 22, spreadRadius: 3),
            BoxShadow(color: const Color(0x80000000), blurRadius: width * .14, offset: Offset(0, width * .06)),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: CardFacePainter(d))),
              Positioned(left: width * 0.07, top: width * 0.05, child: corner()),
              Positioned(
                right: width * 0.07,
                bottom: width * 0.05,
                child: Transform.rotate(angle: pi, child: corner()),
              ),
              Center(child: middle),
              if (dimmed) const Positioned.fill(child: ColoredBox(color: Color(0x8C000000))),
            ],
          ),
        ),
      ),
    );
  }
}

/// The back of a card in the equipped (or given) design.
class CardBack extends StatelessWidget {
  const CardBack({super.key, required this.width, this.design});
  final double width;
  final CardDesign? design;

  @override
  Widget build(BuildContext context) {
    final d = design ?? cardDesignById(AppState.I.p.cardDesign);
    return RepaintBoundary(
      child: Container(
        width: width,
        height: width * 1.4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(width * 0.12),
          boxShadow: [BoxShadow(color: const Color(0x80000000), blurRadius: width * .1, offset: Offset(0, width * .04))],
        ),
        child: CustomPaint(painter: CardBackPainter(d)),
      ),
    );
  }
}
