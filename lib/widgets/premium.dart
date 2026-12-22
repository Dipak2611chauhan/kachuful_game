import 'dart:math';

import 'package:flutter/material.dart';

import '../cosmetics/cosmetics.dart';
import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'icon3d.dart';
import 'painters.dart';

export 'icon3d.dart' show AppIcon, CoinIcon, Icon3D, KI;

/// ===================================================================
/// Shared components built on the design tokens in theme.dart.
/// ===================================================================

/// Shrinks slightly while pressed. Every tappable surface uses it, so taps feel the same everywhere.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.onTap, this.sound = 'tap', this.scale = .96, this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String? sound;
  final double scale;
  final String? label;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false, _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    // Pressed: shrink. Hovered with a mouse: lift slightly (not under reduced motion).
    final scale = _down ? widget.scale : (_hover && !KMotion.reduce ? 1.025 : 1.0);
    final w = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTap: enabled
          ? () {
              if (widget.sound != null) AppState.I.sfx(widget.sound!);
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: scale,
        duration: KMotion.d(_down ? 90 : 160),
        curve: KMotion.curve,
        child: widget.child,
      ),
    );
    return Semantics(
      container: true,
      button: enabled,
      label: widget.label,
      onTap: enabled ? widget.onTap : null,
      excludeSemantics: widget.label != null,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: enabled ? (_) => setState(() => _hover = true) : null,
        onExit: enabled ? (_) => setState(() => _hover = false) : null,
        child: w,
      ),
    );
  }
}

/// Gold crown drawn in code.
class CrownIcon extends StatelessWidget {
  const CrownIcon({super.key, this.size = 48});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size, child: CustomPaint(painter: CrownPainter()));
}

/// Headline in metallic gold.
class GoldText extends StatelessWidget {
  const GoldText(this.text, {super.key, this.size = 28, this.letterSpacing = 0, this.align = TextAlign.center});
  final String text;
  final double size;
  final double letterSpacing;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final style = display(size, height: 1.05).copyWith(letterSpacing: letterSpacing);
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (r) => KC.textGold.createShader(r),
      child: Text(text, textAlign: align, style: style.copyWith(color: Colors.white)),
    );
  }
}

enum KVariant { primary, secondary, success, danger, ghost }

/// The one button of the app, in five variants.
class KButton extends StatelessWidget {
  const KButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = KVariant.primary,
    this.icon,
    this.leading,
    this.size = 'md',
    this.expand = true,
  });
  final String label;
  final VoidCallback? onTap;
  final KVariant variant;
  final String? icon;
  final Widget? leading;
  final String size; // sm, md, lg
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final h = switch (size) { 'sm' => 40.0, 'lg' => 60.0, _ => 52.0 };
    final fs = switch (size) { 'sm' => 14.5, 'lg' => 20.0, _ => 17.0 };
    final off = onTap == null;
    Gradient? g;
    Color fg;
    Color? bg;
    Border? border;
    List<BoxShadow> sh = const [];
    switch (variant) {
      case KVariant.primary:
        g = KC.goldGradient;
        fg = KC.goldInk;
        sh = [...KShadow.sm, BoxShadow(color: KC.gold.withValues(alpha: .28), blurRadius: 18, offset: const Offset(0, 6))];
      case KVariant.success:
        g = KC.greenGradient;
        fg = Colors.white;
        sh = [...KShadow.sm, BoxShadow(color: KC.success.withValues(alpha: .25), blurRadius: 16, offset: const Offset(0, 6))];
      case KVariant.danger:
        g = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF7489), Color(0xFFD3203F)],
        );
        fg = Colors.white;
        sh = KShadow.sm;
      case KVariant.secondary:
        g = null;
        bg = KC.surface2;
        fg = KC.gold2;
        border = Border.all(color: KC.strokeStrong, width: 1.2);
      case KVariant.ghost:
        g = null;
        bg = Colors.transparent;
        fg = KC.mute;
    }
    if (off) {
      g = KC.greyGradient;
      fg = KC.dim;
      sh = const [];
      border = null;
    }
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 8)],
        if (icon != null) ...[AppIcon(icon!, size: fs + 3, color: fg), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: display(fs, color: fg, height: 1),
          ),
        ),
      ],
    );
    final box = Container(
      height: KT.sz(h),
      width: expand ? double.infinity : null,
      padding: EdgeInsets.symmetric(horizontal: size == 'sm' ? 14 : 20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: g,
        color: g == null ? bg : null,
        borderRadius: BorderRadius.circular(KR.pill),
        border: border,
        boxShadow: sh,
      ),
      foregroundDecoration: g != null && !off
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(KR.pill),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
              ),
            )
          : null,
      child: content,
    );
    return PressScale(onTap: onTap, label: label, child: box);
  }
}

/// Primary action (gold).
class GoldButton extends StatelessWidget {
  const GoldButton({super.key, required this.label, required this.onTap, this.icon, this.big = false});
  final String label;
  final VoidCallback? onTap;
  final Widget? icon;
  final bool big;
  @override
  Widget build(BuildContext context) =>
      KButton(label: label, onTap: onTap, leading: icon, size: big ? 'lg' : 'md');
}

/// Secondary action (outlined).
class OutlineGoldButton extends StatelessWidget {
  const OutlineGoldButton({super.key, required this.label, required this.onTap, this.icon});
  final String label;
  final VoidCallback? onTap;
  final Widget? icon;
  @override
  Widget build(BuildContext context) =>
      KButton(label: label, onTap: onTap, leading: icon, variant: KVariant.secondary);
}

/// Small green action, used inside rows (claim, buy, watch).
class GreenButton extends StatelessWidget {
  const GreenButton({super.key, required this.child, required this.onTap, this.grey = false, this.pad});
  final Widget child;
  final VoidCallback? onTap;
  final bool grey;
  final EdgeInsets? pad;

  @override
  Widget build(BuildContext context) {
    final off = grey || onTap == null;
    return PressScale(
      onTap: off ? null : onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: KT.sz(40), minWidth: 64),
        padding: pad ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: off ? KC.greyGradient : KC.greenGradient,
          borderRadius: BorderRadius.circular(KR.pill),
          boxShadow: off ? null : KShadow.sm,
        ),
        child: DefaultTextStyle(
          style: display(15, color: off ? KC.dim : Colors.white, height: 1),
          child: IconTheme(data: IconThemeData(color: off ? KC.dim : Colors.white, size: 18), child: child),
        ),
      ),
    );
  }
}

/// A raised surface: the base for cards, rows and panels.
class GoldFrame extends StatelessWidget {
  const GoldFrame({
    super.key,
    required this.child,
    this.radius = KR.lg,
    this.padding = const EdgeInsets.all(14),
    this.colors,
    this.highlight = false,
  });
  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final List<Color>? colors;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: colors != null
            ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors!)
            : KC.surfaceGradient,
        border: Border.all(color: highlight ? KC.gold : KC.stroke, width: highlight ? 1.5 : 1),
        boxShadow: highlight ? [...KShadow.md, ...KShadow.glow(KC.gold, .25)] : KShadow.md,
      ),
      child: child,
    );
  }
}

/// Small round button for headers (back, close, settings).
class FrameIconButton extends StatelessWidget {
  const FrameIconButton({super.key, required this.icon, required this.onTap, this.label, this.badge = 0});
  final String icon;
  final VoidCallback onTap;
  final String? label;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final s = KT.sz(42);
    return PressScale(
      onTap: onTap,
      label: label ?? icon,
      child: SizedBox(
        width: s + 6,
        height: s + 6,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KC.surface2.withValues(alpha: .9),
                border: Border.all(color: KC.stroke),
                boxShadow: KShadow.sm,
              ),
              alignment: Alignment.center,
              child: AppIcon(icon, size: s * .48, color: KC.gold2),
            ),
            if (badge > 0) Positioned(top: -2, right: -2, child: KBadge(count: badge)),
          ],
        ),
      ),
    );
  }
}

/// Little information chip (round, trump, entry).
class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.child, this.highlight = false});
  final Widget child;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: KT.sz(11), vertical: KT.sz(6)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KR.pill),
        color: highlight ? KC.gold.withValues(alpha: .16) : const Color(0x8C0C0711),
        border: Border.all(color: highlight ? KC.gold.withValues(alpha: .7) : KC.stroke),
      ),
      child: DefaultTextStyle(
        style: body(12.5, weight: FontWeight.w600, color: highlight ? KC.gold2 : KC.ink),
        child: child,
      ),
    );
  }
}

/// Round player picture with initial, turn ring and dealer chip.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.name,
    required this.color,
    this.size = 44,
    this.active = false,
    this.dealer = false,
    this.online,
  });
  final String name;
  final Color color;
  final double size;
  final bool active;
  final bool dealer;

  /// Shows a green (online) or grey (offline) presence dot when set.
  final bool? online;

  @override
  Widget build(BuildContext context) {
    final letter = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    final circle = AnimatedContainer(
      duration: KMotion.base,
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: EdgeInsets.all(size * .05),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: active
            ? KC.goldGradient
            : const LinearGradient(colors: [Color(0xFF4A3A52), Color(0xFF231829)]),
        boxShadow: [
          ...KShadow.sm,
          if (active) BoxShadow(color: KC.gold.withValues(alpha: .6), blurRadius: 16, spreadRadius: 1),
        ],
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, .35)!, Color.lerp(color, Colors.black, .25)!],
          ),
        ),
        child: Text(letter, style: display(size * .42 / KT.scale, color: const Color(0xFF2A1406), height: 1)),
      ),
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          circle,
          if (online != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Semantics(
                label: online! ? t('onlineNow') : t('offline'),
                child: Container(
                  width: max(10, size * .28),
                  height: max(10, size * .28),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: online! ? KC.success : KC.dim,
                    border: Border.all(color: KC.surface, width: 2),
                  ),
                ),
              ),
            ),
          if (dealer)
            Positioned(
              right: -size * .1,
              bottom: -size * .06,
              child: Container(
                width: size * .4,
                height: size * .4,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: KC.goldDeep, width: 1.5),
                  boxShadow: KShadow.sm,
                ),
                child: Text('D', style: display(size * .22 / KT.scale, color: KC.goldInk, height: 1)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Segmented control with a sliding gold thumb.
class Seg extends StatelessWidget {
  const Seg({super.key, required this.labels, required this.selected, required this.onChanged, this.subs});
  final List<String> labels;
  final List<String>? subs;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final h = KT.sz(subs == null ? 44 : 56);
    return Container(
      height: h,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KR.pill),
        color: const Color(0x99000000),
        border: Border.all(color: KC.stroke),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth / labels.length;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: KMotion.base,
              curve: KMotion.curve,
              left: w * selected,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(
                  gradient: KC.goldGradient,
                  borderRadius: BorderRadius.circular(KR.pill),
                  boxShadow: KShadow.sm,
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: PressScale(
                      onTap: () => onChanged(i),
                      label: labels[i],
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: display(15, color: i == selected ? KC.goldInk : KC.mute, height: 1.1),
                            ),
                            if (subs != null)
                              Text(
                                subs![i],
                                maxLines: 1,
                                style: body(10.5,
                                    color: i == selected ? KC.goldInk.withValues(alpha: .75) : KC.dim,
                                    weight: FontWeight.w600),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

/// Notification badge. Numbers above 99 show as "99+". Without a count it is a dot.
class KBadge extends StatelessWidget {
  const KBadge({super.key, this.count, this.text, this.color = KC.danger});
  final int? count;
  final String? text;
  final Color color;

  static String label(int n) => n > 99 ? '99+' : '$n';

  @override
  Widget build(BuildContext context) {
    final s = text ?? (count == null ? '' : label(count!));
    if (s.isEmpty) {
      return Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: KC.bg, width: 2),
        ),
      );
    }
    return Semantics(
      label: '$s new',
      child: Container(
        height: 20,
        constraints: const BoxConstraints(minWidth: 20),
        padding: const EdgeInsets.symmetric(horizontal: 5.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: KC.bg, width: 2),
          boxShadow: [BoxShadow(color: color.withValues(alpha: .45), blurRadius: 6)],
        ),
        child: Text(s, style: body(10.5, color: Colors.white, weight: FontWeight.w700, height: 1).copyWith(fontSize: 10.5)),
      ),
    );
  }
}

/// Old name for the badge.
class RedBadge extends StatelessWidget {
  const RedBadge(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final n = int.tryParse(text);
    return n != null ? KBadge(count: n) : KBadge(text: text);
  }
}

/// Gentle breathing pulse to draw the eye (off when reduced motion is on).
class Bob extends StatefulWidget {
  const Bob({super.key, required this.child});
  final Widget child;
  @override
  State<Bob> createState() => _BobState();
}

class _BobState extends State<Bob> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (!KMotion.reduce) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (KMotion.reduce) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) =>
          Transform.scale(scale: 1 + .05 * Curves.easeInOut.transform(_c.value), child: child),
      child: widget.child,
    );
  }
}

/// Coin balance with a + button. Counts up smoothly when it changes.
/// Coin balance pill. The one on screen is the target the coin-burst flies to, and it gives
/// a small bump whenever the balance goes up.
class CoinPill extends StatefulWidget {
  const CoinPill({super.key, required this.coins, required this.onTap});
  final int coins;
  final VoidCallback onTap;

  /// Centre of the most recently shown pill, in global coordinates (null if none is shown).
  static Offset? get targetCentre {
    final st = _last;
    final box = st?.context.findRenderObject() as RenderBox?;
    if (st == null || !st.mounted || box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset(KT.sz(18), box.size.height / 2));
  }

  static _CoinPillState? _last;

  @override
  State<CoinPill> createState() => _CoinPillState();
}

class _CoinPillState extends State<CoinPill> with SingleTickerProviderStateMixin {
  late final AnimationController _bump = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void initState() {
    super.initState();
    CoinPill._last = this;
  }

  @override
  void didUpdateWidget(CoinPill old) {
    super.didUpdateWidget(old);
    CoinPill._last = this;
    if (widget.coins > old.coins && !KMotion.reduce) {
      // Wait for the flying coins to arrive.
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted) _bump.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    if (CoinPill._last == this) CoinPill._last = null;
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: widget.onTap,
      label: 'Coins ${fmt(widget.coins)}',
      child: AnimatedBuilder(
        animation: _bump,
        builder: (_, child) => Transform.scale(scale: 1 + .12 * sin(_bump.value * pi), child: child),
        child: Container(
          height: KT.sz(38),
          padding: const EdgeInsets.only(left: 4, right: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KR.pill),
            color: const Color(0xB30C0711),
            border: Border.all(color: KC.strokeStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CoinIcon(size: KT.sz(28)),
              const SizedBox(width: 6),
              TweenAnimationBuilder<double>(
                tween: Tween(end: widget.coins.toDouble()),
                duration: KMotion.d(900),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => Text(fmt(v), style: numStyle(15, color: KC.gold2)),
              ),
              const SizedBox(width: 6),
              Container(
                width: KT.sz(26),
                height: KT.sz(26),
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: KC.greenGradient),
                child: Icon(KI.of('plus'), size: KT.sz(15), color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sample ad slot (AdMob goes here in the store build).
class AdBanner extends StatelessWidget {
  const AdBanner({super.key, required this.line1, required this.line2});
  final String line1, line2;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KR.md),
        color: const Color(0x66000000),
        border: Border.all(color: KC.stroke),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: KC.warning),
            child: Text('AD', style: body(10, color: KC.goldInk, weight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line1, style: body(12, weight: FontWeight.w600)),
                Text(line2, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(10.5, color: KC.dim)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small square icon button (game top bar).
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.onTap, this.size = 42, this.badge = 0, this.label});
  final String icon;
  final VoidCallback onTap;
  final double size;
  final int badge;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final s = KT.sz(size);
    return PressScale(
      onTap: onTap,
      label: label ?? icon,
      child: SizedBox(
        width: s + 4,
        height: s + 4,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(KR.md),
                color: const Color(0xB30C0711),
                border: Border.all(color: KC.stroke),
              ),
              alignment: Alignment.center,
              child: AppIcon(icon, size: s * .5, color: KC.gold2),
            ),
            if (badge > 0) Positioned(top: -5, right: -5, child: KBadge(count: badge)),
          ],
        ),
      ),
    );
  }
}

/// Avatar with level ring (home header, profile).
class LevelAvatar extends StatelessWidget {
  const LevelAvatar({super.key, required this.name, required this.color, required this.level, this.size = 46, this.progress});
  final String name;
  final Color color;
  final int level;
  final double size;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 8,
      height: size + 10,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          SizedBox(
            width: size + 8,
            height: size + 8,
            child: CircularProgressIndicator(
              value: progress ?? AppState.I.levelProgress,
              strokeWidth: 3,
              backgroundColor: Colors.white.withValues(alpha: .1),
              valueColor: const AlwaysStoppedAnimation(KC.gold),
            ),
          ),
          Positioned(top: 4, child: PlayerAvatar(name: name, color: color, size: size)),
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                gradient: KC.goldGradient,
                borderRadius: BorderRadius.circular(KR.pill),
                border: Border.all(color: KC.bg, width: 1.5),
              ),
              child: Text('$level', style: numStyle(10.5, color: KC.goldInk).copyWith(height: 1.1)),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.width, this.height = 7, this.blue = false});
  final double value;
  final double? width;
  final double height;
  final bool blue;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height),
        color: Colors.white.withValues(alpha: .08),
      ),
      alignment: Alignment.centerLeft,
      child: LayoutBuilder(builder: (context, box) {
        return AnimatedContainer(
          duration: KMotion.slow,
          curve: KMotion.curve,
          width: box.maxWidth * value.clamp(0, 1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height),
            gradient: LinearGradient(
              colors: blue ? const [Color(0xFF7CC4FF), Color(0xFF3B6BFF)] : const [KC.gold2, KC.gold],
            ),
          ),
        );
      }),
    );
  }
}

/// Tag on store items: NEW, LIMITED, FESTIVAL, OWNED...
class KTag extends StatelessWidget {
  const KTag(this.text, {super.key, this.color = KC.danger, this.dark = false});
  final String text;
  final Color color;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
        child: Text(
          text.toUpperCase(),
          style: body(9.5, color: dark ? KC.goldInk : Colors.white, weight: FontWeight.w700, height: 1.1)
              .copyWith(letterSpacing: .6),
        ),
      );
}

/// Section title with an optional action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, KS.lg, 2, KS.sm),
        child: Row(
          children: [
            Expanded(child: Text(title, style: Ty.h3.copyWith(color: KC.ink))),
            if (action != null)
              PressScale(
                onTap: onAction,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: Text(action!, style: body(13, color: KC.gold, weight: FontWeight.w600)),
                ),
              ),
          ],
        ),
      );
}

/// Page background: a soft glow in the equipped table's colour over deep plum, with faint suit marks.
class MenuBackground extends StatelessWidget {
  const MenuBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final th = tableThemeById(AppState.I.p.tableTheme);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: KC.pageGradient(th.accent)),
      child: child,
    );
  }
}


/// Fades and slides its child in once, after [delay]. Shows the child at once under reduced motion.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.delay = Duration.zero, this.offset = const Offset(0, .18)});
  final Widget child;
  final Duration delay;
  final Offset offset;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));

  @override
  void initState() {
    super.initState();
    if (KMotion.reduce) {
      _c.value = 1;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(position: Tween(begin: widget.offset, end: Offset.zero).animate(a), child: widget.child),
    );
  }
}

/// Three bouncing dots: "someone is typing".
class TypingDots extends StatefulWidget {
  const TypingDots({super.key, this.color = KC.mute});
  final Color color;

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    if (!KMotion.reduce) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 6,
              height: 6,
              transform: Matrix4.translationValues(0, -3 * max(0, sin((_c.value - i * .18) * 2 * pi)), 0),
              decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
            ),
        ],
      ),
    );
  }
}
