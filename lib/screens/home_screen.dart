import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../cosmetics/cosmetics.dart';
import '../game/cards.dart';
import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/playing_card.dart';
import '../widgets/premium.dart';
import 'modals.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Timer _clock;
  bool _chestWaiting = false;

  @override
  void initState() {
    super.initState();
    // Keeps the chest countdown running; no rebuilds once the chest is ready.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final waiting = AppState.I.chestLeft > 0;
      if (mounted && (waiting || _chestWaiting)) setState(() {});
      _chestWaiting = waiting;
    });
    // First visit of the day: show the daily bonus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final a = AppState.I;
      if (!a.dailyShown && !a.dailyState.claimed && mounted) {
        a.dailyShown = true;
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _open('daily');
        });
      }
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  Future<void> _open(String k) async {
    switch (k) {
      case 'shop':
        await openShop(context);
      case 'missions':
        await openMissions(context);
      case 'board':
        await openBoard(context);
      case 'profile':
        await openProfile(context);
      case 'settings':
        await openSettings(context);
      case 'daily':
        await openDaily(context);
      case 'spin':
        await openSpin(context);
      case 'chest':
        await openChestSheet(context);
      case 'inbox':
        await openInbox(context);
      case 'messages':
        await openInbox(context, messages: true);
      case 'history':
        await openHistory(context);
    }
  }

  void _goPlay(String kind) {
    final a = AppState.I;
    if (kind == 'friends') {
      a.go(Screen.friends);
    } else {
      a.kind = kind;
      a.go(Screen.tables);
    }
  }

  /// One tap to a game: online, classic, the best table you can comfortably pay for.
  void _quickPlay() {
    final a = AppState.I;
    a.kind = 'online';
    a.selMode = 'quick';
    a.selPlayers = 4;
    final id = a.p.coins >= 500 * 3 ? 'silver' : (a.p.coins >= 100 ? 'bronze' : 'practice');
    if (!a.startTable(id)) openBroke(context);
  }

  @override
  Widget build(BuildContext context) {
    final a = AppState.I;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 760 || (size.width > size.height && size.height < 520);
    final pad = MediaQuery.paddingOf(context);

    final left = <Widget>[
      _hero(),
      SectionHeader(t('playModes')),
      _modes(),
      SectionHeader(t('rewards')),
      _rewards(),
    ];
    final right = <Widget>[
      SectionHeader(t('customize')),
      _customize(),
      SectionHeader(t('recent'), action: a.p.history.isEmpty ? null : t('seeAll'), onAction: () => _open('history')),
      _recent(),
      const SizedBox(height: KS.lg),
      AdBanner(line1: t('ad'), line2: t('adSample')),
    ];

    final scroll = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(KS.lg + pad.left, KS.sm, KS.lg + pad.right, KS.xxl),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 1120 : 560),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: left)),
                    const SizedBox(width: KS.xxl),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right)),
                  ],
                )
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...left, ...right]),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: KC.bg,
      body: MenuBackground(
        child: Column(
          children: [
            SizedBox(height: pad.top),
            Padding(
              padding: EdgeInsets.fromLTRB(KS.lg + pad.left, KS.sm, KS.md + pad.right, KS.xs),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1120 : 560),
                  child: _topBar(),
                ),
              ),
            ),
            Expanded(child: scroll),
            _BottomNav(onOpen: _open),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    final a = AppState.I;
    return Row(
      children: [
        // The name gives way first, so the coins, bell and settings always stay on screen.
        Expanded(child: Align(alignment: Alignment.centerLeft, child: PressScale(
          onTap: () => _open('profile'),
          label: t('profile'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              LevelAvatar(name: a.meName, color: Color(a.p.color), level: a.level, size: KT.sz(40)),
              const SizedBox(width: 8),
              Flexible(child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: KT.sz(110)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(a.meName, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(15, weight: FontWeight.w700)),
                    FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(t('level', {'n': a.level}), style: body(11.5, color: KC.gold, weight: FontWeight.w600)),
                      if (a.p.winStreak >= 2) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: t('winStreak', {'n': a.p.winStreak}),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            AppIcon('fire', size: 13, color: KC.warning),
                            Text('${a.p.winStreak}', style: numStyle(11.5, color: KC.warning)),
                          ]),
                        ),
                      ],
                    ])),
                  ],
                ),
              )),
            ],
          ),
        ))),
        const SizedBox(width: 6),
        CoinPill(coins: a.p.coins, onTap: () => _open('shop')),
        const SizedBox(width: 6),
        FrameIconButton(icon: 'bell', onTap: () => _open('inbox'), badge: a.unreadInbox, label: t('notifications')),
        FrameIconButton(icon: 'gear', onTap: () => _open('settings'), label: t('settings')),
      ],
    );
  }

  /// Big Quick Play card showing the player's own table and cards.
  Widget _hero() {
    final a = AppState.I;
    final th = tableThemeById(a.p.tableTheme);
    final h = min(KT.sz(206), max(168.0, MediaQuery.sizeOf(context).height * .42));
    return Container(
      height: h,
      margin: const EdgeInsets.only(top: KS.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KR.xl),
        boxShadow: [...KShadow.lg, ...KShadow.glow(th.accent, .25)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KR.xl),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: FeltPainter(th, radius: KR.xl))),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.black.withValues(alpha: .55), Colors.black.withValues(alpha: .05)],
                  ),
                ),
              ),
            ),
            Positioned(right: KT.sz(4), bottom: KT.sz(16), child: _fan(KT.sz(54))),
            Padding(
              padding: EdgeInsets.all(KT.sz(18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const CrownIcon(size: 26),
                    const SizedBox(width: 6),
                    GoldText('Kachuful', size: 26, align: TextAlign.left),
                  ]),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: KT.sz(190),
                    child: Text(t('tag'), style: body(13, color: KC.ink.withValues(alpha: .85))),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: KT.sz(180),
                    child: Bob(child: KButton(label: t('quickPlay'), icon: 'bolt', onTap: _quickPlay)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fan(double cw) {
    const hand = [
      (PlayingCard(Suit.spades, 14), -14.0),
      (PlayingCard(Suit.hearts, 13), 0.0),
      (PlayingCard(Suit.diamonds, 12), 14.0),
    ];
    return SizedBox(
      width: cw * 2.5,
      height: cw * 1.75,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          for (final (c, deg) in hand)
            Transform.rotate(
              angle: deg * pi / 180,
              alignment: Alignment.bottomCenter,
              origin: Offset(0, cw * .6),
              child: CardFace(card: c, width: cw),
            ),
        ],
      ),
    );
  }

  Widget _modes() {
    final items = [
      ('online', 'globe', t('online'), t('onlineSub')),
      ('friends', 'friends', t('friends'), t('friendsSub')),
      ('cpu', 'robot', t('cpu'), t('cpuSub')),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: KS.sm + 2),
          Expanded(
            child: PressScale(
              onTap: () => _goPlay(items[i].$1),
              label: items[i].$3,
              child: GoldFrame(
                padding: EdgeInsets.symmetric(vertical: KT.sz(14), horizontal: 8),
                child: Column(
                  children: [
                    Icon3D(items[i].$2, size: KT.sz(46)),
                    SizedBox(height: KT.sz(8)),
                    Text(items[i].$3,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: display(14.5, height: 1.1)),
                    const SizedBox(height: 2),
                    Text(items[i].$4,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(11, color: KC.dim)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _rewards() {
    final a = AppState.I;
    final ds = a.dailyState;
    final cl = a.chestLeft;
    final mc = a.missionsClaimable;
    final items = [
      ('daily', 'gift', t('daily'), ds.claimed ? t('done') : t('ready'), !ds.claimed, 0),
      ('spin', 'wheel', t('spin'), a.spinFree ? t('free1') : t('left', {'n': a.adSpinsLeft}), a.spinFree, 0),
      ('chest', 'chest', t('chest'), cl > 0 ? hms(cl) : t('chestReady'), cl <= 0, 0),
      ('missions', 'mission', t('missions'), mc > 0 ? t('claim') : '${kMissions.where((m) => a.mClaimed.contains(m.id)).length}/${kMissions.length}', mc > 0, mc),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: KS.sm),
          Expanded(child: _rewardTile(items[i])),
        ],
      ],
    );
  }

  Widget _rewardTile((String, String, String, String, bool, int) it) {
    final (k, icon, label, sub, hot, badge) = it;
    final tile = GoldFrame(
      highlight: hot,
      padding: EdgeInsets.fromLTRB(4, KT.sz(12), 4, KT.sz(10)),
      child: Column(
        children: [
          Icon3D(icon, size: KT.sz(38)),
          SizedBox(height: KT.sz(6)),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, weight: FontWeight.w600)),
          Text(sub,
              maxLines: 1,
              style: numStyle(11, color: hot ? KC.gold : KC.dim, weight: FontWeight.w600)),
        ],
      ),
    );
    return PressScale(
      onTap: () => _open(k),
      label: label,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          tile,
          if (badge > 0) Positioned(top: -6, right: -4, child: KBadge(count: badge))
          else if (hot) const Positioned(top: -3, right: -2, child: KBadge()),
        ],
      ),
    );
  }

  Widget _customize() {
    final a = AppState.I;
    final cd = cardDesignById(a.p.cardDesign);
    final th = tableThemeById(a.p.tableTheme);
    Widget card(String tab, String title, String sub, Widget art) => Expanded(
          child: PressScale(
            onTap: () => a.openStore(tab),
            label: title,
            child: GoldFrame(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: KT.sz(92), child: art),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(15))),
                    AppIcon('next', size: 16, color: KC.gold),
                  ]),
                  Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, color: KC.dim)),
                ],
              ),
            ),
          ),
        );
    return Row(
      children: [
        card(
          'cards',
          t('cardStore'),
          t('designName_${cd.id}'),
          ClipRRect(
            borderRadius: BorderRadius.circular(KR.md),
            child: Container(
              decoration: BoxDecoration(gradient: KC.pageGradient(KC.purple)),
              child: Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Transform.rotate(angle: -.12, child: CardBack(width: KT.sz(46), design: cd)),
                  const SizedBox(width: 4),
                  Transform.rotate(
                      angle: .12, child: CardFace(card: const PlayingCard(Suit.hearts, 14), width: KT.sz(46), design: cd)),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(width: KS.sm + 2),
        card(
          'tables',
          t('tableThemes'),
          t('themeName_${th.id}'),
          ClipRRect(
            borderRadius: BorderRadius.circular(KR.md),
            child: CustomPaint(painter: FeltPainter(th, radius: KR.md), child: const SizedBox.expand()),
          ),
        ),
      ],
    );
  }

  Widget _recent() {
    final h = AppState.I.p.history;
    if (h.isEmpty) {
      return GoldFrame(
        child: Row(children: [
          Icon3D('history', size: KT.sz(40)),
          const SizedBox(width: 12),
          Expanded(child: Text(t('noGames'), style: Ty.bodyS)),
        ]),
      );
    }
    return GoldFrame(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(children: [for (final g in h.take(3)) HistoryRow(g)]),
    );
  }
}

/// Bottom navigation: Home, Store, Missions, Ranks, Profile.
class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.onOpen});
  final void Function(String) onOpen;

  @override
  Widget build(BuildContext context) {
    final a = AppState.I;
    final pad = MediaQuery.paddingOf(context).bottom;
    final items = [
      ('home', 'home', t('home'), 0),
      ('store', 'store', t('store'), 0),
      ('missions', 'mission', t('missions'), a.missionsClaimable),
      ('board', 'ranking', t('ranks'), 0),
      ('messages', 'chat', t('messages'), a.unreadMessages),
    ];
    return Container(
      padding: EdgeInsets.fromLTRB(6, 6, 6, max(pad, 6)),
      decoration: BoxDecoration(
        color: KC.bg2.withValues(alpha: .96),
        border: const Border(top: BorderSide(color: KC.stroke)),
        boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 24, offset: Offset(0, -8))],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: [
              for (final (k, icon, lab, badge) in items)
                Expanded(
                  child: PressScale(
                    onTap: k == 'home' ? () {} : () => k == 'store' ? a.openStore() : onOpen(k),
                    label: lab,
                    child: SizedBox(
                      height: KT.sz(54),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: KT.sz(48),
                                height: KT.sz(28),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(KR.pill),
                                  color: k == 'home' ? KC.gold.withValues(alpha: .16) : Colors.transparent,
                                ),
                                alignment: Alignment.center,
                                child: AppIcon(icon, size: KT.sz(22), color: k == 'home' ? KC.gold : KC.mute),
                              ),
                              if (badge > 0) Positioned(top: -6, right: -2, child: KBadge(count: badge)),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            lab,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: body(10.5, color: k == 'home' ? KC.gold2 : KC.mute, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
