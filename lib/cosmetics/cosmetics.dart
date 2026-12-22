import 'dart:math';

import 'package:flutter/material.dart';

/// ===================================================================
/// Cosmetic items: card designs and table themes.
/// They only change how things look. Card values, suits and rules never change.
/// ===================================================================

enum BackPattern { lattice, crown, diamonds, facets, minimal, neonGrid, waves, mandala, diyas, holo }

enum FacePattern { none, frame, mandala, sparkle, holo, neon }

class CardDesign {
  const CardDesign({
    required this.id,
    required this.price,
    required this.face,
    required this.redInk,
    required this.blackInk,
    required this.border,
    required this.back,
    required this.backColors,
    required this.backAccent,
    this.facePattern = FacePattern.none,
    this.faceAccent = const Color(0xFFF7C948),
    this.minLevel = 0,
    this.glowInk = false,
    this.tag,
  });

  final String id;
  final int price;
  final List<Color> face; // face gradient (top-left to bottom-right)
  final Color redInk, blackInk, border, faceAccent;
  final FacePattern facePattern;
  final BackPattern back;
  final List<Color> backColors;
  final Color backAccent;
  final int minLevel; // unlock requirement besides coins
  final bool glowInk;
  final String? tag; // 'new', 'festival', 'limited'

  Color ink(bool red) => red ? redInk : blackInk;
}

const kCardDesigns = <CardDesign>[
  CardDesign(
    id: 'classic',
    price: 0,
    face: [Color(0xFFFFFEF8), Color(0xFFF7EFDC), Color(0xFFEBDDBD)],
    redInk: Color(0xFFD7193A),
    blackInk: Color(0xFF17131A),
    border: Color(0x22000000),
    back: BackPattern.lattice,
    backColors: [Color(0xFF138A55), Color(0xFF0B4636)],
    backAccent: Color(0xFFF7C948),
  ),
  CardDesign(
    id: 'royal',
    price: 1500,
    face: [Color(0xFFFFF9E6), Color(0xFFF8E7B8), Color(0xFFE9CC86)],
    redInk: Color(0xFFB3122E),
    blackInk: Color(0xFF2A1A06),
    border: Color(0xFFC9921E),
    faceAccent: Color(0xFFC9921E),
    facePattern: FacePattern.frame,
    back: BackPattern.crown,
    backColors: [Color(0xFF7A1430), Color(0xFF3A0716)],
    backAccent: Color(0xFFF7C948),
  ),
  CardDesign(
    id: 'black',
    price: 3000,
    face: [Color(0xFF2A2430), Color(0xFF17131C), Color(0xFF0D0A10)],
    redInk: Color(0xFFFF4D6A),
    blackInk: Color(0xFFF7C948),
    border: Color(0xFFB9821C),
    faceAccent: Color(0xFFF7C948),
    facePattern: FacePattern.frame,
    back: BackPattern.diamonds,
    backColors: [Color(0xFF1A161E), Color(0xFF060508)],
    backAccent: Color(0xFFE8B84A),
  ),
  CardDesign(
    id: 'diamond',
    price: 6000,
    face: [Color(0xFFFFFFFF), Color(0xFFEAF4FF), Color(0xFFD3E6FA)],
    redInk: Color(0xFFD11A4A),
    blackInk: Color(0xFF14254A),
    border: Color(0xFF8CC8F5),
    faceAccent: Color(0xFF6FB6F0),
    facePattern: FacePattern.sparkle,
    back: BackPattern.facets,
    backColors: [Color(0xFF2B6CD9), Color(0xFF0B2563)],
    backAccent: Color(0xFFBFE6FF),
  ),
  CardDesign(
    id: 'minimal',
    price: 800,
    face: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0xFFF1F1F3)],
    redInk: Color(0xFFE5484D),
    blackInk: Color(0xFF1C1C21),
    border: Color(0xFFDADAE0),
    back: BackPattern.minimal,
    backColors: [Color(0xFFF4F4F6), Color(0xFFE2E2E8)],
    backAccent: Color(0xFF1C1C21),
  ),
  CardDesign(
    id: 'neon',
    price: 4000,
    face: [Color(0xFF1B1540), Color(0xFF120D2E), Color(0xFF0A0720)],
    redInk: Color(0xFFFF3DA5),
    blackInk: Color(0xFF3DF2FF),
    border: Color(0xFF8A5CFF),
    faceAccent: Color(0xFF8A5CFF),
    facePattern: FacePattern.neon,
    glowInk: true,
    back: BackPattern.neonGrid,
    backColors: [Color(0xFF1B0F3F), Color(0xFF07041A)],
    backAccent: Color(0xFFFF3DA5),
  ),
  CardDesign(
    id: 'gradient',
    price: 2500,
    face: [Color(0xFFFFFFFF), Color(0xFFF3EEFF), Color(0xFFE6DCFF)],
    redInk: Color(0xFFE8336B),
    blackInk: Color(0xFF2C1D5E),
    border: Color(0xFFB9A2FF),
    back: BackPattern.waves,
    backColors: [Color(0xFF7B3FF2), Color(0xFFFF7A59)],
    backAccent: Color(0xFFFFFFFF),
    tag: 'new',
  ),
  CardDesign(
    id: 'indian',
    price: 3500,
    face: [Color(0xFFFFF6E3), Color(0xFFFCE7C2), Color(0xFFF3CF93)],
    redInk: Color(0xFFC0161F),
    blackInk: Color(0xFF3A1A06),
    border: Color(0xFFD9822B),
    faceAccent: Color(0xFFD9822B),
    facePattern: FacePattern.mandala,
    back: BackPattern.mandala,
    backColors: [Color(0xFFB3141F), Color(0xFF5E0710)],
    backAccent: Color(0xFFFFC94D),
  ),
  CardDesign(
    id: 'festival',
    price: 5000,
    face: [Color(0xFFFFF8EC), Color(0xFFFFEBD0), Color(0xFFFFD9A8)],
    redInk: Color(0xFFD4142F),
    blackInk: Color(0xFF3A1556),
    border: Color(0xFFFF9F1C),
    faceAccent: Color(0xFFFF9F1C),
    facePattern: FacePattern.sparkle,
    back: BackPattern.diyas,
    backColors: [Color(0xFF4A1A7A), Color(0xFF1C0838)],
    backAccent: Color(0xFFFFB627),
    tag: 'festival',
  ),
  CardDesign(
    id: 'limited',
    price: 9999,
    minLevel: 5,
    face: [Color(0xFFFFFFFF), Color(0xFFF5F0FF), Color(0xFFEFF8FF)],
    redInk: Color(0xFFD4145A),
    blackInk: Color(0xFF111827),
    border: Color(0xFFB794F6),
    faceAccent: Color(0xFF7DD3FC),
    facePattern: FacePattern.holo,
    back: BackPattern.holo,
    backColors: [Color(0xFF0F0A1A), Color(0xFF050308)],
    backAccent: Color(0xFFFFFFFF),
    tag: 'limited',
  ),
];

CardDesign cardDesignById(String id) => kCardDesigns.firstWhere((d) => d.id == id, orElse: () => kCardDesigns.first);

// ---------------- table themes ----------------

enum FeltPattern { none, velvet, neon, wood, mandala, diamond, festival, pinstripe, casino }

class TableTheme {
  const TableTheme({
    required this.id,
    required this.price,
    required this.felt,
    required this.rim,
    required this.line,
    required this.accent,
    this.pattern = FeltPattern.none,
    this.tag,
  });
  final String id;
  final int price;
  final List<Color> felt; // centre, middle, edge
  final List<Color> rim; // rim gradient
  final Color line; // inner gold line and table markings
  final Color accent; // page glow and highlights
  final FeltPattern pattern;
  final String? tag;
}

const kWoodRim = [Color(0xFF8A5426), Color(0xFF3B1C08), Color(0xFF6B3A17), Color(0xFF2A1205), Color(0xFF7A4A20)];
const kGoldRim = [Color(0xFFFFE6A3), Color(0xFF9A6A14), Color(0xFF4E3208), Color(0xFFE9B54A), Color(0xFF7A520E)];
const kBlackRim = [Color(0xFF3A3540), Color(0xFF0E0C11), Color(0xFF2A2630), Color(0xFF09080B), Color(0xFF34303A)];

const kTableThemes = <TableTheme>[
  TableTheme(
    id: 'velvet',
    price: 0,
    felt: [Color(0xFF9A2147), Color(0xFF6E1533), Color(0xFF2E0716)],
    rim: kWoodRim,
    line: Color(0xFFF7C948),
    accent: Color(0xFF8A1C3E),
    pattern: FeltPattern.velvet,
  ),
  TableTheme(
    id: 'casino',
    price: 1000,
    felt: [Color(0xFF1FA463), Color(0xFF117A47), Color(0xFF053520)],
    rim: kWoodRim,
    line: Color(0xFFF7E3A1),
    accent: Color(0xFF117A47),
    pattern: FeltPattern.casino,
  ),
  TableTheme(
    id: 'blue',
    price: 1500,
    felt: [Color(0xFF2F6FD6), Color(0xFF1A4AA0), Color(0xFF0A1E4D)],
    rim: kGoldRim,
    line: Color(0xFFFFE39A),
    accent: Color(0xFF1A4AA0),
    pattern: FeltPattern.velvet,
  ),
  TableTheme(
    id: 'blackgold',
    price: 3000,
    felt: [Color(0xFF2B2630), Color(0xFF17141B), Color(0xFF070609)],
    rim: kGoldRim,
    line: Color(0xFFF7C948),
    accent: Color(0xFF3A2A10),
    pattern: FeltPattern.diamond,
  ),
  TableTheme(
    id: 'neon',
    price: 3500,
    felt: [Color(0xFF3B1A7A), Color(0xFF220E4E), Color(0xFF0B0420)],
    rim: kBlackRim,
    line: Color(0xFFFF3DA5),
    accent: Color(0xFF5B21B6),
    pattern: FeltPattern.neon,
  ),
  TableTheme(
    id: 'wood',
    price: 2500,
    felt: [Color(0xFFB07A45), Color(0xFF8A5528), Color(0xFF4A2A10)],
    rim: [Color(0xFF4A2A10), Color(0xFF1E0F04), Color(0xFF3A1E08), Color(0xFF140A02), Color(0xFF4A2A10)],
    line: Color(0xFFFFE0A8),
    accent: Color(0xFF6B3A17),
    pattern: FeltPattern.wood,
  ),
  TableTheme(
    id: 'dark',
    price: 1000,
    felt: [Color(0xFF2C3440), Color(0xFF1B2029), Color(0xFF0B0D12)],
    rim: kBlackRim,
    line: Color(0xFF7DD3FC),
    accent: Color(0xFF1E293B),
    pattern: FeltPattern.pinstripe,
  ),
  TableTheme(
    id: 'indian',
    price: 4000,
    felt: [Color(0xFFE0712A), Color(0xFFB3461A), Color(0xFF4E1606)],
    rim: kGoldRim,
    line: Color(0xFFFFD36B),
    accent: Color(0xFFB3461A),
    pattern: FeltPattern.mandala,
  ),
  TableTheme(
    id: 'diamond',
    price: 7500,
    felt: [Color(0xFF7FC8F8), Color(0xFF3C8FD8), Color(0xFF0D2E62)],
    rim: [Color(0xFFFFFFFF), Color(0xFF9FB6CC), Color(0xFF4A5D72), Color(0xFFE6F2FF), Color(0xFF7D93AA)],
    line: Color(0xFFFFFFFF),
    accent: Color(0xFF1F5FA8),
    pattern: FeltPattern.diamond,
  ),
  TableTheme(
    id: 'festival',
    price: 5000,
    felt: [Color(0xFF6A2BB0), Color(0xFF451A7E), Color(0xFF1A0838)],
    rim: kGoldRim,
    line: Color(0xFFFFB627),
    accent: Color(0xFF451A7E),
    pattern: FeltPattern.festival,
    tag: 'festival',
  ),
];

TableTheme tableThemeById(String id) => kTableThemes.firstWhere((d) => d.id == id, orElse: () => kTableThemes.first);

// ===================================================================
// Painters
// ===================================================================

/// Draws the pattern on the back of a card.
class CardBackPainter extends CustomPainter {
  CardBackPainter(this.d);
  final CardDesign d;

  @override
  void paint(Canvas canvas, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.width * .12));
    canvas.save();
    canvas.clipRRect(r);
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: d.backColors,
        ).createShader(Offset.zero & s),
    );
    final a = d.backAccent;
    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(.6, s.width * .012)
      ..color = a.withValues(alpha: .35);
    final c = s.center(Offset.zero);
    switch (d.back) {
      case BackPattern.lattice:
        final step = s.width / 7;
        for (var x = -s.height; x < s.width + s.height; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x + s.height, s.height), thin);
          canvas.drawLine(Offset(x, s.height), Offset(x + s.height, 0), thin);
        }
        canvas.drawCircle(c, s.width * .18, Paint()..color = a.withValues(alpha: .35));
      case BackPattern.crown:
        for (var i = 0; i < 24; i++) {
          final ang = i * pi / 12;
          canvas.drawLine(c, c + Offset(cos(ang), sin(ang)) * s.height, thin..color = a.withValues(alpha: .18));
        }
        _crown(canvas, c, s.width * .42, a);
      case BackPattern.diamonds:
        final step = s.width / 5;
        final p = Paint()..color = a.withValues(alpha: .16);
        for (var y = 0.0; y < s.height + step; y += step) {
          for (var x = 0.0; x < s.width + step; x += step) {
            final o = Offset(x + ((y / step).round().isOdd ? step / 2 : 0), y);
            canvas.drawPath(_diamond(o, step * .32), p);
          }
        }
        canvas.drawPath(_diamond(c, s.width * .22), Paint()..color = a);
        canvas.drawPath(_diamond(c, s.width * .13), Paint()..color = d.backColors.last);
      case BackPattern.facets:
        final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = a.withValues(alpha: .4);
        for (var i = 0; i < 9; i++) {
          canvas.drawLine(Offset(s.width * i / 8, 0), c, p);
          canvas.drawLine(Offset(s.width * i / 8, s.height), c, p);
        }
        canvas.drawPath(_diamond(c, s.width * .26), Paint()..color = a.withValues(alpha: .9));
        canvas.drawPath(_diamond(c, s.width * .16), Paint()..color = Colors.white);
      case BackPattern.minimal:
        canvas.drawCircle(c, s.width * .2, thin..color = a.withValues(alpha: .8)..strokeWidth = s.width * .025);
        canvas.drawCircle(c, s.width * .05, Paint()..color = a.withValues(alpha: .8));
      case BackPattern.neonGrid:
        final p = Paint()..strokeWidth = 1..color = const Color(0xFF3DF2FF).withValues(alpha: .35);
        final step = s.width / 6;
        for (var x = 0.0; x <= s.width; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x, s.height), p);
        }
        for (var y = 0.0; y <= s.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(s.width, y), p);
        }
        final glow = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * .04
          ..color = a
          ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);
        canvas.drawPath(_diamond(c, s.width * .24), glow);
      case BackPattern.waves:
        final p = Paint()..style = PaintingStyle.stroke..strokeWidth = s.width * .02..color = a.withValues(alpha: .35);
        for (var k = 0; k < 9; k++) {
          final path = Path();
          final y0 = s.height * k / 8;
          path.moveTo(0, y0);
          for (var x = 0.0; x <= s.width; x += 2) {
            path.lineTo(x, y0 + sin(x / s.width * 2 * pi + k) * s.width * .06);
          }
          canvas.drawPath(path, p);
        }
        canvas.drawCircle(c, s.width * .16, Paint()..color = a.withValues(alpha: .85));
      case BackPattern.mandala:
        _mandala(canvas, c, s.width * .44, a);
        _mandala(canvas, Offset.zero, s.width * .3, a.withValues(alpha: .5));
        _mandala(canvas, Offset(s.width, s.height), s.width * .3, a.withValues(alpha: .5));
      case BackPattern.diyas:
        final rnd = Random(7);
        for (var i = 0; i < 26; i++) {
          final o = Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height);
          _star(canvas, o, s.width * (.02 + rnd.nextDouble() * .03), a.withValues(alpha: .7));
        }
        _diya(canvas, c, s.width * .28, a);
      case BackPattern.holo:
        canvas.drawRect(
          Offset.zero & s,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0x00FFFFFF), Color(0x55FF6AD5), Color(0x55C774E8), Color(0x55AD8CFF), Color(0x558795E8), Color(0x5594D0FF), Color(0x00FFFFFF)],
            ).createShader(Offset.zero & s),
        );
        _star(canvas, c, s.width * .2, Colors.white);
    }
    canvas.restore();
    // frame
    final inset = s.width * .07;
    canvas.drawRRect(
      RRect.fromRectAndRadius((Offset.zero & s).deflate(inset), Radius.circular(s.width * .07)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(.8, s.width * .015)
        ..color = a.withValues(alpha: .6),
    );
  }

  @override
  bool shouldRepaint(CardBackPainter old) => old.d.id != d.id;
}

/// Pattern on the face of a card (behind the pips).
class CardFacePainter extends CustomPainter {
  CardFacePainter(this.d);
  final CardDesign d;

  @override
  void paint(Canvas canvas, Size s) {
    final a = d.faceAccent;
    switch (d.facePattern) {
      case FacePattern.none:
        break;
      case FacePattern.frame:
        final inset = s.width * .06;
        canvas.drawRRect(
          RRect.fromRectAndRadius((Offset.zero & s).deflate(inset), Radius.circular(s.width * .06)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(.8, s.width * .014)
            ..color = a.withValues(alpha: .7),
        );
      case FacePattern.mandala:
        _mandala(canvas, s.center(Offset.zero), s.width * .46, a.withValues(alpha: .16));
      case FacePattern.sparkle:
        final rnd = Random(3);
        for (var i = 0; i < 9; i++) {
          _star(canvas, Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height), s.width * .03,
              a.withValues(alpha: .35));
        }
      case FacePattern.holo:
        canvas.drawRect(
          Offset.zero & s,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0x00FFFFFF), Color(0x26FF6AD5), Color(0x26AD8CFF), Color(0x2694D0FF), Color(0x00FFFFFF)],
            ).createShader(Offset.zero & s),
        );
      case FacePattern.neon:
        final inset = s.width * .06;
        canvas.drawRRect(
          RRect.fromRectAndRadius((Offset.zero & s).deflate(inset), Radius.circular(s.width * .06)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(1, s.width * .02)
            ..color = a
            ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2),
        );
    }
  }

  @override
  bool shouldRepaint(CardFacePainter old) => old.d.id != d.id;
}

/// Draws the felt: colour, texture and markings.
class FeltPainter extends CustomPainter {
  FeltPainter(this.t, {this.radius = 0});
  final TableTheme t;
  final double radius;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -.2),
          radius: .9,
          colors: t.felt,
          stops: const [0, .5, 1],
        ).createShader(rect),
    );
    final c = s.center(Offset.zero);
    final m = min(s.width, s.height);
    switch (t.pattern) {
      case FeltPattern.none:
        break;
      case FeltPattern.velvet:
      case FeltPattern.casino:
        final rnd = Random(11);
        final p = Paint()..color = Colors.white.withValues(alpha: .025);
        for (var i = 0; i < 900; i++) {
          canvas.drawCircle(Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height), .8, p);
        }
        if (t.pattern == FeltPattern.casino) {
          canvas.drawOval(
            Rect.fromCenter(center: c, width: s.width * .72, height: s.height * .62),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4
              ..color = t.line.withValues(alpha: .25),
          );
        }
      case FeltPattern.neon:
        final p = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = t.line.withValues(alpha: .55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);
        canvas.drawOval(Rect.fromCenter(center: c, width: s.width * .78, height: s.height * .66), p);
        final g = Paint()..strokeWidth = 1..color = const Color(0xFF3DF2FF).withValues(alpha: .08);
        for (var x = 0.0; x < s.width; x += 22) {
          canvas.drawLine(Offset(x, 0), Offset(x, s.height), g);
        }
        for (var y = 0.0; y < s.height; y += 22) {
          canvas.drawLine(Offset(0, y), Offset(s.width, y), g);
        }
      case FeltPattern.wood:
        final rnd = Random(5);
        for (var i = 0; i < 60; i++) {
          final y = rnd.nextDouble() * s.height;
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x <= s.width; x += 12) {
            path.lineTo(x, y + sin(x / 60 + i) * 3);
          }
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = .8 + rnd.nextDouble()
              ..color = Colors.black.withValues(alpha: .07 + rnd.nextDouble() * .06),
          );
        }
      case FeltPattern.mandala:
        _mandala(canvas, c, m * .42, t.line.withValues(alpha: .13));
      case FeltPattern.diamond:
        final step = 26.0;
        final p = Paint()..style = PaintingStyle.stroke..strokeWidth = .8..color = t.line.withValues(alpha: .06);
        for (var x = -s.height; x < s.width + s.height; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x + s.height, s.height), p);
          canvas.drawLine(Offset(x, s.height), Offset(x + s.height, 0), p);
        }
      case FeltPattern.festival:
        final rnd = Random(9);
        for (var i = 0; i < 60; i++) {
          _star(canvas, Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height), 1.5 + rnd.nextDouble() * 2.5,
              t.line.withValues(alpha: .18 + rnd.nextDouble() * .25));
        }
        _mandala(canvas, c, m * .3, t.line.withValues(alpha: .1));
      case FeltPattern.pinstripe:
        final p = Paint()..strokeWidth = 1..color = Colors.white.withValues(alpha: .035);
        for (var x = 0.0; x < s.width; x += 10) {
          canvas.drawLine(Offset(x, 0), Offset(x, s.height), p);
        }
    }
    // centre ring
    canvas.drawCircle(
      c,
      m * .2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = t.line.withValues(alpha: .16),
    );
    // soft inner shadow at the edges
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: .75,
          colors: [Colors.transparent, Colors.black.withValues(alpha: .38)],
          stops: const [.62, 1],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(FeltPainter old) => old.t.id != t.id || old.radius != radius;
}

// ---------------- shape helpers ----------------

Path _diamond(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r)
  ..lineTo(c.dx + r * .72, c.dy)
  ..lineTo(c.dx, c.dy + r)
  ..lineTo(c.dx - r * .72, c.dy)
  ..close();

void _star(Canvas canvas, Offset c, double r, Color color) {
  final p = Path();
  for (var i = 0; i < 8; i++) {
    final rr = i.isEven ? r : r * .35;
    final a = i * pi / 4 - pi / 2;
    final o = c + Offset(cos(a), sin(a)) * rr;
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  p.close();
  canvas.drawPath(p, Paint()..color = color);
}

void _mandala(Canvas canvas, Offset c, double r, Color color) {
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = max(.8, r * .025)
    ..color = color;
  for (final k in [1.0, .72, .45]) {
    canvas.drawCircle(c, r * k * .55, p);
  }
  for (var i = 0; i < 16; i++) {
    final a = i * pi / 8;
    final tip = c + Offset(cos(a), sin(a)) * r;
    final l = c + Offset(cos(a - .2), sin(a - .2)) * r * .55;
    final rr = c + Offset(cos(a + .2), sin(a + .2)) * r * .55;
    final petal = Path()
      ..moveTo(l.dx, l.dy)
      ..quadraticBezierTo(tip.dx, tip.dy, rr.dx, rr.dy);
    canvas.drawPath(petal, p);
  }
  canvas.drawCircle(c, r * .08, Paint()..color = color);
}

void _crown(Canvas canvas, Offset c, double w, Color color) {
  final h = w * .7;
  final l = c.dx - w / 2, t = c.dy - h / 2;
  final p = Path()
    ..moveTo(l, t + h)
    ..lineTo(l + w * .06, t + h * .25)
    ..lineTo(l + w * .3, t + h * .55)
    ..lineTo(l + w * .5, t)
    ..lineTo(l + w * .7, t + h * .55)
    ..lineTo(l + w * .94, t + h * .25)
    ..lineTo(l + w, t + h)
    ..close();
  canvas.drawPath(p, Paint()..color = color);
  canvas.drawRect(Rect.fromLTWH(l, t + h * .92, w, h * .16), Paint()..color = color);
}

void _diya(Canvas canvas, Offset c, double w, Color color) {
  final bowl = Path()
    ..moveTo(c.dx - w / 2, c.dy)
    ..quadraticBezierTo(c.dx, c.dy + w * .6, c.dx + w / 2, c.dy)
    ..close();
  canvas.drawPath(bowl, Paint()..color = color);
  final flame = Path()
    ..moveTo(c.dx, c.dy - w * .7)
    ..quadraticBezierTo(c.dx + w * .2, c.dy - w * .2, c.dx, c.dy - w * .05)
    ..quadraticBezierTo(c.dx - w * .2, c.dy - w * .2, c.dx, c.dy - w * .7);
  canvas.drawPath(
      flame,
      Paint()
        ..color = const Color(0xFFFFE27A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3));
}
