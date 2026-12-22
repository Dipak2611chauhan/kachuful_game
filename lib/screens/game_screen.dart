import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../cosmetics/cosmetics.dart';
import '../game/cards.dart';
import '../game/game_controller.dart';
import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/playing_card.dart';
import '../widgets/premium.dart';
import 'modals.dart';

/// Seat positions around the table, in percent of the table (x, y).
/// Seat 0 (you) is always at the bottom.
const Map<int, List<Offset>> _seatPos = {
  3: [Offset(50, 86), Offset(14, 30), Offset(86, 30)],
  4: [Offset(50, 86), Offset(10, 46), Offset(50, 11), Offset(90, 46)],
  5: [Offset(50, 86), Offset(10, 58), Offset(25, 12), Offset(75, 12), Offset(90, 58)],
  6: [Offset(50, 86), Offset(10, 66), Offset(10, 28), Offset(50, 10), Offset(90, 28), Offset(90, 66)],
};

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

/// A chat message (also shown as a bubble over the player's seat for a moment).
class _Msg {
  _Msg(this.player, this.text) : at = DateTime.now();
  final int player;
  final String text;
  final DateTime at;
  final int id = ++_seq;
  static int _seq = 0;
}

class _GameScreenState extends State<GameScreen> {
  late GameController game;
  late final Lobby lobby;
  final Random _rng = Random();
  bool _chatOpen = false;
  int _unread = 0;
  final List<_Msg> _chat = [];
  int? _typing; // a simulated player who is typing
  (String, String)? _banner; // round banner on the felt
  final List<_Msg> _bubbles = [];
  final TextEditingController _chatInput = TextEditingController();
  final ScrollController _chatScroll = ScrollController();
  String? _ticker;
  int _tickerId = 0;
  int _payout = 0;
  bool _doubled = false;
  bool _adBusy = false;
  String _gameId = '';
  bool _finished = false;
  bool _leaving = false; // Play again / Home was tapped (stops a second tap)

  AppState get a => AppState.I;

  @override
  void initState() {
    super.initState();
    lobby = a.lobby!;
    a.gameBack = _confirmLeave;
    game = _newGame();
    game.start();
  }

  GameController _newGame() {
    final players = <Player>[
      for (final s in lobby.seats) Player(s.me ? '' : s.name, s.me ? a.p.color : s.color, isHuman: s.me),
    ];
    return GameController(
      players: players,
      rounds: kModes[lobby.mode]!,
      speed: a.p.speed == 'fast' ? .55 : 1,
      onEvent: _onEvent,
    );
  }

  String pname(int i) => i == 0 ? a.meName : game.players[i].name;

  /// Short message above your hand (who called, who took the hand).
  /// It never covers the table, your cards or buttons.
  void _tick(String s) {
    final id = ++_tickerId;
    setState(() => _ticker = s);
    Timer(const Duration(milliseconds: 1700), () {
      if (mounted && _tickerId == id) setState(() => _ticker = null);
    });
  }

  void _onEvent(String e, Map<String, Object?> d) {
    switch (e) {
      case 'roundStart':
        final b = (
          game.roundIndex == 0 ? t('letsPlay') : t('round', {'a': game.roundIndex + 1, 'b': game.rounds.length}),
          '${t('trump')} ${game.trump.symbol} ${tm('suits', _suitKey(game.trump))} · ${t('cardsEach', {'n': game.cardsThisRound})}',
        );
        setState(() => _banner = b);
        Timer(const Duration(milliseconds: 1900), () {
          if (mounted && _banner == b) setState(() => _banner = null);
        });
      case 'bid':
        a.sfx('bid');
        _tick(t('called', {'p': pname(d['p'] as int), 'b': d['b']}));
      case 'card':
        a.sfx('card');
      case 'trick':
        final w = d['w'] as int;
        a.sfx(w == 0 ? 'win' : 'take');
        _tick(w == 0 ? t('youWon') : t('takes', {'p': pname(w)}));
        if (w != 0 && _rng.nextDouble() < .18) _say(w, tl('ch')[[0, 2, 4][_rng.nextInt(3)]]);
      case 'myTurn':
        a.vibrate(40);
      case 'timeUp':
        a.toast(t('timeUp'), type: ToastType.warning);
      case 'roundEnd':
        if (d['over'] == true) {
          _finishGame();
        } else {
          a.sfx(game.me.history.last.points > 0 ? 'win' : 'take');
        }
    }
  }

  static String _suitKey(Suit s) => const ['S', 'D', 'C', 'H'][s.index];

  void _finishGame() {
    if (_finished) return;
    _finished = true;
    final me = game.me;
    _gameId = 'winX2:${DateTime.now().microsecondsSinceEpoch}';
    _payout = a.finishGame(
      rank: game.rankOf(0),
      total: me.total,
      hits: me.history.where((x) => x.points > 0).length,
      rounds: me.history.length,
    );
  }

  void _say(int i, String text) {
    final m = _Msg(i, text);
    setState(() {
      _chat.add(m);
      _bubbles.add(m);
      if (!_chatOpen && i != 0) _unread++;
    });
    Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _bubbles.remove(m));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScroll.hasClients) {
        _chatScroll.animateTo(0, duration: KMotion.base, curve: KMotion.curve);
      }
    });
  }

  void _send(String text) {
    final s = text.trim();
    if (s.isEmpty) return;
    a.sfx('tap');
    _chatInput.clear();
    _say(0, s.length > 80 ? s.substring(0, 80) : s);
    // Simulated players answer sometimes, after a short "typing…".
    if (_rng.nextDouble() < .65 && _typing == null) {
      final who = 1 + _rng.nextInt(game.n - 1);
      final lines = tl('ch');
      Timer(Duration(milliseconds: 400 + _rng.nextInt(400)), () {
        if (!mounted) return;
        setState(() => _typing = who);
        Timer(Duration(milliseconds: 1100 + _rng.nextInt(800)), () {
          if (!mounted) return;
          setState(() => _typing = null);
          _say(who, lines[[0, 4, 5, 3][_rng.nextInt(4)]]);
        });
      });
    }
  }

  void _toggleChat() {
    setState(() {
      _chatOpen = !_chatOpen;
      if (_chatOpen) _unread = 0;
    });
  }

  @override
  void dispose() {
    if (a.gameBack == _confirmLeave) a.gameBack = null;
    _chatInput.dispose();
    _chatScroll.dispose();
    game.dispose();
    super.dispose();
  }

  void _playAgain() {
    if (_leaving) return;
    _leaving = true;
    game.halt();
    a.maybeInterstitial(() => a.playAgain(() => openBroke(context)), skip: _doubled);
  }

  void _home() {
    if (_leaving) return;
    _leaving = true;
    game.halt();
    a.maybeInterstitial(() => a.go(Screen.home), skip: _doubled);
  }

  Future<void> _confirmLeave() async {
    if (game.phase == Phase.gameOver) {
      _home();
      return;
    }
    final leave = await showConfirm(
      context,
      icon: 'exit',
      title: t('leaveQ'),
      message: lobby.entry > 0 ? t('leaveSub') : t('leaveSub2'),
      confirm: t('leave'),
      cancel: t('stay'),
      danger: true,
    );
    if (!mounted) return;
    if (leave == true) {
      // The game can end while the question is open; it has already been counted then.
      if (game.phase == Phase.gameOver) return _home();
      game.halt();
      a.leaveGame();
    }
  }

  void _showScores() {
    showSheet(context, (ctx) {
      final r = game.me.history.length;
      return Column(
        children: [
          SheetHead(icon: 'chart', title: t('sb'), sub: t('played', {'a': r, 'b': game.rounds.length})),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: const TableBorder(horizontalInside: BorderSide(color: KC.stroke)),
              children: [
                TableRow(
                  children: [_cell('#', head: true), for (var i = 0; i < game.n; i++) _cell(pname(i), head: true)],
                ),
                for (var k = 0; k < r; k++)
                  TableRow(
                    children: [
                      _cell('${k + 1}'),
                      for (final p in game.players)
                        _cell(
                          '${p.history[k].points}',
                          bad: p.history[k].points == 0,
                          small: '(${p.history[k].won}/${p.history[k].bid})',
                        ),
                    ],
                  ),
                TableRow(
                  children: [_cell(t('total'), head: true), for (final p in game.players) _cell('${p.total}', head: true)],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GoldButton(label: t('back'), onTap: () => Navigator.of(ctx).pop()),
        ],
      );
    });
  }

  Widget _cell(String text, {bool head = false, bool bad = false, String? small}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: text),
              if (small != null) TextSpan(text: ' $small', style: body(11, color: KC.dim)),
            ],
          ),
          textAlign: TextAlign.center,
          style: numStyle(head ? 14.5 : 14, color: head ? KC.gold2 : (bad ? KC.danger : KC.ink)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final th = tableThemeById(a.p.tableTheme);
    return Scaffold(
      backgroundColor: KC.bg,
      // The table keeps its size when the keyboard opens; the chat panel moves up instead.
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(gradient: KC.pageGradient(th.accent)),
        child: ListenableBuilder(
          listenable: game,
          builder: (context, _) {
            final showResults = game.phase == Phase.roundOver || game.phase == Phase.gameOver;
            final pad = MediaQuery.paddingOf(context);
            final size = MediaQuery.sizeOf(context);
            final wideChat = size.width >= 820 && size.height >= 560;
            // Short landscape screens: table on the left, your call and cards on the right.
            final landscape = size.width > size.height && size.height < 560;
            final main = Column(
              children: [
                _topBar(pad),
                if (landscape)
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Padding(padding: EdgeInsets.only(left: pad.left), child: _table(th))),
                        SizedBox(
                          width: _dockWidth(size),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: pad.bottom, right: pad.right),
                            child: SingleChildScrollView(
                              reverse: true,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minHeight: size.height - pad.top - KT.sz(60) - pad.bottom),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [_dock(size)],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Expanded(child: _table(th)),
                  Padding(
                    padding: EdgeInsets.only(bottom: pad.bottom, left: pad.left, right: pad.right),
                    child: _dock(size),
                  ),
                ],
              ],
            );
            return Stack(
              children: [
                // Always the same row, so opening the chat doesn't deal the cards again.
                Row(children: [
                  Expanded(child: main),
                  if (wideChat && _chatOpen) SizedBox(width: 340, child: _chatPanel(pad, side: true)),
                ]),
                if (!wideChat && _chatOpen) _chatPanel(pad, side: false),
                if (showResults) _results(),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---------------- top bar ----------------

  Widget _topBar(EdgeInsets pad) {
    final sum = game.bidSum;
    final all = game.players.every((p) => p.bid != null);
    return LayoutBuilder(
      builder: (context, box) {
        final small = box.maxWidth < 560;
        return Container(
          padding: EdgeInsets.fromLTRB(8 + pad.left, pad.top + 6, 8 + pad.right, 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [KC.bg.withValues(alpha: .92), KC.bg.withValues(alpha: .55)],
            ),
            border: const Border(bottom: BorderSide(color: KC.stroke)),
          ),
          child: Row(
            children: [
              FrameIconButton(icon: 'back', onTap: _confirmLeave, label: t('leave')),
              const SizedBox(width: 4),
              Flexible(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      InfoChip(
                        child: Text(
                          small
                              ? '${game.roundIndex + 1}/${game.rounds.length}'
                              : '${t('round', {'a': game.roundIndex + 1, 'b': game.rounds.length})} · ${t('cards', {'n': game.cardsThisRound})}',
                          style: numStyle(12.5, weight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InfoChip(
                        highlight: true,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!small) Text('${t('trump')} '),
                            Text(
                              game.trump.symbol,
                              style: body(17, color: game.trump.isRed ? const Color(0xFFFF6B7F) : KC.ink, height: 1),
                            ),
                            const SizedBox(width: 4),
                            Text(tm('suits', _suitKey(game.trump)), style: body(12.5, color: KC.gold2, weight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      InfoChip(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              if (!small) TextSpan(text: '${t('calls')} '),
                              TextSpan(text: '$sum/${game.cardsThisRound}', style: numStyle(12.5, color: KC.gold2)),
                              if (all) TextSpan(text: sum > game.cardsThisRound ? ' ▲' : ' ▼'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconTile(icon: 'chat', size: 38, onTap: _toggleChat, badge: _unread, label: t('chat')),
              const SizedBox(width: 4),
              IconTile(icon: 'chart', size: 38, onTap: _showScores, label: t('sb')),
              const SizedBox(width: 4),
              IconTile(
                icon: a.p.sound ? 'speaker' : 'mute',
                size: 38,
                label: t('sound'),
                onTap: () {
                  a.p.sound = !a.p.sound;
                  a.save();
                  setState(() {});
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- table ----------------

  Offset _dir(int i, List<Offset> pos) {
    final dx = pos[i].dx - 50;
    final dy = pos[i].dy - 50;
    final l = sqrt(dx * dx + dy * dy);
    return l == 0 ? Offset.zero : Offset(dx / l, dy / l);
  }

  /// The table with the round banner ("Round 2 of 7 · trump ♥") laid over the felt.
  Widget _table(TableTheme th) {
    final b = _banner;
    return Stack(
      children: [
        Positioned.fill(child: _tableCore(th)),
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: AnimatedSwitcher(
                duration: KMotion.d(320),
                transitionBuilder: (c, an) => FadeTransition(
                  opacity: an,
                  child: ScaleTransition(scale: Tween(begin: .8, end: 1.0).animate(CurvedAnimation(parent: an, curve: KMotion.pop)), child: c),
                ),
                child: b == null
                    ? const SizedBox.shrink()
                    : Container(
                        key: ValueKey(b),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xE6120A16),
                          borderRadius: BorderRadius.circular(KR.lg),
                          border: Border.all(color: KC.gold.withValues(alpha: .7), width: 1.5),
                          boxShadow: [...KShadow.lg, ...KShadow.glow(KC.gold, .25)],
                        ),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          GoldText(b.$1, size: 24),
                          const SizedBox(height: 2),
                          Text(b.$2, textAlign: TextAlign.center, style: body(13.5, color: KC.ink, weight: FontWeight.w600)),
                        ]),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tableCore(TableTheme th) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final h = box.maxHeight;
          final short = min(w, h);
          final cw = (short * 0.19).clamp(38.0, 82.0);
          final pos = _seatPos[game.n]!;
          final radius = min(w, h) * 0.36;
          final rimW = (short * .035).clamp(7.0, 14.0);
          final avatar = (short * .14).clamp(32.0, 48.0);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Rim and felt in the equipped table theme.
              Positioned.fill(
                child: RepaintBoundary(
                  child: Container(
                    padding: EdgeInsets.all(rimW),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: th.rim,
                      ),
                      boxShadow: const [BoxShadow(color: Color(0xA6000000), blurRadius: 40, offset: Offset(0, 18))],
                    ),
                    child: Container(
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(max(0.0, radius - rimW)),
                        border: Border.all(color: th.line.withValues(alpha: .75), width: 1.5),
                      ),
                      child: CustomPaint(painter: FeltPainter(th, radius: max(0.0, radius - rimW))),
                    ),
                  ),
                ),
              ),
              // Trump emblem in the middle.
              Center(
                child: Container(
                  width: short * 0.36,
                  height: short * 0.36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: th.line.withValues(alpha: .22), width: 1.5),
                  ),
                  child: Text(
                    game.trump.symbol,
                    style: body(short * 0.18 / KT.scale,
                        color: game.trump.isRed ? const Color(0x38FF3B5C) : const Color(0x33000000), height: 1),
                  ),
                ),
              ),
              // Players.
              for (var i = 0; i < game.n; i++)
                Align(alignment: Alignment(pos[i].dx / 50 - 1, pos[i].dy / 50 - 1), child: _seat(i, avatar)),
              // Cards played in this trick.
              for (final tp in game.trick) _trickCard(tp, cw, w, h, pos),
              // Chat bubbles over the players.
              for (final bb in _bubbles)
                Align(
                  key: ValueKey(bb.id),
                  alignment: Alignment(
                    (pos[bb.player].dx.clamp(22, 78)) / 50 - 1,
                    (pos[bb.player].dy / 50 - 1 - (bb.player == 0 ? 0.3 : 0.34)).clamp(-1.0, 1.0),
                  ),
                  child: IgnorePointer(child: _bubble(bb.text)),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _bubble(String text) => TweenAnimationBuilder<double>(
        tween: Tween(begin: .6, end: 1),
        duration: KMotion.d(260),
        curve: KMotion.pop,
        builder: (context, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 170),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF0),
            borderRadius: BorderRadius.circular(14),
            boxShadow: KShadow.md,
          ),
          child: Text(text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: body(12.5, color: const Color(0xFF2A1406), weight: FontWeight.w600)),
        ),
      );

  Widget _trickCard(TrickPlay tp, double cw, double w, double h, List<Offset> pos) {
    final d = _dir(tp.player, pos);
    final from = Offset(d.dx * w * 0.6, d.dy * h * 0.6);
    final to = Offset(d.dx * cw * 0.8, d.dy * cw * 0.62);
    final isWinner = (game.phase == Phase.trickDone || game.phase == Phase.collecting) && game.trickWinner == tp.player;
    final collecting = game.phase == Phase.collecting;
    final wd = game.trickWinner == null ? Offset.zero : _dir(game.trickWinner!, pos);
    return Center(
      key: ValueKey('t${game.roundIndex}-${tp.card}'),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: collecting ? 1 : 0),
        duration: KMotion.d(500),
        curve: Curves.easeIn,
        builder: (context, c, child) => Transform.translate(
          offset: Offset(wd.dx * w * 0.5 * c, wd.dy * h * 0.5 * c),
          child: Transform.scale(scale: 1 - .6 * c, child: Opacity(opacity: 1 - c, child: child)),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: KMotion.reduce ? 1.0 : 0.0, end: 1.0),
          duration: KMotion.d(380),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Transform.translate(
            offset: Offset.lerp(from, to, t)!,
            child: Transform.rotate(
              angle: d.dx * 0.15 * t,
              child: Opacity(opacity: max(0.0, min(1.0, t)), child: child),
            ),
          ),
          child: CardFace(card: tp.card, width: cw, isTrump: tp.card.suit == game.trump, glow: isWinner),
        ),
      ),
    );
  }

  Widget _seat(int i, double size) {
    final p = game.players[i];
    final active = (game.phase == Phase.bidding || game.phase == Phase.playing) && game.turn == i;
    final avatar = PlayerAvatar(
      name: pname(i),
      color: Color(i == 0 ? a.p.color : p.colorValue),
      size: size,
      active: active,
      dealer: i == game.dealer,
    );
    final status = _statusChip(p, active && i != 0);
    if (i == 0) {
      return Row(mainAxisSize: MainAxisSize.min, children: [avatar, const SizedBox(width: 8), status]);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
          decoration: BoxDecoration(color: const Color(0x8C000000), borderRadius: BorderRadius.circular(KR.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 70),
                child: Text(pname(i), maxLines: 1, overflow: TextOverflow.ellipsis, style: body(11.5, weight: FontWeight.w600)),
              ),
              const SizedBox(width: 5),
              const CardBack(width: 9),
              const SizedBox(width: 3),
              Text('${p.hand.length}', style: numStyle(11)),
            ],
          ),
        ),
        const SizedBox(height: 3),
        status,
      ],
    );
  }

  Widget _statusChip(Player p, bool thinking) {
    final bid = p.bid;
    var bg = const Color(0xA6000000);
    var border = KC.stroke;
    var fg = KC.ink;
    if (bid != null && p.won == bid) {
      bg = KC.successDeep;
      border = KC.success;
    } else if (bid != null && p.won > bid) {
      bg = const Color(0xFF7A1530);
      border = KC.danger;
    } else if (bid == null) {
      fg = KC.mute;
    }
    final text = bid == null ? (thinking ? t('thinking') : t('calling')) : '${t('won')} ${p.won}/$bid';
    return AnimatedContainer(
      duration: KMotion.base,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(KR.pill), border: Border.all(color: border)),
      child: Text(text, style: numStyle(11.5, color: fg, weight: FontWeight.w600)),
    );
  }

  // ---------------- calling (bid) panel ----------------

  /// Sits in the dock above your hand, so the table and other players stay visible.
  Widget _bidPanel(bool compact) {
    final n = game.cardsThisRound;
    final blocked = game.forbiddenBid(0);
    final suggestion = game.suggestBid(0);
    final bs = KT.sz(compact ? 38 : 44);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: EdgeInsets.fromLTRB(12, compact ? 8 : 10, 12, compact ? 8 : 10),
        decoration: BoxDecoration(
          color: KC.surface.withValues(alpha: .94),
          borderRadius: BorderRadius.circular(KR.lg),
          border: Border.all(color: KC.strokeStrong),
          boxShadow: KShadow.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(t('yourCall'), style: display(16, color: KC.gold2)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t('howMany', {'n': n}),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: body(11.5, color: KC.mute),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 6 : 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 7,
              runSpacing: 7,
              children: [
                for (var b = 0; b <= n; b++) _bidButton(b, bs, disabled: b == blocked, suggested: b == suggestion),
              ],
            ),
            if (!compact) ...[
              const SizedBox(height: 6),
              Text(
                blocked >= 0
                    ? '${t('blocked', {'f': blocked, 'n': n})} ${t('sug')}'
                    : '${t('soFar', {'s': game.bidSum, 'n': n})} ${t('sug')}',
                textAlign: TextAlign.center,
                maxLines: 2,
                style: body(11, color: KC.dim),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bidButton(int b, double s, {required bool disabled, required bool suggested}) {
    return PressScale(
      onTap: disabled
          ? null
          : () {
              a.vibrate(20);
              game.placeBid(0, b);
            },
      sound: null,
      label: '${t('yourCall')} $b',
      child: Opacity(
        opacity: disabled ? 0.3 : 1.0,
        child: Container(
          width: s,
          height: s,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: suggested ? KC.goldGradient : const LinearGradient(colors: [KC.surface3, KC.surface2]),
            border: Border.all(color: suggested ? KC.gold2 : KC.strokeStrong, width: suggested ? 2 : 1),
            boxShadow: [
              if (suggested) BoxShadow(color: KC.gold.withValues(alpha: 0.5), blurRadius: 14),
              ...KShadow.sm,
            ],
          ),
          child: Text(
            '$b',
            style: display(19, color: suggested ? KC.goldInk : KC.ink, height: 1)
                .copyWith(decoration: disabled ? TextDecoration.lineThrough : null),
          ),
        ),
      ),
    );
  }

  // ---------------- your hand ----------------

  Widget _dock(Size screen) {
    final myTurn = game.phase == Phase.playing && game.turn == 0;
    final myCall = game.phase == Phase.bidding && game.turn == 0;
    final legal = myTurn ? game.legalCards(0) : const <PlayingCard>[];
    final compact = screen.height < 560;

    String hint = '';
    if (myTurn) {
      hint = game.trick.isEmpty ? t('lead') : t('follow', {'s': game.trick.first.card.suit.symbol});
    } else if (game.phase == Phase.bidding) {
      hint = myCall ? t('makeCall') : t('isCalling', {'p': pname(game.turn)});
    } else if (game.phase == Phase.playing) {
      hint = t('isPlaying', {'p': pname(game.turn)});
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (myCall) _bidPanel(compact),
          SizedBox(
            height: 20,
            child: Text(
              // What just happened (who called, who took the hand) shows here when it is not your move.
              (myTurn || myCall) ? hint : (_ticker ?? hint),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(13, color: (myTurn || myCall) ? KC.gold2 : KC.mute, weight: FontWeight.w600),
            ),
          ),
          SizedBox(
            height: 8,
            child: (myTurn || myCall) && game.deadline != null
                ? Center(child: _TurnTimer(key: ValueKey(game.deadline), deadline: game.deadline!))
                : null,
          ),
          LayoutBuilder(builder: (context, box) => _hand(box.maxWidth, screen, myTurn, legal)),
        ],
      ),
    );
  }

  /// Width of the call and cards column on short landscape screens.
  double _dockWidth(Size screen) => min(440.0, screen.width * .46);

  /// Card width that always fits: by the screen width and by the screen height.
  double _handCardWidth(double maxW, Size screen) {
    final byWidth = maxW / 5.4;
    final byHeight = screen.height * (screen.height < 560 ? .13 : .105);
    final cap = screen.shortestSide >= 700 ? 104.0 : 84.0;
    return min(cap, min(byWidth, byHeight)).clamp(36.0, cap);
  }

  Widget _hand(double maxW, Size screen, bool myTurn, List<PlayingCard> legal) {
    final cards = game.me.hand;
    final cw = _handCardWidth(maxW, screen);
    final ch = cw * 1.4;
    final lift = cw * .22;
    if (cards.isEmpty) return SizedBox(height: ch + lift * 1.5);
    final avail = min(maxW, 760.0);
    final step = cards.length == 1 ? 0.0 : min(cw * 0.78, (avail - cw) / (cards.length - 1));
    final total = cw + step * (cards.length - 1);
    final left0 = (maxW - total) / 2;
    final mid = (cards.length - 1) / 2;
    return SizedBox(
      width: maxW,
      height: ch + lift * 1.5,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < cards.length; i++)
            _handCard(cards[i], i, left0 + step * i, i - mid, cw, lift, myTurn, legal.contains(cards[i])),
        ],
      ),
    );
  }

  Widget _handCard(PlayingCard c, int i, double left, double d, double cw, double lift, bool myTurn, bool isLegal) {
    final canPlay = myTurn && isLegal;
    final delay = (i * 80) / (450 + i * 80);
    return Positioned(
      key: ValueKey('h${game.roundIndex}-$c'),
      left: left,
      top: lift + min(lift * .5, d * d * 1.2),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: KMotion.reduce ? 1.0 : 0.0, end: 1.0),
        duration: KMotion.d(450 + i * 80),
        curve: Interval(min(0.9, delay), 1, curve: Curves.easeOutBack),
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, -260 * (1 - t)),
          child: Opacity(opacity: max(0.0, min(1.0, t)), child: child),
        ),
        child: Semantics(
          container: true,
          button: canPlay,
          onTap: canPlay ? () => game.playCard(0, c) : null,
          excludeSemantics: true,
          label: '${c.rankLabel} ${c.suit.symbol}',
          child: GestureDetector(
            onTap: canPlay
                ? () {
                    a.vibrate(20);
                    game.playCard(0, c);
                  }
                : null,
            child: Transform.rotate(
              angle: d * 0.04,
              child: AnimatedSlide(
                offset: canPlay ? const Offset(0, -0.14) : Offset.zero,
                duration: KMotion.fast,
                child: CardFace(card: c, width: cw, isTrump: c.suit == game.trump, dimmed: myTurn && !isLegal),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- chat ----------------

  Widget _chatPanel(EdgeInsets pad, {required bool side}) {
    final screenH = MediaQuery.sizeOf(context).height;
    final kb = MediaQuery.viewInsetsOf(context).bottom;
    final free = screenH - kb - pad.top;
    final screen = MediaQuery.sizeOf(context);
    // Short landscape screens: the chat covers the table only, so your cards stay playable.
    final landscape = !side && screen.width > screen.height && screenH < 560;
    final height = side
        ? free
        : landscape
            ? (kb > 0 ? free - 8 : free - KT.sz(56))
            : min(min(screenH * .62, 520.0), free - 8);
    final panel = Container(
      decoration: BoxDecoration(
        color: KC.surface.withValues(alpha: .98),
        borderRadius: side ? null : const BorderRadius.vertical(top: Radius.circular(KR.xl)),
        border: side ? const Border(left: BorderSide(color: KC.stroke)) : Border.all(color: KC.strokeStrong),
        boxShadow: KShadow.lg,
      ),
      padding: EdgeInsets.fromLTRB(12, side ? pad.top + 10 : 10, 12 + (side ? pad.right : 0), 10 + (side && kb > 0 ? kb : pad.bottom)),
      child: Column(
        children: [
          Row(
            children: [
              AppIcon('chat', size: 20, color: KC.gold),
              const SizedBox(width: 8),
              Expanded(child: Text(t('chat'), style: Ty.h3)),
              PressScale(
                onTap: _toggleChat,
                label: t('closeBtn'),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .08)),
                  child: AppIcon('close', size: 16, color: KC.mute),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _chat.isEmpty && _typing == null
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon3D('chat', size: 44),
                      const SizedBox(height: 10),
                      Text(t('chatEmpty'), textAlign: TextAlign.center, style: Ty.bodyS),
                    ]),
                  )
                : ListView.builder(
                    controller: _chatScroll,
                    reverse: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _chat.length + (_typing != null ? 1 : 0),
                    itemBuilder: (context, k) {
                      if (_typing != null) {
                        if (k == 0) return _typingRow(_typing!);
                        k--;
                      }
                      final m = _chat[_chat.length - 1 - k];
                      final fresh = DateTime.now().difference(m.at).inMilliseconds < 800;
                      final row = _chatRow(m);
                      return fresh
                          ? FadeSlideIn(key: ObjectKey(m), offset: Offset(m.player == 0 ? .15 : -.15, .2), child: row)
                          : row;
                    },
                  ),
          ),
          const SizedBox(height: 8),
          // Quick lines make way for the messages when the keyboard leaves little room.
          if (height >= 230) SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final line in tl('ch'))
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: PressScale(
                      onTap: () => _send(line),
                      sound: null,
                      label: line,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(KR.pill),
                          color: KC.gold.withValues(alpha: .1),
                          border: Border.all(color: KC.strokeStrong),
                        ),
                        child: Text(line, style: body(12.5, color: KC.gold2, weight: FontWeight.w600)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatInput,
                  maxLength: 80,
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
                onTap: () => _send(_chatInput.text),
                sound: null,
                label: t('send'),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(shape: BoxShape.circle, gradient: KC.goldGradient),
                  child: AppIcon('send', size: 20, color: KC.goldInk),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (side) return panel;
    return Positioned(
      left: landscape ? pad.left : 0,
      right: landscape ? _dockWidth(screen) : 0,
      bottom: kb,
      height: height,
      child: Material(type: MaterialType.transparency, child: panel),
    );
  }

  Widget _typingRow(int who) {
    final color = Color(game.players[who].colorValue);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        PlayerAvatar(name: pname(who), color: color, size: 28, online: true),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: KC.stroke),
          ),
          child: const TypingDots(),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(t('typing', {'n': pname(who)}),
              maxLines: 1, overflow: TextOverflow.ellipsis, style: Ty.caption),
        ),
      ]),
    );
  }

  Widget _chatRow(_Msg m) {
    final me = m.player == 0;
    final time = '${m.at.hour.toString().padLeft(2, '0')}:${m.at.minute.toString().padLeft(2, '0')}';
    final color = Color(me ? a.p.color : game.players[m.player].colorValue);
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsets.fromLTRB(12, 7, 12, 7),
      decoration: BoxDecoration(
        color: me ? KC.gold.withValues(alpha: .16) : Colors.white.withValues(alpha: .07),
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
          if (!me) Text(pname(m.player), style: body(11.5, color: color, weight: FontWeight.w700)),
          Text(m.text, style: body(13.5)),
          const SizedBox(height: 2),
          Text(time, style: numStyle(10, color: KC.dim, weight: FontWeight.w500)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!me) ...[PlayerAvatar(name: pname(m.player), color: color, size: 28, online: true), const SizedBox(width: 6)],
          Flexible(child: bubble),
        ],
      ),
    );
  }

  // ---------------- results ----------------

  Widget _results() {
    final over = game.phase == Phase.gameOver;
    final order = game.standings;
    final mine = game.me.history.last;
    final rank = game.rankOf(0);
    final String title;
    final String sub;
    final String? icon;
    if (over) {
      title = rank == 1 ? t('champ') : t('wins', {'p': pname(order.first)});
      sub = rank == 1 ? t('champSub') : '${t('fin', {'r': rank})} ${t('youLost')}';
      icon = rank == 1 ? 'trophy' : 'crown';
    } else {
      title = mine.points > 0 ? t('nailed') : t('close');
      sub = mine.points > 0
          ? t('nailedSub', {'b': mine.bid, 'w': mine.won, 'p': mine.points})
          : t('missSub', {'b': mine.bid, 'w': mine.won});
      icon = mine.points > 0 ? 'star' : null;
    }
    final shownPayout = _payout * (_doubled ? 2 : 1);

    return Positioned.fill(
      child: Container(
        color: const Color(0xC7050208),
        alignment: Alignment.center,
        padding: EdgeInsets.fromLTRB(
          14,
          MediaQuery.paddingOf(context).top + 8,
          14,
          MediaQuery.paddingOf(context).bottom + 12,
        ),
        child: TweenAnimationBuilder<double>(
          key: ValueKey('res${game.roundIndex}-$over'),
          tween: Tween<double>(begin: 0.85, end: 1.0),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
          builder: (context, s, child) => Transform.scale(scale: s, child: child),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 520, maxHeight: MediaQuery.sizeOf(context).height * .94),
            child: SheetFrame(
              // The buttons stay on screen however many players are listed.
              footer: _resultButtons(over),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SheetHead(icon: icon, title: title, sub: sub),
                  if (over && _payout > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CoinIcon(size: 40),
                        const SizedBox(width: 10),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: shownPayout.toDouble()),
                          duration: KMotion.d(900),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => GoldText(t('prizeWon', {'n': fmt(v)}), size: 34),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  for (var k = 0; k < order.length; k++)
                    FadeSlideIn(
                      key: ValueKey('rr${game.roundIndex}-$over-$k'),
                      delay: Duration(milliseconds: 120 + 70 * k),
                      child: _resultRow(k, order[k], over),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultButtons(bool over) {
    if (!over) {
      return GoldButton(
        label: game.roundIndex + 1 < game.rounds.length ? t('deal', {'n': game.roundIndex + 2}) : t('final'),
        onTap: game.nextRound,
      );
    }
    final again = GoldButton(label: t('again'), onTap: _playAgain);
    final home = OutlineGoldButton(label: t('home'), onTap: _home);
    final short = MediaQuery.sizeOf(context).height < 560;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_payout > 0 && !_doubled) ...[
          OutlineGoldButton(
            label: t('dbl'),
            icon: const AppIcon('video', size: 20, color: KC.gold2),
            onTap: _adBusy ? null : _doublePrize,
          ),
          const SizedBox(height: 10),
        ],
        // Side by side on short landscape screens, to leave room for the scores.
        if (short)
          Row(children: [Expanded(child: home), const SizedBox(width: 10), Expanded(child: again)])
        else ...[
          again,
          const SizedBox(height: 10),
          home,
        ],
      ],
    );
  }

  /// Paid once per game, and only after a completed video.
  Future<void> _doublePrize() async {
    setState(() => _adBusy = true);
    final ok = await a.watchRewarded();
    if (!mounted) return;
    setState(() => _adBusy = false);
    if (ok && a.redeem(_gameId, _payout, 'winX2')) {
      setState(() => _doubled = true);
      a.toast(t('gotCoins', {'n': fmt(_payout)}), type: ToastType.success);
      a.confetti();
    }
  }

  Widget _resultRow(int place, int i, bool over) {
    final p = game.players[i];
    final last = p.history.last;
    final isMe = i == 0;
    final hits = p.history.where((x) => x.points > 0).length;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isMe ? KC.gold.withValues(alpha: .12) : Colors.white.withValues(alpha: .04),
        border: Border.all(color: isMe ? KC.gold : KC.stroke, width: isMe ? 1.5 : 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              // Players with the same score share a place.
              '${game.rankOf(i)}',
              style: body(15, color: game.rankOf(i) == 1 ? const Color(0xFFFFD970) : KC.mute, weight: FontWeight.w900),
            ),
          ),
          PlayerAvatar(name: pname(i), color: Color(isMe ? a.p.color : p.colorValue), size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pname(i),
                  overflow: TextOverflow.ellipsis,
                  style: body(15, weight: FontWeight.w700),
                ),
                Text(
                  over
                      ? t('hit', {'a': hits, 'b': p.history.length})
                      : '${t('calls')} ${last.bid} · ${t('won')} ${last.won}',
                  style: body(12, color: KC.mute, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
          if (!over)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(
                last.points > 0 ? '+${last.points}' : '0',
                style: body(
                  14,
                  color: last.points > 0 ? const Color(0xFF7EE8B8) : const Color(0xFFFF8A9C),
                  weight: FontWeight.w800,
                ),
              ),
            ),
          Text(
            '${p.total}',
            style: body(19, color: KC.gold2, weight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

/// Shrinking bar that shows how long you have left for your turn.
class _TurnTimer extends StatefulWidget {
  const _TurnTimer({super.key, required this.deadline});
  final DateTime deadline;

  @override
  State<_TurnTimer> createState() => _TurnTimerState();
}

class _TurnTimerState extends State<_TurnTimer> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    final left = widget.deadline.difference(DateTime.now()).inMilliseconds.clamp(0, GameController.turnMs);
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: left),
      value: 0,
    )..forward();
    _start = left / GameController.turnMs;
  }

  late final double _start;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: min(300.0, MediaQuery.sizeOf(context).width * .7),
      height: 6,
      decoration: BoxDecoration(
        color: const Color(0x8C000000),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0x47F5C451), width: .8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: (_start * (1 - _c.value)).clamp(0.0, 1.0),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [KC.danger, KC.gold, KC.success]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
