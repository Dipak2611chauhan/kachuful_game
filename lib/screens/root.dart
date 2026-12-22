import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/playing_card.dart';
import '../widgets/premium.dart';
import '../game/cards.dart';
import 'friends_screen.dart';
import 'game_screen.dart';
import 'home_screen.dart';
import 'lang_screen.dart';
import 'lobby_screen.dart';
import 'store_screen.dart';
import 'tables_screen.dart';

/// The app's navigator, so layers drawn above it (the ad) can catch the system back button.
final appNavigator = GlobalKey<NavigatorState>();

/// Picks the screen to show from the app state, and handles the system back button.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  bool _splash = true;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1300), () {
      if (mounted) setState(() => _splash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final a = AppState.I;
        // Not const on purpose: a new widget each time makes the screen rebuild when the state changes.
        // ignore_for_file: prefer_const_constructors
        final Widget page = _splash
            ? SplashScreen()
            : switch (a.screen) {
                Screen.lang => LangScreen(),
                Screen.home => HomeScreen(),
                Screen.tables => TablesScreen(),
                Screen.friends => FriendsScreen(),
                Screen.lobby => LobbyScreen(),
                Screen.store => StoreScreen(),
                Screen.game => GameScreen(key: ValueKey('game${a.gameId}')),
              };
        final key = _splash ? 'splash' : (a.screen == Screen.game ? 'g${a.gameId}' : a.screen.name);
        return PopScope(
          canPop: !_splash && (a.screen == Screen.home || (a.screen == Screen.lang && a.p.lang.isEmpty)),
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) a.back();
          },
          child: AnimatedSwitcher(
            duration: KMotion.d(320),
            switchInCurve: KMotion.curve,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, .025), end: Offset.zero).animate(anim),
                child: child,
              ),
            ),
            child: KeyedSubtree(key: ValueKey(key), child: page),
          ),
        );
      },
    );
  }
}

/// First screen while the app gets ready: logo, a fanned hand and a loading line.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuBackground(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: KMotion.d(900),
              curve: KMotion.pop,
              builder: (_, v, child) => Transform.scale(scale: .7 + .3 * v, child: Opacity(opacity: v.clamp(0, 1), child: child)),
              child: const KachufulLogo(size: 54),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  minHeight: 4,
                  backgroundColor: Color(0x22FFFFFF),
                  color: KC.gold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(t('loading'), style: Ty.bodyS),
          ],
        ),
      ),
    );
  }
}

/// The game's wordmark: crown, fanned cards and "Kachuful" in gold.
class KachufulLogo extends StatelessWidget {
  const KachufulLogo({super.key, this.size = 44, this.cards = true});
  final double size;
  final bool cards;

  @override
  Widget build(BuildContext context) {
    const hand = [
      (PlayingCard(Suit.clubs, 13), -18.0),
      (PlayingCard(Suit.spades, 14), -6.0),
      (PlayingCard(Suit.hearts, 14), 6.0),
      (PlayingCard(Suit.diamonds, 12), 18.0),
    ];
    final cw = size * .95;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (cards)
          SizedBox(
            width: cw * 2.8,
            height: cw * 1.7,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                for (final (c, deg) in hand)
                  Transform.rotate(
                    angle: deg * pi / 180,
                    alignment: Alignment.bottomCenter,
                    origin: Offset(0, cw * .5),
                    child: CardFace(card: c, width: cw),
                  ),
                Positioned(top: 0, child: CrownIcon(size: size * .8)),
              ],
            ),
          ),
        SizedBox(height: size * .12),
        GoldText('Kachuful', size: size),
        const SizedBox(height: 2),
        Text(
          'JUDGEMENT  ·  ♠ ♥ ♣ ♦',
          style: body(11, color: KC.gold.withValues(alpha: .8), weight: FontWeight.w600).copyWith(letterSpacing: 2.5),
        ),
      ],
    );
  }
}

/// Wraps the whole app: responsive sizing, toasts, coin bursts, confetti, ads,
/// and an optional phone preview on desktop.
class RootFrame extends StatelessWidget {
  const RootFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final a = AppState.I;
        final mq = MediaQuery.of(context);
        KMotion.reduce = a.p.reduceMotion || mq.disableAnimations;
        final content = Material(
          type: MaterialType.transparency,
          child: Stack(children: [child, const _EffectsLayer(), const _AdLayer(), const _ToastLayer()]),
        );
        return LayoutBuilder(
          builder: (context, box) {
            final desktop = box.maxWidth >= 900 && box.maxHeight >= 640;
            if (desktop && a.phonePreview) {
              final h = min(880.0, box.maxHeight - 48);
              KT.update(Size(390, h));
              return Stack(children: [
                _PhoneFrame(height: h, child: content),
                Positioned(right: 20, bottom: 20, child: _PreviewToggle(on: true)),
              ]);
            }
            KT.update(box.biggest);
            return Stack(children: [
              Positioned.fill(child: content),
              if (desktop)
                // Bottom left during a game: the chat's send button is on the right.
                Positioned(
                  left: a.screen == Screen.game ? 16 : null,
                  right: a.screen == Screen.game ? null : 16,
                  bottom: 16,
                  child: _PreviewToggle(on: false),
                ),
            ]);
          },
        );
      },
    );
  }
}

class _PreviewToggle extends StatelessWidget {
  const _PreviewToggle({required this.on});
  final bool on;
  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: PressScale(
        onTap: () {
          AppState.I.phonePreview = !on;
          AppState.I.refresh();
        },
        label: on ? 'Full view' : 'Phone view',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: KC.surface2.withValues(alpha: .92),
            borderRadius: BorderRadius.circular(KR.pill),
            border: Border.all(color: KC.stroke),
            boxShadow: KShadow.sm,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            AppIcon(on ? 'table' : 'cards', size: 16, color: KC.gold2),
            const SizedBox(width: 6),
            Text(on ? 'Full view' : 'Phone view', style: body(12, color: KC.mute, weight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

/// iPhone-like frame for checking the phone look on a computer.
class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.height, required this.child});
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    const w = 414.0;
    final innerW = w - 24, innerH = height - 24;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(radius: 1, colors: [Color(0xFF241330), KC.bg]),
        ),
        alignment: Alignment.center,
        child: Container(
          width: w,
          height: height,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(60),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4A4A52), Color(0xFF16161A), Color(0xFF0C0C0F), Color(0xFF3A3A42)],
              stops: [0, .3, .7, 1],
            ),
            border: Border.all(color: const Color(0xFF6B6B74), width: 1.5),
            boxShadow: const [BoxShadow(color: Color(0xBF000000), blurRadius: 80, offset: Offset(0, 40))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(48),
            child: MediaQuery(
              data: mq.copyWith(
                size: Size(innerW, innerH),
                padding: const EdgeInsets.only(top: 47, bottom: 34),
                viewPadding: const EdgeInsets.only(top: 47, bottom: 34),
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: child),
                  Positioned(
                    top: 11,
                    left: innerW / 2 - 62,
                    child: IgnorePointer(
                      child: Container(
                        width: 124,
                        height: 35,
                        decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: innerW / 2 - 67,
                    child: IgnorePointer(
                      child: Container(
                        width: 134,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .8),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stacked notifications at the top: success, warning, error, info. Tap to close.
/// During a game they sit below the top bar so they never cover the cards or buttons.
class _ToastLayer extends StatelessWidget {
  const _ToastLayer();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: AppState.I, builder: (context, _) => _build(context));
  }

  Widget _build(BuildContext context) {
    final a = AppState.I;
    final top = MediaQuery.paddingOf(context).top + (a.screen == Screen.game ? KT.sz(60) : 8);
    return Positioned(
      top: top,
      left: 12,
      right: 12,
      child: IgnorePointer(
        ignoring: a.toasts.isEmpty,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final tItem in a.toasts.reversed)
                  _ToastCard(key: ValueKey(tItem.id), item: tItem),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({super.key, required this.item});
  final ToastItem item;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (item.type) {
      ToastType.success => ('success', KC.success),
      ToastType.warning => ('warning', KC.warning),
      ToastType.error => ('error', KC.danger),
      ToastType.info => ('info', KC.info),
    };
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: KMotion.d(320),
      curve: KMotion.pop,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.translate(offset: Offset(0, -16 * (1 - v)), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          liveRegion: true,
          child: GestureDetector(
            onTap: () => AppState.I.dismissToast(item.id),
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
              decoration: BoxDecoration(
                color: const Color(0xF2201428),
                borderRadius: BorderRadius.circular(KR.md),
                border: Border.all(color: color.withValues(alpha: .55)),
                boxShadow: [...KShadow.md, BoxShadow(color: color.withValues(alpha: .18), blurRadius: 20)],
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(color: color.withValues(alpha: .18), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: AppIcon(icon, size: 18, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.title != null) Text(item.title!, style: body(13.5, weight: FontWeight.w700)),
                        Text(item.text, style: body(13, color: item.title != null ? KC.mute : KC.ink)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Flying coins and falling confetti.
class _EffectsLayer extends StatefulWidget {
  const _EffectsLayer();

  @override
  State<_EffectsLayer> createState() => _EffectsLayerState();
}

class _Burst {
  _Burst(this.start, this.confetti);
  final DateTime start;
  final bool confetti;
  final int seed = Random().nextInt(1 << 30);
}

class _EffectsLayerState extends State<_EffectsLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _tick = AnimationController(vsync: this, duration: const Duration(seconds: 1))
    ..addListener(_onTick);
  final List<_Burst> _bursts = [];
  int _coinId = 0, _confId = 0;

  @override
  void initState() {
    super.initState();
    _coinId = AppState.I.coinBurstId;
    _confId = AppState.I.confettiId;
    AppState.I.addListener(_check);
  }

  void _check() {
    final a = AppState.I;
    // Under reduced motion the coin counter still counts up, but nothing flies.
    if (a.coinBurstId != _coinId) {
      _coinId = a.coinBurstId;
      if (!KMotion.reduce) _bursts.add(_Burst(DateTime.now(), false));
    }
    if (a.confettiId != _confId) {
      _confId = a.confettiId;
      if (!KMotion.reduce) _bursts.add(_Burst(DateTime.now(), true));
    }
    if (_bursts.isNotEmpty && !_tick.isAnimating) _tick.repeat();
  }

  void _onTick() {
    final now = DateTime.now();
    _bursts.removeWhere((b) => now.difference(b.start).inMilliseconds > (b.confetti ? 5500 : 1700));
    if (_bursts.isEmpty) _tick.stop();
    setState(() {});
  }

  @override
  void dispose() {
    AppState.I.removeListener(_check);
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_bursts.isEmpty) return const SizedBox.shrink();
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    final now = DateTime.now();
    final kids = <Widget>[];
    for (final b in _bursts) {
      final ms = now.difference(b.start).inMilliseconds.toDouble();
      final r = Random(b.seed);
      if (b.confetti) {
        const cols = [Color(0xFFF5C451), Color(0xFFFF6B7F), Color(0xFF56D1B9), Color(0xFFA597FF), Colors.white];
        for (var i = 0; i < 70; i++) {
          final x = r.nextDouble() * size.width;
          final dur = 2000 + r.nextDouble() * 2500;
          final delay = r.nextDouble() * 800;
          final p = ((ms - delay) / dur).clamp(0.0, 1.0);
          if (ms < delay || p >= 1) continue;
          kids.add(
            Positioned(
              left: x,
              top: -20 + p * (size.height * 1.1),
              child: Transform.rotate(
                angle: p * 4 * pi,
                child: Container(width: 9, height: 14, color: cols[i % 5]),
              ),
            ),
          );
        }
      } else {
        final cx = size.width / 2 - 15, cy = size.height / 2 - 15;
        // Fly to the real coin pill when one is on screen, else to the top centre.
        final layer = context.findRenderObject() as RenderBox?;
        final g = CoinPill.targetCentre;
        final local = (g != null && layer != null && layer.hasSize) ? layer.globalToLocal(g) : null;
        final tx = (local?.dx ?? size.width / 2) - 15, ty = (local?.dy ?? top + 30) - 15;
        for (var i = 0; i < 12; i++) {
          final sx = cx + (r.nextDouble() - .5) * 160, sy = cy + (r.nextDouble() - .5) * 120;
          final dur = 900 + i * 45.0;
          final p = (ms / dur).clamp(0.0, 1.0);
          if (p >= 1) continue;
          double x, y, s, o;
          if (p < .35) {
            final q = Curves.easeOut.transform(p / .35);
            x = cx + (sx - cx) * q;
            y = cy + (sy - cy) * q;
            s = .3 + .8 * q;
            o = q;
          } else {
            final q = Curves.easeIn.transform((p - .35) / .65);
            x = sx + (tx - sx) * q;
            y = sy + (ty - sy) * q;
            s = 1.1 - .5 * q;
            o = 1;
          }
          kids.add(
            Positioned(
              left: x,
              top: y,
              child: Opacity(
                opacity: o,
                child: Transform.scale(scale: s, child: const Icon3D('coin', size: 30)),
              ),
            ),
          );
        }
      }
    }
    return Positioned.fill(
      child: IgnorePointer(child: Stack(children: kids)),
    );
  }
}

/// Test video ad shown by TestAdService. It is clearly labelled "Test ad". A rewarded video
/// only reports [AdOutcome.completed] after the countdown has fully run and Collect is tapped.
/// Closing early reports skipped; a load failure reports failed. No reward is ever given here.
class _AdLayer extends StatefulWidget {
  const _AdLayer();

  @override
  State<_AdLayer> createState() => _AdLayerState();
}

enum _AdPhase { loading, playing, ready, failed }

/// An invisible page kept on top while an ad is showing. Without it the system back button would
/// close the popup underneath the ad, and its reward would be lost.
class _AdGuardRoute extends PopupRoute<void> {
  _AdGuardRoute(this.onBack);
  final VoidCallback onBack;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) onBack();
        },
        child: const SizedBox.expand(),
      );
}

class _AdLayerState extends State<_AdLayer> {
  AdRequest? _ad;
  _AdPhase _phase = _AdPhase.loading;
  int _left = 0, _total = 1;
  Timer? _t;
  _AdGuardRoute? _guard;

  @override
  void initState() {
    super.initState();
    AppState.I.addListener(_check);
  }

  void _check() {
    final a = AppState.I.ad;
    if (a == _ad) return;
    _t?.cancel();
    final old = _guard;
    _guard = null;
    if (old != null && old.isActive) old.navigator?.removeRoute(old);
    if (a != null) {
      final g = _guard = _AdGuardRoute(_close);
      appNavigator.currentState?.push(g);
    }
    setState(() {
      _ad = a;
      _phase = _AdPhase.loading;
    });
    if (a == null) return;
    // Simulated network load.
    _t = Timer(const Duration(milliseconds: 900), () {
      if (!mounted || _ad != a) return;
      if (a.simulateFailure) {
        setState(() => _phase = _AdPhase.failed);
        _t = Timer(const Duration(milliseconds: 1400), () => a.finish(AdOutcome.failed));
        return;
      }
      setState(() {
        _phase = _AdPhase.playing;
        _total = a.rewarded ? 6 : 4;
        _left = _total;
      });
      _t = Timer.periodic(const Duration(seconds: 1), (tm) {
        if (!mounted) return tm.cancel();
        setState(() => _left--);
        if (_left <= 0) {
          tm.cancel();
          setState(() => _phase = _AdPhase.ready);
        }
      });
    });
  }

  void _close() {
    final ad = _ad;
    if (ad == null) return;
    if (_phase == _AdPhase.ready) {
      ad.finish(AdOutcome.completed);
    } else if (_phase == _AdPhase.failed) {
      ad.finish(AdOutcome.failed);
    } else {
      // Interstitials have nothing to earn, so closing one early is fine.
      ad.finish(ad.rewarded ? AdOutcome.skipped : AdOutcome.completed);
    }
  }

  @override
  void dispose() {
    AppState.I.removeListener(_check);
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null) return const SizedBox.shrink();
    final h = min(300.0, MediaQuery.sizeOf(context).height * .44);
    Widget stage;
    switch (_phase) {
      case _AdPhase.loading:
        stage = Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox.square(dimension: 36, child: CircularProgressIndicator(strokeWidth: 3, color: KC.gold)),
          const SizedBox(height: 14),
          Text(t('adLoading'), style: body(14, color: Colors.white70, weight: FontWeight.w600)),
        ]);
      case _AdPhase.failed:
        stage = Column(mainAxisSize: MainAxisSize.min, children: [
          const AppIcon('warning', size: 40, color: KC.warning),
          const SizedBox(height: 12),
          Text(t('adFailedT'), style: body(16, color: Colors.white, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(t('adFailed'), textAlign: TextAlign.center, style: body(13, color: Colors.white70)),
        ]);
      case _AdPhase.playing:
      case _AdPhase.ready:
        stage = Column(mainAxisSize: MainAxisSize.min, children: [
          const AppIcon('video', size: 44, color: Colors.white),
          const SizedBox(height: 10),
          Text(t('testAd'), style: body(24, color: Colors.white, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(t('adSample'), textAlign: TextAlign.center, style: body(13, color: Colors.white70, weight: FontWeight.w500)),
        ]);
    }
    final ready = _phase == _AdPhase.ready;
    return Positioned.fill(
      child: Container(
        color: const Color(0xE6000000),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFF101018),
            borderRadius: BorderRadius.circular(KR.lg),
            border: Border.all(color: KC.stroke),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: Row(
                  children: [
                    KTag(t('testAdTag'), color: KC.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _phase == _AdPhase.playing
                            ? (ad.rewarded ? t('reward', {'s': _left}) : '${_left}s')
                            : (ready && ad.rewarded ? t('adEarned') : ''),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(13, color: const Color(0xFFBBBBBB), weight: FontWeight.w500),
                      ),
                    ),
                    if (ready)
                      KButton(
                        label: ad.rewarded ? t('collect') : t('skip'),
                        size: 'sm',
                        expand: false,
                        onTap: _close,
                      )
                    else
                      PressScale(
                        onTap: _close,
                        label: t('closeBtn'),
                        child: const SizedBox.square(
                          dimension: 44,
                          child: Center(child: AppIcon('close', size: 18, color: Colors.white70)),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                height: h,
                width: double.infinity,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF2B2D8F), Color(0xFF8A2BE2)]),
                ),
                child: stage,
              ),
              SizedBox(
                height: 4,
                child: LinearProgressIndicator(
                  value: _phase == _AdPhase.loading ? null : (ready ? 1 : 1 - _left / _total),
                  backgroundColor: const Color(0xFF333333),
                  color: KC.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, required this.onBack, required this.onCoins});
  final String title;
  final VoidCallback onBack;
  final VoidCallback onCoins;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FrameIconButton(icon: 'back', onTap: onBack, label: t('home')),
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(title, style: Ty.h2)),
          ),
        ),
        const SizedBox(width: 8),
        CoinPill(coins: AppState.I.p.coins, onTap: onCoins),
      ],
    );
  }
}
