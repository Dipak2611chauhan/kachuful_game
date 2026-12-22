import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/premium.dart';

AppState get A => AppState.I;

/// Opens a sheet. On phones it slides up from the bottom; on wide screens it is a centred card.
/// It rebuilds when the app state changes.
Future<T?> showSheet<T>(
  BuildContext context,
  Widget Function(BuildContext) builder, {
  bool dismissible = true,
  bool closeButton = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'close',
    barrierColor: const Color(0xB3050208),
    transitionDuration: KMotion.d(320),
    pageBuilder: (ctx, _, __) {
      final size = MediaQuery.sizeOf(ctx);
      final bottomSheet = size.width < 600 && size.height > 560;
      // Room taken by the on-screen keyboard, so text fields stay above it.
      final kb = MediaQuery.viewInsetsOf(ctx).bottom;
      final sheet = Material(
        type: MaterialType.transparency,
        child: ListenableBuilder(
          listenable: A,
          builder: (ctx, _) => SheetFrame(
            bottom: bottomSheet,
            onClose: closeButton ? () => Navigator.of(ctx).maybePop() : null,
            child: builder(ctx),
          ),
        ),
      );
      if (bottomSheet) {
        return Padding(
          padding: EdgeInsets.only(bottom: kb),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: min(size.height * .92, size.height - kb - MediaQuery.paddingOf(ctx).top - 8)),
              child: sheet,
            ),
          ),
        );
      }
      return SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 12 + kb),
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: sheet),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, anim, _, child) {
      final c = CurvedAnimation(parent: anim, curve: KMotion.curve);
      final bottomSheet = MediaQuery.sizeOf(ctx).width < 600 && MediaQuery.sizeOf(ctx).height > 560;
      return FadeTransition(
        opacity: c,
        child: bottomSheet
            ? SlideTransition(position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(c), child: child)
            : ScaleTransition(scale: Tween<double>(begin: .94, end: 1).animate(c), child: child),
      );
    },
  );
}

class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.child, this.footer, this.onClose, this.bottom = false});
  final Widget child;

  /// Buttons that stay visible under the scrolling content.
  final Widget? footer;
  final VoidCallback? onClose;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final r = bottom
        ? const BorderRadius.vertical(top: Radius.circular(KR.xl))
        : BorderRadius.circular(KR.xl);
    final safeBottom = bottom ? MediaQuery.paddingOf(context).bottom : 0.0;
    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2A1834), KC.surface, KC.bg2],
          stops: [0, .35, 1],
        ),
        border: Border.all(color: KC.strokeStrong),
        boxShadow: KShadow.lg,
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Flexible(child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  KS.lg + 2, bottom ? 14 : KS.xxl, KS.lg + 2, footer != null ? KS.sm : KS.xl + safeBottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (bottom)
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(color: KC.dim, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                  child,
                ],
              ),
            )),
            if (footer != null)
              Padding(
                padding: EdgeInsets.fromLTRB(KS.lg + 2, KS.xs, KS.lg + 2, KS.lg + safeBottom),
                child: footer,
              ),
            ]),
            if (onClose != null)
              Positioned(
                right: 10,
                top: bottom ? 10 : 12,
                child: PressScale(
                  onTap: onClose,
                  label: t('closeBtn'),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: .08),
                      border: Border.all(color: KC.stroke),
                    ),
                    child: AppIcon('close', size: 17, color: KC.mute),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Title block of a sheet: optional icon medallion, title, subtitle.
class SheetHead extends StatelessWidget {
  const SheetHead({super.key, this.icon, required this.title, this.sub});
  final String? icon;
  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (icon != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Icon3D(icon!, size: KT.sz(58))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Text(title, textAlign: TextAlign.center, style: Ty.h1),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, KS.lg),
          child: sub != null
              ? Text(sub!, textAlign: TextAlign.center, style: Ty.bodyS)
              : Text('♠  ♥  ♣  ♦', textAlign: TextAlign.center, style: body(12, color: KC.gold.withValues(alpha: .7))),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
        child: Text(text, style: Ty.h3),
      );
}

Widget gap(double h) => SizedBox(height: h);

Text note(String s) => Text(s, textAlign: TextAlign.center, style: Ty.caption);

BoxDecoration glassBox({double r = KR.md}) => BoxDecoration(
      borderRadius: BorderRadius.circular(r),
      color: Colors.white.withValues(alpha: .045),
      border: Border.all(color: KC.stroke),
    );

/// A yes / no question in a small centred dialog. Returns true for yes.
Future<bool?> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String? icon,
  Widget? extra,
  String? confirm,
  String? cancel,
  bool danger = false,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'close',
    barrierColor: const Color(0xB3050208),
    transitionDuration: KMotion.d(240),
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Material(
              type: MaterialType.transparency,
              child: SheetFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SheetHead(icon: icon, title: title, sub: message),
                    if (extra != null) ...[extra, gap(KS.lg)],
                    KButton(
                      label: confirm ?? 'OK',
                      variant: danger ? KVariant.danger : KVariant.primary,
                      onTap: () => Navigator.of(ctx).pop(true),
                    ),
                    gap(KS.sm),
                    KButton(
                      label: cancel ?? t('cancel'),
                      variant: KVariant.ghost,
                      onTap: () => Navigator.of(ctx).pop(false),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween<double>(begin: .9, end: 1).animate(CurvedAnimation(parent: anim, curve: KMotion.pop)),
        child: child,
      ),
    ),
  );
}

/// "5 min ago", "2 h ago", "3 d ago".
String ago(int ms) {
  final d = DateTime.now().millisecondsSinceEpoch - ms;
  final m = d ~/ 60000;
  if (m < 1) return t('justNow');
  if (m < 60) return t('minAgo', {'n': m});
  final h = m ~/ 60;
  if (h < 24) return t('hrAgo', {'n': h});
  return t('dayAgo', {'n': h ~/ 24});
}

// ---------------- rewarded ad helpers ----------------

void watchFor(BuildContext context, String k, {VoidCallback? after}) {
  switch (k) {
    case 'broke':
      A.watchRewarded().then((ok) {
        if (!ok) return;
        A.addCoins(kBrokeCoins, burst: true, reason: 'video');
        A.toast(t('gotCoins', {'n': fmt(kBrokeCoins)}), type: ToastType.success);
        after?.call();
      });
    case 'free':
      if (A.adCoinsLeft <= 0) return;
      A.watchRewarded().then((ok) {
        if (!ok) return;
        if (A.p.adCoinDay != todayKey()) {
          A.p.adCoinDay = todayKey();
          A.p.adCoins = 0;
        }
        A.p.adCoins++;
        A.addCoins(kFreeCoins, burst: true, reason: 'video');
        A.toast(t('gotCoins', {'n': kFreeCoins}), type: ToastType.success);
      });
    case 'chest':
      A.watchRewarded().then((ok) {
        if (!ok || !context.mounted) return;
        A.unlockChestNow();
        after?.call();
        openChestReward(context);
      });
  }
}

/// Reward popup used by every coin reward: shows the coins, then
/// "Watch video & double" (paid only after a completed video) or "Collect".
/// [collect] must pay the reward at most once and return false if it was already paid.
Future<void> showReward(
  BuildContext context, {
  required int amount,
  required String title,
  String icon = 'coin',
  required bool Function(int mult) collect,
  bool allowDouble = true,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'reward',
    barrierColor: const Color(0xCC050208),
    transitionDuration: KMotion.d(300),
    pageBuilder: (ctx, _, _) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Material(
              type: MaterialType.transparency,
              child: _RewardBody(amount: amount, title: title, icon: icon, collect: collect, allowDouble: allowDouble),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween<double>(begin: .85, end: 1).animate(CurvedAnimation(parent: anim, curve: KMotion.pop)),
        child: child,
      ),
    ),
  );
}

class _RewardBody extends StatefulWidget {
  const _RewardBody({
    required this.amount,
    required this.title,
    required this.icon,
    required this.collect,
    required this.allowDouble,
  });
  final int amount;
  final String title, icon;
  final bool Function(int) collect;
  final bool allowDouble;

  @override
  State<_RewardBody> createState() => _RewardBodyState();
}

class _RewardBodyState extends State<_RewardBody> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 12));
  bool _busy = false; // waiting for the video
  bool _done = false; // paid (stops a second tap from paying again)
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    if (!KMotion.reduce) _spin.repeat();
    _shown = widget.amount;
    A.sfx('win');
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _pay(int mult) {
    if (_done) return;
    _done = true;
    final ok = widget.collect(mult);
    if (ok) {
      A.toast(t('gotCoins', {'n': fmt(widget.amount * mult)}), type: ToastType.success);
      if (mult > 1) A.confetti();
    } else {
      A.toast(t('alreadyCollected'), type: ToastType.info);
    }
    Navigator.of(context).pop();
  }

  Future<void> _double() async {
    if (_busy || _done) return;
    setState(() => _busy = true);
    final ok = await A.watchRewarded();
    if (!mounted) return;
    if (ok) {
      setState(() => _shown = widget.amount * 2);
      await Future.delayed(KMotion.d(650));
      if (mounted) _pay(2);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final medal = KT.sz(92);
    // The back button collects the normal reward instead of throwing it away.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _pay(1);
      },
      child: SheetFrame(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: medal * 1.5,
            child: Stack(
              alignment: Alignment.center,
              children: [
                RotationTransition(
                  turns: _spin,
                  child: CustomPaint(size: Size.square(medal * 1.5), painter: _RaysPainter()),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: .4, end: 1),
                  duration: KMotion.d(520),
                  curve: KMotion.pop,
                  builder: (_, v, child) => Transform.scale(scale: v, child: child),
                  child: Icon3D(widget.icon, size: medal),
                ),
              ],
            ),
          ),
          Text(widget.title, textAlign: TextAlign.center, style: Ty.h2),
          gap(6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CoinIcon(size: KT.sz(34)),
              const SizedBox(width: 8),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _shown.toDouble()),
                duration: KMotion.d(700),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => GoldText('+${fmt(v)}', size: 38),
              ),
            ],
          ),
          gap(KS.lg),
          if (widget.allowDouble) ...[
            KButton(
              label: _busy ? t('adLoading') : t('watchDouble', {'n': fmt(widget.amount * 2)}),
              variant: KVariant.success,
              leading: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  : const AppIcon('video', size: 20, color: Colors.white),
              onTap: _busy || _done ? null : _double,
            ),
            gap(KS.sm),
          ],
          KButton(
            label: t('collectN', {'n': fmt(widget.amount)}),
            variant: widget.allowDouble ? KVariant.secondary : KVariant.primary,
            onTap: _busy || _done ? null : () => _pay(1),
          ),
          if (widget.allowDouble && A.ads.isTestMode) ...[
            gap(KS.sm),
            Text(t('testAdNote'), textAlign: TextAlign.center, style: Ty.caption),
          ],
        ],
        ),
      ),
    );
  }
}

/// Soft gold light rays behind a reward.
class _RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    final p = Paint()
      ..shader = RadialGradient(colors: [KC.gold.withValues(alpha: .35), KC.gold.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: c, radius: r));
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + r * cos(a - .12), c.dy + r * sin(a - .12))
        ..lineTo(c.dx + r * cos(a + .12), c.dy + r * sin(a + .12))
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}

// ---------------- the sheets ----------------

Future<void> openBroke(BuildContext context) {
  return showSheet(
    context,
    (ctx) => Column(
      children: [
        SheetHead(icon: 'coin', title: t('broke'), sub: t('brokeSub', {'n': fmt(kBrokeCoins)})),
        GoldText('+${fmt(kBrokeCoins)}', size: 38),
        gap(14),
        GoldButton(
          label: t('watch'),
          icon: const AppIcon('video', size: 21, color: KC.goldInk),
          onTap: () => watchFor(context, 'broke', after: () => Navigator.of(ctx).maybePop()),
        ),
        gap(10),
        OutlineGoldButton(
          label: t('toShop'),
          onTap: () {
            Navigator.of(ctx).pop();
            openShop(context);
          },
        ),
        gap(10),
        OutlineGoldButton(label: t('later'), onTap: () => Navigator.of(ctx).pop()),
      ],
    ),
  );
}

Future<void> openDaily(BuildContext context) {
  return showSheet(context, (ctx) {
    final st = A.dailyState;
    final progress = st.claimed ? st.day : st.day - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(icon: 'gift', title: t('daily'), sub: t('dailySub')),
        LayoutBuilder(
          builder: (context, box) {
            const gapW = 8.0;
            final w = (box.maxWidth - gapW * 3) / 4;
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: gapW,
              runSpacing: gapW,
              children: [
                for (var i = 0; i < 7; i++)
                  _dayTile(
                    i + 1,
                    kDaily[i],
                    i == 6 ? w * 2 + gapW : w,
                    done: st.claimed ? i + 1 <= st.day : i + 1 < st.day,
                    now: !st.claimed && i + 1 == st.day,
                  ),
              ],
            );
          },
        ),
        gap(KS.lg),
        Row(
          children: [
            Text(t('streakDays', {'n': progress}), style: body(12.5, color: KC.mute, weight: FontWeight.w600)),
            const Spacer(),
            Text('$progress/7', style: numStyle(12.5, color: KC.gold2)),
          ],
        ),
        gap(6),
        ProgressBar(value: progress / 7, height: 8),
        gap(KS.lg),
        if (st.claimed)
          Text(t('claimed'), textAlign: TextAlign.center, style: Ty.bodyS)
        else
          Bob(
            child: KButton(
              label: '${t('claim')}  +${fmt(kDaily[st.day - 1])}',
              leading: const CoinIcon(size: 22),
              onTap: () => showReward(
                context,
                amount: kDaily[st.day - 1],
                title: t('day', {'n': st.day}),
                icon: st.day == 7 ? 'chest' : (st.day >= 5 ? 'gift' : 'coin'),
                collect: (m) => A.claimDaily(m),
              ),
            ),
          ),
      ],
    );
  });
}

/// One day of the daily bonus. Everything inside is centred, whatever the tile width.
Widget _dayTile(int d, int amt, double w, {required bool done, required bool now}) {
  final big = d == 7;
  final tile = Container(
    width: w,
    height: KT.sz(98),
    decoration: now
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(KR.md),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [KC.gold.withValues(alpha: .32), KC.gold.withValues(alpha: .06)],
            ),
            border: Border.all(color: KC.gold, width: 1.6),
            boxShadow: KShadow.glow(KC.gold, .3),
          )
        : glassBox(),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: done ? .5 : 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(t('day', {'n': d}),
                    textAlign: TextAlign.center,
                    style: body(11, color: now ? KC.gold2 : KC.mute, weight: FontWeight.w600)),
                SizedBox(height: KT.sz(4)),
                Icon3D(big ? 'chest' : (d >= 5 ? 'gift' : 'coin'), size: KT.sz(big ? 40 : 32)),
                SizedBox(height: KT.sz(4)),
                Text(fmt(amt), textAlign: TextAlign.center, style: numStyle(13.5)),
              ],
            ),
          ),
        ),
        if (done)
          Positioned(
            right: 5,
            top: 5,
            child: Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: KC.success),
              child: const AppIcon('check', size: 11, color: Colors.white),
            ),
          ),
      ],
    ),
  );
  return now ? Bob(child: tile) : tile;
}

Future<void> openChestSheet(BuildContext context) {
  return showSheet(context, (ctx) {
    return _ChestBody(outer: context, onOpened: () => Navigator.of(ctx).maybePop());
  });
}

Future<void> openChestReward(BuildContext context) => showReward(
      context,
      amount: A.chestAmount,
      title: t('chest'),
      icon: 'chest',
      collect: (m) => A.openChest(m),
    );

class _ChestBody extends StatefulWidget {
  const _ChestBody({required this.outer, required this.onOpened});
  final BuildContext outer;
  final VoidCallback onOpened;

  @override
  State<_ChestBody> createState() => _ChestBodyState();
}

class _ChestBodyState extends State<_ChestBody> {
  late final Timer _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cl = A.chestLeft;
    return Column(
      children: [
        SheetHead(icon: 'chest', title: t('chest'), sub: t('chestSub')),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CoinIcon(size: 30),
            const SizedBox(width: 8),
            const GoldText('150 – 400', size: 34),
          ],
        ),
        gap(14),
        if (cl > 0) ...[
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const AppIcon('timer', size: 18, color: KC.gold2),
            const SizedBox(width: 6),
            Text(hms(cl), style: numStyle(18, color: KC.gold2)),
          ]),
          gap(6),
          ProgressBar(value: 1 - cl / kChestMs, height: 8),
          gap(14),
          KButton(
            label: t('openNow'),
            variant: KVariant.success,
            leading: const AppIcon('video', size: 20, color: Colors.white),
            onTap: () => watchFor(widget.outer, 'chest', after: widget.onOpened),
          ),
        ] else
          Bob(
            child: GoldButton(
              label: t('open'),
              onTap: () {
                widget.onOpened();
                openChestReward(widget.outer);
              },
            ),
          ),
      ],
    );
  }
}

Future<void> openMissions(BuildContext context) {
  return showSheet(context, (ctx) {
    return Column(
      children: [
        SheetHead(icon: 'mission', title: t('missions'), sub: t('missionsSub')),
        for (final m in kMissions) _missionRow(context, m),
      ],
    );
  });
}

Widget _missionRow(BuildContext context, Mission m) {
  final v = min(A.mVal(m.id), m.n);
  final ok = v >= m.n;
  final claimed = A.mClaimed.contains(m.id);
  final can = ok && !claimed;
  final btn = GreenButton(
    grey: !can,
    onTap: can
        ? () => showReward(
              context,
              amount: m.reward,
              title: t(m.key, {'n': m.n}),
              icon: m.icon,
              collect: (mult) => A.claimMission(m.id, mult),
            )
        : null,
    pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: claimed
          ? [const AppIcon('check', size: 14, color: KC.dim), const SizedBox(width: 4), Text(t('done'))]
          : [const CoinIcon(size: 18), const SizedBox(width: 4), Text('+${m.reward}')],
    ),
  );
  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: glassBox(),
    child: Row(
      children: [
        Icon3D(m.icon, size: 42),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t(m.key, {'n': m.n}), style: body(14, weight: FontWeight.w700)),
              gap(6),
              ProgressBar(value: v / m.n, height: 8),
              gap(2),
              Text('$v/${m.n}', style: numStyle(12, color: KC.mute, weight: FontWeight.w500)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        can ? Bob(child: btn) : btn,
      ],
    ),
  );
}

Future<void> openShop(BuildContext context) {
  return showSheet(context, (ctx) {
    final left = A.adCoinsLeft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(icon: 'bag', title: t('shop')),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(colors: [Color(0x5925B56D), Color(0x4D000000)]),
            border: Border.all(color: const Color(0xFF3FBF7F), width: 1.5),
          ),
          child: Row(
            children: [
              const Icon3D('video', size: 46),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('freeCoins'), style: body(15, weight: FontWeight.w800)),
                    Text(
                      '${t('freeCoinsSub', {'n': kFreeCoins})} · ${t('left', {'n': left})}',
                      style: body(12, color: KC.mute, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              GreenButton(onTap: left > 0 ? () => watchFor(context, 'free') : null, child: Text('+$kFreeCoins')),
            ],
          ),
        ),
        SectionTitle(t('packs')),
        _grid2([for (var j = 0; j < kPacks.length; j++) _packTile(kPacks[j], j == 2)]),
        SectionTitle(t('customize')),
        Row(children: [
          Expanded(child: OutlineGoldButton(label: t('cardDesigns'), icon: const AppIcon('cards', size: 18, color: KC.gold2), onTap: () { Navigator.of(ctx).popUntil((r) => r.isFirst); A.openStore('cards'); })),
          const SizedBox(width: 10),
          Expanded(child: OutlineGoldButton(label: t('tableThemes'), icon: const AppIcon('table', size: 18, color: KC.gold2), onTap: () { Navigator.of(ctx).popUntil((r) => r.isFirst); A.openStore('tables'); })),
        ]),
        gap(14),
        note(t('payNote')),
      ],
    );
  });
}

Widget _grid2(List<Widget> items) {
  return LayoutBuilder(
    builder: (context, box) {
      final w = (box.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [for (final i in items) SizedBox(width: w, child: i)],
      );
    },
  );
}

Widget _packTile((int, String, int) pk, bool best) {
  final (coins, price, k) = pk;
  return Container(
    padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
    decoration: glassBox(),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Coin pile, centred: more coins for bigger packs, evenly overlapped.
            SizedBox(
              height: 54,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var q = 0; q <= k; q++)
                      Align(
                        widthFactor: q == k ? 1 : .5,
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: (q % 2) * 8.0),
                          child: const CoinIcon(size: 38),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            gap(6),
            GoldText(fmt(coins), size: 19),
            gap(6),
            SizedBox(
              width: double.infinity,
              child: GreenButton(onTap: null, child: Text('$price · ${t('soon')}')),
            ),
          ],
        ),
        if (best)
          Positioned(
            top: -4,
            right: -34,
            child: Transform.rotate(
              angle: 0.7,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 2),
                color: const Color(0xFFD0103A),
                child: Text(
                  t('best2'),
                  style: body(10, color: Colors.white, weight: FontWeight.w800),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

Future<void> openProfile(BuildContext context) {
  return showSheet(context, (ctx) => const _ProfileBody());
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody();

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  late final TextEditingController _name = TextEditingController(text: A.p.name);
  late int _color = A.p.color;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = A.p;
    final rate = p.games > 0 ? (p.wins / p.games * 100).round() : 0;
    final hr = p.calls > 0 ? (p.hits / p.calls * 100).round() : 0;
    Widget stat(String v, String l) => Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: glassBox(r: 14),
      child: Column(
        children: [
          Text(
            v,
            style: body(19, color: KC.gold2, weight: FontWeight.w900),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(l, maxLines: 1, style: body(11, color: KC.mute, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: LevelAvatar(
            name: _name.text.trim().isEmpty ? t('you') : _name.text.trim(),
            color: Color(_color),
            level: A.level,
            size: 84,
          ),
        ),
        gap(18),
        GoldText(t('level', {'n': A.level}), size: 24),
        gap(8),
        Center(child: ProgressBar(value: A.levelProgress, width: 180, blue: true)),
        gap(12),
        Text(t('name'), style: body(13, color: KC.mute)),
        gap(6),
        TextField(
          controller: _name,
          maxLength: 14,
          onChanged: (_) => setState(() {}),
          style: body(16),
          decoration: InputDecoration(
            counterText: '',
            hintText: t('you'),
            hintStyle: body(16, color: KC.mute.withValues(alpha: .5)),
            filled: true,
            fillColor: const Color(0x73000000),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0x47F5C451), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: KC.gold, width: 2),
            ),
          ),
        ),
        gap(12),
        Text(t('color'), style: body(13, color: KC.mute)),
        gap(8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in kAvatarColors)
              GestureDetector(
                onTap: () => setState(() => _color = c),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-.35, -.45),
                      colors: [Color.lerp(Color(c), Colors.white, .6)!, Color(c)],
                    ),
                    border: c == _color ? Border.all(color: Colors.white, width: 3) : null,
                    boxShadow: [
                      if (c == _color) const BoxShadow(color: KC.gold, spreadRadius: 4),
                      const BoxShadow(color: Color(0x88000000), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        gap(14),
        GridView(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          // A fixed height, so the text also fits on narrow phones.
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: KT.sz(70),
          ),
          children: [
            stat('${p.games}', t('games')),
            stat('${p.wins}', t('winsS')),
            stat('$rate%', t('rate')),
            stat('$hr%', t('hitRate')),
            stat('${p.best}', t('best')),
            stat('${p.bestStreak}', t('bestStreak')),
          ],
        ),
        SectionTitle(t('achievements')),
        _achievementsGrid(),
        gap(12),
        OutlineGoldButton(
          label: '${t('coinHistory')} · ${fmt(p.coins)}',
          icon: const CoinIcon(size: 20),
          onTap: () => openCoinHistory(context),
        ),
        gap(10),
        GoldButton(
          label: t('save'),
          onTap: () {
            final n = _name.text.trim();
            p.name = n.length > 14 ? n.substring(0, 14) : n;
            p.color = _color;
            A.save();
            A.refresh();
            Navigator.of(context).maybePop();
          },
        ),
      ],
    );
  }
}

Widget _achievementsGrid() {
  return LayoutBuilder(builder: (context, box) {
    final cols = box.maxWidth > 520 ? 4 : 2;
    const sp = 8.0;
    final w = (box.maxWidth - sp * (cols - 1)) / cols;
    return Wrap(
      spacing: sp,
      runSpacing: sp,
      children: [
        for (final (id, icon, have, need) in A.achievements)
          Builder(builder: (_) {
            final done = A.p.achieved.contains(id) || have >= need;
            return Semantics(
              label: '${t('ach_$id')} ${min(have, need)}/$need',
              child: Container(
                width: w,
                padding: const EdgeInsets.all(10),
                decoration: glassBox(r: 14).copyWith(
                  border: Border.all(color: done ? KC.gold.withValues(alpha: .6) : KC.stroke),
                ),
                child: Row(children: [
                  Opacity(
                    opacity: done ? 1 : .35,
                    child: Icon3D(icon, size: 34),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('ach_$id'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: body(12, weight: FontWeight.w700, color: done ? KC.ink : KC.mute)),
                      const SizedBox(height: 4),
                      done
                          ? const AppIcon('check', size: 14, color: KC.success)
                          : ProgressBar(value: min(have, need) / need, height: 5),
                    ]),
                  ),
                ]),
              ),
            );
          }),
      ],
    );
  });
}

/// Every coin change on this device, newest first.
Future<void> openCoinHistory(BuildContext context) {
  return showSheet(context, (ctx) {
    final log = A.p.coinLog;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(icon: 'coin', title: t('coinHistory')),
        if (log.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(t('noCoinHistory'), textAlign: TextAlign.center, style: Ty.bodyS),
          ),
        for (final e in log)
          Builder(builder: (_) {
            final d = (e['d'] as num?)?.toInt() ?? 0;
            final r = '${e['r']}';
            final plus = d >= 0;
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: KC.stroke))),
              child: Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (plus ? KC.success : KC.danger).withValues(alpha: .15),
                  ),
                  child: AppIcon(plus ? 'plus' : 'store', size: 16, color: plus ? KC.success : KC.danger),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t('cr_$r') == 'cr_$r' ? r : t('cr_$r'), style: body(14, weight: FontWeight.w600)),
                    Text(ago((e['t'] as num?)?.toInt() ?? 0), style: Ty.caption),
                  ]),
                ),
                Text('${plus ? '+' : '-'}${fmt(d.abs())}',
                    style: numStyle(15, color: plus ? KC.success : KC.danger)),
              ]),
            );
          }),
      ],
    );
  });
}

Future<void> openSettings(BuildContext context) {
  return showSheet(context, (ctx) {
    final p = A.p;
    Widget row(String icon, String label, Widget trailing, {VoidCallback? onTap}) => InkWell(
      onTap: onTap == null
          ? null
          : () {
              A.sfx('tap');
              onTap();
            },
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: KC.stroke)),
        ),
        child: Row(
          children: [
            Icon3D(icon, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: body(15, weight: FontWeight.w600)),
            ),
            trailing,
          ],
        ),
      ),
    );
    Widget sw(bool on) => AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 54,
      height: 32,
      padding: const EdgeInsets.all(3),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: on ? KC.success : const Color(0x80000000),
        border: Border.all(color: const Color(0x47F5C451)),
      ),
      child: Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Colors.white, Color(0xFFCFD6DF)]),
        ),
      ),
    );
    final lang = kLangs.firstWhere((l) => l[0] == (p.lang.isEmpty ? 'en' : p.lang), orElse: () => kLangs.first);
    final chev = AppIcon('next', size: 18, color: KC.gold2);
    return Column(
      children: [
        SheetHead(icon: 'gear', title: t('settings')),
        gap(4),
        row(
          'speaker',
          t('sound'),
          sw(p.sound),
          onTap: () {
            p.sound = !p.sound;
            A.save();
            A.refresh();
          },
        ),
        row(
          'vibrate',
          t('vib'),
          sw(p.vib),
          onTap: () {
            p.vib = !p.vib;
            A.save();
            A.refresh();
            A.vibrate(30);
          },
        ),
        row(
          'bolt',
          t('speed'),
          SizedBox(
            width: 160,
            child: Seg(
              labels: [t('normal'), t('fast')],
              selected: p.speed == 'fast' ? 1 : 0,
              onChanged: (i) {
                p.speed = i == 1 ? 'fast' : 'normal';
                A.save();
                A.refresh();
              },
            ),
          ),
        ),
        row(
          'lang',
          t('language'),
          Row(
            children: [
              Text(
                lang[1],
                style: body(15, color: KC.gold2, weight: FontWeight.w700),
              ),
              chev,
            ],
          ),
          onTap: () {
            Navigator.of(ctx).pop();
            A.openLangPicker();
          },
        ),
        row(
          'sparkle',
          t('reduceMotion'),
          sw(p.reduceMotion),
          onTap: () {
            p.reduceMotion = !p.reduceMotion;
            A.save();
            A.refresh();
          },
        ),
        row(
          'video',
          t('simFail'),
          sw(A.ads.simulateFailure),
          onTap: () {
            A.ads.simulateFailure = !A.ads.simulateFailure;
            A.refresh();
          },
        ),
        row('rules', t('rules'), chev, onTap: () => openRules(context)),
        row(
          'noads',
          t('removeAds'),
          Row(
            children: [
              Text(
                '₹99 · ${t('soon')}',
                style: body(15, color: KC.gold2, weight: FontWeight.w700),
              ),
              chev,
            ],
          ),
        ),
      ],
    );
  });
}

Future<void> openRules(BuildContext context) {
  return showSheet(context, (ctx) {
    final rules = tl('r');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(icon: 'mission', title: t('rules')),
        for (var i = 0; i < rules.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    '${i + 1}.',
                    style: body(15, color: KC.gold, weight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: Text(
                    rules[i],
                    style: body(15, color: KC.mute, weight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        gap(6),
        GoldButton(label: 'OK', onTap: () => Navigator.of(ctx).pop()),
      ],
    );
  });
}

Future<void> openBoard(BuildContext context) {
  return showSheet(context, (ctx) {
    final list = [
      for (final b in kBoard)
        (b.$1, b.$2, kPool.firstWhere((x) => x.$1 == b.$1, orElse: () => (b.$1, 0xFFCCCCCC)).$2, false),
      (A.meName, A.p.coins, A.p.color, true),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return Column(
      children: [
        SheetHead(icon: 'trophy', title: t('board'), sub: t('week')),
        for (var i = 0; i < list.length; i++)
          ResultRow(
            place: i,
            name: list[i].$1,
            color: Color(list[i].$3),
            me: list[i].$4,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon3D('coin', size: 20),
                const SizedBox(width: 4),
                Text(
                  fmt(list[i].$2),
                  style: body(17, color: KC.gold2, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        gap(6),
        note(t('sample')),
      ],
    );
  });
}

/// A row in a ranking list (round results, final results, leaderboard).
class ResultRow extends StatelessWidget {
  const ResultRow({
    super.key,
    required this.place,
    required this.name,
    required this.color,
    required this.me,
    this.sub,
    this.gain,
    required this.trailing,
  });
  final int place;
  final String name;
  final Color color;
  final bool me;
  final String? sub;
  final Widget? gain;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    const placeColors = [Color(0xFFFFD970), Color(0xFFDFE6EE), Color(0xFFE0A26A)];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: me ? const LinearGradient(colors: [Color(0x38F5C451), Color(0x0DF5C451)]) : null,
        color: me ? null : const Color(0x59000000),
        border: Border.all(color: me ? KC.gold : const Color(0x24F5C451), width: me ? 1.5 : 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${place + 1}',
              textAlign: TextAlign.center,
              style: body(15, color: place < 3 ? placeColors[place] : KC.mute, weight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 8),
          PlayerAvatar(name: name, color: color, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: body(15, weight: FontWeight.w700),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: body(12, color: KC.mute, weight: FontWeight.w500),
                  ),
              ],
            ),
          ),
          if (gain != null) Padding(padding: const EdgeInsets.only(right: 10), child: gain),
          trailing,
        ],
      ),
    );
  }
}

// ---------------- lucky spin ----------------

Future<void> openSpin(BuildContext context) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'spin',
    barrierColor: const Color(0xBD080104),
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: const Material(type: MaterialType.transparency, child: _SpinSheet()),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween<double>(begin: .85, end: 1).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
        child: child,
      ),
    ),
  );
}

class _SpinSheet extends StatefulWidget {
  const _SpinSheet();

  @override
  State<_SpinSheet> createState() => _SpinSheetState();
}

class _SpinSheetState extends State<_SpinSheet> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 4600));
  double _from = 0, _to = 0;
  bool _spinning = false;
  int _won = 0;
  Timer? _ticks;

  @override
  void dispose() {
    _c.dispose();
    _ticks?.cancel();
    super.dispose();
  }

  void _spin() {
    if (_spinning) return;
    final idx = A.pickSpin();
    final cur = _to % 360;
    _from = cur;
    _to = cur + 360 * 6 + (((-(idx * 45) - cur) % 360) + 360) % 360;
    setState(() {
      _spinning = true;
      _won = 0;
    });
    A.sfx('tap');
    var k = 0;
    _ticks = Timer.periodic(const Duration(milliseconds: 180), (tm) {
      if (++k > 22) {
        tm.cancel();
      } else {
        A.sfx('tick');
      }
    });
    _c.forward(from: 0).then((_) {
      if (!mounted) return;
      setState(() {
        _spinning = false;
        _won = kSeg[idx];
      });
      A.track('spins');
      if (kSeg[idx] >= 500) A.confetti();
      final id = 'spin:${DateTime.now().microsecondsSinceEpoch}';
      showReward(
        context,
        amount: kSeg[idx],
        title: t('spin'),
        icon: 'wheel',
        collect: (m) => A.redeem(id, kSeg[idx] * m, m > 1 ? 'spinX2' : 'spin'),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: A,
      builder: (context, _) {
        final left = A.adSpinsLeft;
        // Leaving while the wheel turns would lose the spin, so back waits until it stops.
        return PopScope(
          canPop: !_spinning,
          child: SheetFrame(
          onClose: _spinning ? null : () => Navigator.of(context).maybePop(),
          child: Column(
            children: [
              SheetHead(title: t('spin')),
              LayoutBuilder(
                builder: (context, box) {
                  final size = min(290.0, box.maxWidth * .8);
                  return SizedBox(
                    width: size,
                    height: size + 14,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: 14,
                          child: AnimatedBuilder(
                            animation: _c,
                            builder: (context, _) {
                              final v = Curves.easeOutQuart.transform(_c.value);
                              final deg = _from + (_to - _from) * v;
                              return CustomPaint(size: Size.square(size), painter: WheelPainter(deg));
                            },
                          ),
                        ),
                        Positioned(top: 14 + size / 2 - 19, child: const Icon3D('crown', size: 38)),
                        const Positioned(
                          top: 0,
                          child: CustomPaint(size: Size(34, 44), painter: _PointerPainter()),
                        ),
                      ],
                    ),
                  );
                },
              ),
              gap(14),
              if (_won > 0) ...[
                GoldText(t('gotCoins', {'n': fmt(_won)}), size: 24),
                gap(14),
              ],
              if (A.spinFree)
                GoldButton(
                  label: t('spinFree'),
                  onTap: _spinning
                      ? null
                      : () {
                          A.p.spinDay = todayKey();
                          A.save();
                          _spin();
                        },
                )
              else if (left > 0) ...[
                GoldButton(
                  label: t('spinAd'),
                  icon: const AppIcon('video', size: 21, color: KC.goldInk),
                  onTap: _spinning
                      ? null
                      : () async {
                          if (!await A.watchRewarded() || !mounted) return;
                          if (A.p.adSpinDay != todayKey()) {
                            A.p.adSpinDay = todayKey();
                            A.p.adSpins = 0;
                          }
                          A.p.adSpins++;
                          A.save();
                          _spin();
                        },
                ),
                gap(8),
                note(t('left', {'n': left})),
              ] else
                Text(
                  t('spinOut'),
                  textAlign: TextAlign.center,
                  style: body(15, color: KC.mute, weight: FontWeight.w500),
                ),
            ],
          ),
          ),
        );
      },
    );
  }
}

class WheelPainter extends CustomPainter {
  WheelPainter(this.deg);
  final double deg;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final k = r / 100;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF6B3D05));
    canvas.drawCircle(
      c,
      97 * k,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF6D2), Color(0xFFF9CF5E), Color(0xFFD98F1F), Color(0xFF8A5208)],
        ).createShader(Rect.fromCircle(center: c, radius: 97 * k)),
    );
    canvas.drawCircle(c, 91 * k, Paint()..color = const Color(0xFF3A1405));
    canvas.save();
    canvas.translate(r, r);
    canvas.rotate(deg * pi / 180);
    for (var i = 0; i < 8; i++) {
      final a1 = (i * 45 - 22.5 - 90) * pi / 180;
      final path = Path()
        ..moveTo(0, 0)
        ..arcTo(Rect.fromCircle(center: Offset.zero, radius: 90 * k), a1, pi / 4, false)
        ..close();
      canvas.drawPath(path, Paint()..color = Color(kSegColors[i % 4]));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2 * k
          ..color = const Color(0xFF7A4709),
      );
      canvas.save();
      canvas.rotate(i * 45 * pi / 180);
      final light = i % 4 == 0 || i % 4 == 2;
      final tp = TextPainter(
        text: TextSpan(
          text: fmt(kSeg[i]),
          style: body(
            kSeg[i] >= 1000 ? 15 * k : 17 * k,
            color: light ? const Color(0xFFFFF4DC) : const Color(0xFF3A1405),
            weight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -58 * k - tp.height / 2));
      // small coin
      final cc = Offset(0, -38 * k);
      canvas.drawCircle(cc, 7 * k, Paint()..color = const Color(0xFF8A5208));
      canvas.drawCircle(cc, 6 * k, Paint()..color = const Color(0xFFF9CF5E));
      canvas.restore();
    }
    canvas.restore();
    for (var i = 0; i < 16; i++) {
      final a = i * 22.5 * pi / 180;
      final p = c + Offset(sin(a) * 96 * k, -cos(a) * 96 * k);
      canvas.drawCircle(p, 3 * k, Paint()..color = i.isOdd ? const Color(0xFFFFFBE6) : const Color(0xFFFFD970));
    }
    canvas.drawCircle(
      c,
      19 * k,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF6D2), Color(0xFFD98F1F)],
        ).createShader(Rect.fromCircle(center: c, radius: 19 * k)),
    );
  }

  @override
  bool shouldRepaint(WheelPainter old) => old.deg != deg;
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(17, 44)
      ..lineTo(2, 12)
      ..arcToPoint(const Offset(32, 12), radius: const Radius.circular(15))
      ..close();
    canvas.drawShadow(path, Colors.black, 4, false);
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF9AAA), Color(0xFFE3264B), Color(0xFF7D0920)],
        ).createShader(const Rect.fromLTWH(0, 0, 34, 44)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFF3C4),
    );
    canvas.drawCircle(const Offset(17, 14), 5, Paint()..color = const Color(0xFFF9CF5E));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------- notifications & messages ----------------

Future<void> openInbox(BuildContext context, {bool messages = false}) {
  var tab = messages ? 1 : 0;
  return showSheet(context, (ctx) {
    return StatefulBuilder(builder: (ctx, setS) {
      return ListenableBuilder(
        listenable: A,
        builder: (ctx, _) {
          final list = tab == 0 ? A.p.inbox : A.p.messages;
          final unread = tab == 0 ? A.unreadInbox : A.unreadMessages;
          final fresh = list.where((n) => n['read'] != true).take(30).toList();
          final older = list.where((n) => n['read'] == true).take(30).toList();
          var i = 0;
          Widget row(Map<String, dynamic> n) => FadeSlideIn(
                key: ObjectKey(n),
                delay: Duration(milliseconds: 40 * min(i++, 8)),
                child: tab == 0 ? _inboxRow(n) : _messageRow(context, n),
              );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHead(icon: tab == 0 ? 'bell' : 'chat', title: tab == 0 ? t('notifications') : t('messages')),
              Seg(
                labels: [
                  '${t('notifications')}${A.unreadInbox > 0 ? ' (${KBadge.label(A.unreadInbox)})' : ''}',
                  '${t('messages')}${A.unreadMessages > 0 ? ' (${KBadge.label(A.unreadMessages)})' : ''}',
                ],
                selected: tab,
                onChanged: (v) => setS(() => tab = v),
              ),
              gap(KS.md),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Column(children: [
                    Icon3D(tab == 0 ? 'bell' : 'chat', size: 56),
                    gap(12),
                    Text(tab == 0 ? t('allCaught') : t('noMessages'), style: Ty.bodyS),
                  ]),
                )
              else ...[
                if (fresh.isNotEmpty) ...[
                  _secHead(t('newSec'), unread > 0
                      ? TextButton(
                          onPressed: tab == 0 ? A.markInboxRead : A.markMessagesRead,
                          child: Text(t('markAllRead'), style: body(12.5, color: KC.gold2, weight: FontWeight.w700)),
                        )
                      : null),
                  for (final n in fresh) row(n),
                ],
                if (older.isNotEmpty) ...[
                  if (fresh.isNotEmpty) _secHead(t('earlier'), null),
                  for (final n in older) row(n),
                ],
                if (tab == 0) ...[
                  gap(KS.sm),
                  KButton(label: t('clearAll'), variant: KVariant.ghost, onTap: A.clearInbox, size: 'sm'),
                ],
              ],
            ],
          );
        },
      );
    });
  });
}

Widget _secHead(String label, Widget? trailing) => Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      child: SizedBox(
        height: 32,
        child: Row(children: [
          Text(label.toUpperCase(), style: body(11.5, color: KC.dim, weight: FontWeight.w700).copyWith(letterSpacing: 1)),
          const Spacer(),
          ?trailing,
        ]),
      ),
    );

String _txt(Map<String, dynamic> n, String k) {
  final v = '${n[k] ?? ''}';
  final args = (n['args'] as Map?)?.cast<String, Object?>() ?? const {};
  return t(v, args);
}

/// One notification: tap marks it read, swipe removes it.
Widget _inboxRow(Map<String, dynamic> n) {
  final unread = n['read'] != true;
  final card = PressScale(
    onTap: unread ? () => A.markRead(n) : null,
    sound: null,
    label: '${_txt(n, 'title')}. ${_txt(n, 'body')}',
    child: AnimatedContainer(
      duration: KMotion.base,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: glassBox().copyWith(
        color: unread ? KC.gold.withValues(alpha: .08) : null,
        border: Border.all(color: unread ? KC.strokeStrong : KC.stroke),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon3D('${n['type'] ?? 'bell'}', size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(_txt(n, 'title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(14, weight: unread ? FontWeight.w700 : FontWeight.w600, color: unread ? KC.ink : KC.mute)),
                  ),
                  const SizedBox(width: 8),
                  Text(ago((n['t'] as num?)?.toInt() ?? 0), style: Ty.caption),
                ]),
                const SizedBox(height: 3),
                Text(_txt(n, 'body'), style: Ty.bodyS),
              ],
            ),
          ),
          AnimatedOpacity(
            opacity: unread ? 1 : 0,
            duration: KMotion.base,
            child: const Padding(padding: EdgeInsets.only(left: 8, top: 4), child: KBadge(color: KC.gold)),
          ),
        ],
      ),
    ),
  );
  return Dismissible(
    key: ObjectKey(n),
    direction: DismissDirection.endToStart,
    onDismissed: (_) => A.removeNote(n),
    background: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.only(right: 20),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(color: KC.danger.withValues(alpha: .25), borderRadius: BorderRadius.circular(KR.md)),
      child: const AppIcon('trash', size: 22, color: KC.danger),
    ),
    child: card,
  );
}

/// Friends shown as online (simulated presence until there is a real server).
bool friendOnline(String name) => name.hashCode.isEven;

Widget _messageRow(BuildContext context, Map<String, dynamic> n) {
  final unread = n['read'] != true;
  final from = '${n['from']}';
  final last = A.threadOf(n).last;
  return PressScale(
    onTap: () => openConversation(context, n),
    sound: null,
    label: '$from: ${messageText(n['text'])}',
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: glassBox().copyWith(
        color: unread ? KC.gold.withValues(alpha: .08) : null,
        border: Border.all(color: unread ? KC.strokeStrong : KC.stroke),
      ),
      child: Row(
        children: [
          PlayerAvatar(
            name: from,
            color: Color((n['color'] as num?)?.toInt() ?? 0xFFCCCCCC),
            size: 44,
            online: friendOnline(from),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(from, style: body(14.5, weight: FontWeight.w700))),
                  Text(ago((n['t'] as num?)?.toInt() ?? 0), style: Ty.caption.copyWith(color: unread ? KC.gold2 : null)),
                ]),
                const SizedBox(height: 2),
                Row(children: [
                  if (last['me'] == true) ...[const AppIcon('check', size: 13, color: KC.dim), const SizedBox(width: 4)],
                  Expanded(
                    child: Text(messageText(n['text']),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(13, color: unread ? KC.ink : KC.mute, weight: unread ? FontWeight.w600 : FontWeight.w400)),
                  ),
                  if (unread) ...[const SizedBox(width: 6), const KBadge(count: 1)],
                ]),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Chat with one friend. Friend replies are simulated until a chat server exists.
Future<void> openConversation(BuildContext context, Map<String, dynamic> f) {
  A.markRead(f);
  return showSheet(context, (ctx) => _Conversation(f: f));
}

class _Conversation extends StatefulWidget {
  const _Conversation({required this.f});
  final Map<String, dynamic> f;

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _typing = false;
  final _rng = Random();

  String get _name => '${widget.f['from']}';
  Color get _color => Color((widget.f['color'] as num?)?.toInt() ?? 0xFFCCCCCC);

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? v]) {
    final s = (v ?? _input.text).trim();
    if (s.isEmpty) return;
    A.sfx('tap');
    _input.clear();
    A.addToThread(widget.f, s.length > 200 ? s.substring(0, 200) : s, me: true);
    setState(() {});
    if (!_typing && friendOnline(_name)) {
      Timer(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() => _typing = true);
        Timer(Duration(milliseconds: 1200 + _rng.nextInt(900)), () {
          if (!mounted) return;
          final lines = tl('ch');
          A.addToThread(widget.f, lines[_rng.nextInt(lines.length)], me: false);
          A.markRead(widget.f);
          setState(() => _typing = false);
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final th = A.threadOf(widget.f);
    final online = friendOnline(_name);
    final h = MediaQuery.sizeOf(context).height;
    final kb = MediaQuery.viewInsetsOf(context).bottom;
    // With the keyboard open, use what is left above it (minus the sheet's own padding).
    final free = h - kb - MediaQuery.paddingOf(context).top - 80;
    return SizedBox(
      height: max(kb > 0 ? 180.0 : 260.0, min(min(h * .7, 560), free)),
      child: Column(
        children: [
          Row(children: [
            PlayerAvatar(name: _name, color: _color, size: 44, online: online),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_name, style: Ty.h3),
                Text(_typing ? t('typing', {'n': _name}) : (online ? t('onlineNow') : t('offline')),
                    style: body(12, color: online ? KC.success : KC.dim, weight: FontWeight.w600)),
              ]),
            ),
            GreenButton(
              pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              onTap: () {
                // Close the chat and the messages list behind it.
                Navigator.of(context).popUntil((r) => r.isFirst);
                A.go(Screen.friends);
              },
              child: Text(t('playBtn')),
            ),
            const SizedBox(width: 44), // room for the sheet's close button
          ]),
          const Divider(color: KC.stroke, height: 20),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              reverse: true,
              physics: const BouncingScrollPhysics(),
              itemCount: th.length + (_typing ? 1 : 0),
              itemBuilder: (_, k) {
                if (_typing) {
                  if (k == 0) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .07),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const TypingDots(),
                      ),
                    );
                  }
                  k--;
                }
                final m = th[th.length - 1 - k];
                final me = m['me'] == true;
                final at = DateTime.fromMillisecondsSinceEpoch((m['t'] as num?)?.toInt() ?? 0);
                final bubble = Align(
                  alignment: me ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 280),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                    decoration: BoxDecoration(
                      color: me ? KC.gold.withValues(alpha: .18) : Colors.white.withValues(alpha: .07),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(14),
                        topRight: const Radius.circular(14),
                        bottomLeft: Radius.circular(me ? 14 : 4),
                        bottomRight: Radius.circular(me ? 4 : 14),
                      ),
                      border: Border.all(color: me ? KC.strokeStrong : KC.stroke),
                    ),
                    child: Column(
                      crossAxisAlignment: me ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(messageText(m['text']), style: body(14)),
                        const SizedBox(height: 2),
                        Text('${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}',
                            style: numStyle(10, color: KC.dim, weight: FontWeight.w500)),
                      ],
                    ),
                  ),
                );
                final fresh = DateTime.now().difference(at).inMilliseconds < 800;
                return fresh ? FadeSlideIn(key: ObjectKey(m), offset: Offset(me ? .15 : -.15, .2), child: bubble) : bubble;
              },
            ),
          ),
          gap(8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _input,
                maxLength: 200,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                style: body(14),
                decoration: InputDecoration(
                  counterText: '',
                  isDense: true,
                  hintText: t('typeMsg'),
                  hintStyle: body(14, color: KC.dim),
                  filled: true,
                  fillColor: const Color(0x66000000),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(KR.pill),
                    borderSide: const BorderSide(color: KC.stroke),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(KR.pill),
                    borderSide: const BorderSide(color: KC.gold, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            PressScale(
              onTap: _send,
              sound: null,
              label: t('send'),
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: KC.goldGradient),
                child: const AppIcon('send', size: 20, color: KC.goldInk),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

// ---------------- recent games ----------------

Future<void> openHistory(BuildContext context) {
  return showSheet(context, (ctx) {
    final h = A.p.history;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(icon: 'history', title: t('recent')),
        if (h.isEmpty) Text(t('noGames'), textAlign: TextAlign.center, style: Ty.bodyS),
        for (final g in h) HistoryRow(g),
      ],
    );
  });
}

/// One finished game: mode, players, place, score, coins won.
class HistoryRow extends StatelessWidget {
  const HistoryRow(this.g, {super.key});
  final Map<String, dynamic> g;

  @override
  Widget build(BuildContext context) {
    final rank = (g['rank'] as num?)?.toInt() ?? 0;
    final won = (g['won'] as num?)?.toInt() ?? 0;
    final kind = '${g['kind']}';
    const medal = [Color(0xFFFFD970), Color(0xFFDFE6EE), Color(0xFFE0A26A)];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: rank >= 1 && rank <= 3 ? medal[rank - 1].withValues(alpha: .18) : Colors.white10,
              border: Border.all(color: rank >= 1 && rank <= 3 ? medal[rank - 1] : KC.stroke),
            ),
            child: Text('#$rank', style: numStyle(12.5, color: rank >= 1 && rank <= 3 ? medal[rank - 1] : KC.mute)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${t(kind == 'cpu' ? 'cpu' : kind)} · ${t('${g['mode']}')}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: body(13.5, weight: FontWeight.w600)),
                Text('${t('players')}: ${g['n']} · ${t('scoreN', {'n': g['score']})} · ${ago((g['t'] as num?)?.toInt() ?? 0)}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.caption),
              ],
            ),
          ),
          if (won > 0) ...[
            const CoinIcon(size: 16),
            const SizedBox(width: 4),
            Text('+${fmt(won)}', style: numStyle(13.5, color: KC.success)),
          ] else
            Text(rank == 1 ? t('winsS') : '—', style: body(13, color: KC.dim)),
        ],
      ),
    );
  }
}
