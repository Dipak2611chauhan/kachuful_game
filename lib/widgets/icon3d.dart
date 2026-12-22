import 'package:flutter/material.dart';

import '../theme.dart';
import 'painters.dart';

/// One icon family for the whole app: Phosphor Icons, filled style (MIT licence, font bundled in assets/fonts).
/// Names are semantic, so screens never pick a raw glyph themselves.
class KI {
  static const map = <String, IconData>{
    'home': IconData(0xe2c2, fontFamily: 'PhosphorFill'), // house
    'coin': IconData(0xe78e, fontFamily: 'PhosphorFill'), // coins
    'gift': IconData(0xe276, fontFamily: 'PhosphorFill'), // gift
    'trophy': IconData(0xe67e, fontFamily: 'PhosphorFill'), // trophy
    'gear': IconData(0xe270, fontFamily: 'PhosphorFill'), // gear
    'chat': IconData(0xe16c, fontFamily: 'PhosphorFill'), // chatCircleDots
    'chats': IconData(0xe17e, fontFamily: 'PhosphorFill'), // chatsCircle
    'bell': IconData(0xe0ce, fontFamily: 'PhosphorFill'), // bell
    'user': IconData(0xe4c2, fontFamily: 'PhosphorFill'), // user
    'friends': IconData(0xe68e, fontFamily: 'PhosphorFill'), // usersThree
    'robot': IconData(0xe762, fontFamily: 'PhosphorFill'), // robot
    'globe': IconData(0xe288, fontFamily: 'PhosphorFill'), // globe
    'crown': IconData(0xe614, fontFamily: 'PhosphorFill'), // crown
    'store': IconData(0xe470, fontFamily: 'PhosphorFill'), // storefront
    'cards': IconData(0xe0f8, fontFamily: 'PhosphorFill'), // cards
    'spade': IconData(0xe448, fontFamily: 'PhosphorFill'), // spade
    'heart': IconData(0xe2a8, fontFamily: 'PhosphorFill'), // heart
    'diamond': IconData(0xe1ec, fontFamily: 'PhosphorFill'), // diamond
    'club': IconData(0xe1ba, fontFamily: 'PhosphorFill'), // club
    'timer': IconData(0xed2c, fontFamily: 'PhosphorFill'), // clockCountdown
    'lock': IconData(0xe308, fontFamily: 'PhosphorFill'), // lockSimple
    'check': IconData(0xe182, fontFamily: 'PhosphorBold'), // check
    'close': IconData(0xe4f6, fontFamily: 'PhosphorBold'), // x
    'back': IconData(0xe138, fontFamily: 'PhosphorFill'), // caretLeft
    'next': IconData(0xe13a, fontFamily: 'PhosphorFill'), // caretRight
    'speaker': IconData(0xe44a, fontFamily: 'PhosphorFill'), // speakerHigh
    'mute': IconData(0xe45a, fontFamily: 'PhosphorFill'), // speakerSlash
    'vibrate': IconData(0xe4d8, fontFamily: 'PhosphorFill'), // vibrate
    'bolt': IconData(0xe2de, fontFamily: 'PhosphorFill'), // lightning
    'lang': IconData(0xe4a2, fontFamily: 'PhosphorFill'), // translate
    'rules': IconData(0xe8f2, fontFamily: 'PhosphorFill'), // bookOpenText
    'noads': IconData(0xe3de, fontFamily: 'PhosphorFill'), // prohibit
    'video': IconData(0xe3d2, fontFamily: 'PhosphorFill'), // playCircle
    'sparkle': IconData(0xe6a2, fontFamily: 'PhosphorFill'), // sparkle
    'brush': IconData(0xe6f0, fontFamily: 'PhosphorFill'), // paintBrush
    'copy': IconData(0xe1ca, fontFamily: 'PhosphorBold'), // copy
    'share': IconData(0xe408, fontFamily: 'PhosphorFill'), // shareNetwork
    'whatsapp': IconData(0xe5d0, fontFamily: 'PhosphorFill'), // whatsappLogo
    'send': IconData(0xe396, fontFamily: 'PhosphorFill'), // paperPlaneRight
    'mission': IconData(0xeadc, fontFamily: 'PhosphorFill'), // listChecks
    'chest': IconData(0xede2, fontFamily: 'PhosphorFill'), // treasureChest
    'star': IconData(0xe46a, fontFamily: 'PhosphorFill'), // star
    'target': IconData(0xe47c, fontFamily: 'PhosphorFill'), // target
    'medal': IconData(0xe320, fontFamily: 'PhosphorFill'), // medal
    'history': IconData(0xe1a0, fontFamily: 'PhosphorFill'), // clockCounterClockwise
    'info': IconData(0xe2ce, fontFamily: 'PhosphorFill'), // info
    'warning': IconData(0xe4e0, fontFamily: 'PhosphorFill'), // warning
    'error': IconData(0xe4e2, fontFamily: 'PhosphorFill'), // warningCircle
    'success': IconData(0xe184, fontFamily: 'PhosphorFill'), // checkCircle
    'bag': IconData(0xe416, fontFamily: 'PhosphorFill'), // shoppingBag
    'eye': IconData(0xe220, fontFamily: 'PhosphorFill'), // eye
    'confetti': IconData(0xe81a, fontFamily: 'PhosphorFill'), // confetti
    'fire': IconData(0xe242, fontFamily: 'PhosphorFill'), // fire
    'calendar': IconData(0xe712, fontFamily: 'PhosphorFill'), // calendarCheck
    'reset': IconData(0xe038, fontFamily: 'PhosphorFill'), // arrowCounterClockwise
    'refresh': IconData(0xe094, fontFamily: 'PhosphorFill'), // arrowsClockwise
    'exit': IconData(0xe42a, fontFamily: 'PhosphorFill'), // signOut
    'plus': IconData(0xe3d4, fontFamily: 'PhosphorBold'), // plus
    'palette': IconData(0xe6c8, fontFamily: 'PhosphorFill'), // palette
    'table': IconData(0xe464, fontFamily: 'PhosphorFill'), // squaresFour
    'ranking': IconData(0xed62, fontFamily: 'PhosphorFill'), // ranking
    'chart': IconData(0xe150, fontFamily: 'PhosphorFill'), // chartBar
    'play': IconData(0xe26e, fontFamily: 'PhosphorFill'), // gameController
    'smiley': IconData(0xe436, fontFamily: 'PhosphorFill'), // smiley
    'chip': IconData(0xe594, fontFamily: 'PhosphorFill'), // pokerChip
    'wheel': IconData(0xeb9c, fontFamily: 'PhosphorFill'), // pinwheel
    'seal': IconData(0xe606, fontFamily: 'PhosphorFill'), // sealCheck
    'trash': IconData(0xe4a6, fontFamily: 'PhosphorFill'), // trash
  };

  static IconData of(String name) => map[name] ?? IconData(0xe6a2, fontFamily: 'PhosphorFill'); // sparkle
}

/// Colour pair (light, deep) used for each icon's medallion.
const _tones = <String, (Color, Color)>{
  'coin': (Color(0xFFFFE08A), Color(0xFFC98A12)),
  'video': (Color(0xFFFF7A8A), Color(0xFFC21E3A)),
  'gift': (Color(0xFFFF8FC8), Color(0xFFB5246E)),
  'chest': (Color(0xFFFFC46B), Color(0xFFA8560F)),
  'trophy': (Color(0xFFFFE08A), Color(0xFFB8780E)),
  'star': (Color(0xFFFFE08A), Color(0xFFB8780E)),
  'crown': (Color(0xFFFFE08A), Color(0xFFB8780E)),
  'mission': (Color(0xFF7CC4FF), Color(0xFF2357C4)),
  'globe': (Color(0xFF6FE3FF), Color(0xFF1667B8)),
  'friends': (Color(0xFFC3A1FF), Color(0xFF6334C9)),
  'robot': (Color(0xFF79F2CF), Color(0xFF0E8A6A)),
  'wheel': (Color(0xFFFFB067), Color(0xFFCB4E12)),
  'bag': (Color(0xFF8CF5B0), Color(0xFF14894A)),
  'store': (Color(0xFF8CF5B0), Color(0xFF14894A)),
  'cards': (Color(0xFFFF9CAD), Color(0xFFB21B45)),
  'table': (Color(0xFF7DF0B8), Color(0xFF0F7A52)),
  'palette': (Color(0xFF7DF0B8), Color(0xFF0F7A52)),
  'chat': (Color(0xFF7CC4FF), Color(0xFF2357C4)),
  'bell': (Color(0xFFFFC46B), Color(0xFFB8620E)),
  'history': (Color(0xFFB8C2D9), Color(0xFF4A5670)),
  'gear': (Color(0xFFC9CEDA), Color(0xFF545B6E)),
  'lock': (Color(0xFFC9CEDA), Color(0xFF545B6E)),
  'speaker': (Color(0xFF7CC4FF), Color(0xFF2357C4)),
  'vibrate': (Color(0xFFFFB067), Color(0xFFCB4E12)),
  'bolt': (Color(0xFFFFE08A), Color(0xFFC98A12)),
  'lang': (Color(0xFF6FE3FF), Color(0xFF1667B8)),
  'rules': (Color(0xFFC3A1FF), Color(0xFF6334C9)),
  'noads': (Color(0xFFFF7A8A), Color(0xFFC21E3A)),
  'fire': (Color(0xFFFFB067), Color(0xFFCB4E12)),
  'ranking': (Color(0xFFFFE08A), Color(0xFFB8780E)),
  'user': (Color(0xFFC3A1FF), Color(0xFF6334C9)),
};

/// A plain glyph from the icon family.
class AppIcon extends StatelessWidget {
  const AppIcon(this.name, {super.key, this.size = 22, this.color});
  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(KI.of(name), size: size, color: color ?? KC.ink);
}

/// The painted gold coin used for every amount of coins.
class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 22});
  final double size;
  @override
  Widget build(BuildContext context) =>
      SizedBox.square(dimension: size, child: CustomPaint(painter: CoinPainter()));
}

/// A round, glossy medallion with an icon in it. Used for menu tiles, sheet headers and rewards.
/// (Kept under its old name so older call sites keep working.)
class Icon3D extends StatelessWidget {
  const Icon3D(this.name, {super.key, this.size = 44});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (name == 'coin') return CoinIcon(size: size * .92);
    final (light, deep) = _tones[name] ?? (KC.gold2, KC.goldDeep);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, deep],
        ),
        boxShadow: [
          BoxShadow(color: deep.withValues(alpha: .45), blurRadius: size * .3, offset: Offset(0, size * .08)),
        ],
      ),
      child: Container(
        margin: EdgeInsets.all(size * .045),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(light, deep, .25)!, deep],
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          KI.of(name),
          size: size * .52,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black.withValues(alpha: .3), blurRadius: 4, offset: const Offset(0, 1.5))],
        ),
      ),
    );
  }
}
