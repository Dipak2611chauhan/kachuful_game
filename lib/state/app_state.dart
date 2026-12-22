import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i18n.dart';
import 'store_service.dart';

// ---------------- game data ----------------

const kModes = <String, List<int>>{
  'quick': [5, 4, 3, 2, 1],
  'classic': [7, 6, 5, 4, 3, 2, 1],
  'royal': [1, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3, 2, 1],
};

/// Computer / simulated players: name and avatar colour.
const kPool = <(String, int)>[
  ('Arjun', 0xFFF08A6C),
  ('Priya', 0xFFA597FF),
  ('Kabir', 0xFF56D1B9),
  ('Meera', 0xFFFF8FB1),
  ('Rohan', 0xFF7CC4FF),
  ('Ananya', 0xFFFFD166),
  ('Vikram', 0xFF9BE07A),
  ('Sana', 0xFFFFA94D),
  ('Dev', 0xFFC792EA),
  ('Isha', 0xFF5EEAD4),
  ('Neel', 0xFFF4A261),
  ('Tara', 0xFFE5989B),
];

const kAvatarColors = <int>[
  0xFFF5C451, 0xFFF08A6C, 0xFFA597FF, 0xFF56D1B9, 0xFFFF8FB1, 0xFF7CC4FF, 0xFF9BE07A, 0xFFFFA94D, //
];

class TableInfo {
  const TableInfo(this.id, this.entry, this.a, this.b, this.m1, this.m2, this.icon);
  final String id;
  final int entry;
  final int a, b, m1, m2;
  final String icon;
}

const kTables = <TableInfo>[
  TableInfo('practice', 0, 0xFF1F6B4F, 0xFF0A2A1E, 0xFFB2F7CF, 0xFF1E8A55, 'robot'),
  TableInfo('bronze', 100, 0xFF7A3D18, 0xFF2A1206, 0xFFFFD0A0, 0xFFA2561E, 'crown'),
  TableInfo('silver', 500, 0xFF4A5568, 0xFF161B24, 0xFFFFFFFF, 0xFF8794A6, 'crown'),
  TableInfo('gold', 2500, 0xFF8A5A10, 0xFF2E1C04, 0xFFFFF6D2, 0xFFD98F1F, 'crown'),
  TableInfo('diamond', 10000, 0xFF5B2A9A, 0xFF170A2E, 0xFFE8F9FF, 0xFF5EC8F0, 'trophy'),
];

/// Old table colour names from the first version, mapped to the new table themes.
const kOldThemeMap = {'maroon': 'velvet', 'emerald': 'casino', 'purple': 'neon', 'saffron': 'indian'};

/// Coin packs: coins, price, coin pile size.
const kPacks = <(int, String, int)>[(5000, '₹49', 1), (25000, '₹199', 2), (100000, '₹599', 3), (500000, '₹1,999', 4)];

/// Lucky spin: prize per segment, and how likely each one is.
const kSeg = <int>[100, 250, 50, 500, 150, 1000, 75, 2000];
const kSegWeight = <int>[20, 12, 22, 5, 18, 2, 20, 1];
const kSegColors = <int>[0xFFA31D45, 0xFFF9CF5E, 0xFF138A55, 0xFFFFF4DC];

const kDaily = <int>[100, 200, 300, 500, 750, 1000, 2000];

class Mission {
  const Mission(this.id, this.key, this.n, this.reward, this.icon);
  final String id, key, icon;
  final int n, reward;
}

const kMissions = <Mission>[
  Mission('games', 'mGames', 3, 300, 'globe'),
  Mission('wins', 'mWins', 1, 500, 'trophy'),
  Mission('hits', 'mHits', 8, 400, 'star'),
  Mission('spins', 'mSpin', 1, 100, 'wheel'),
  Mission('ads', 'mAds', 2, 200, 'video'),
];

/// Sample leaderboard for the prototype.
const kBoard = <(String, int)>[
  ('Rohan', 482300),
  ('Meera', 351200),
  ('Vikram', 240800),
  ('Ananya', 188450),
  ('Kabir', 96300),
  ('Sana', 54200),
  ('Dev', 21750),
  ('Isha', 8900),
  ('Neel', 2400),
];

const kTurnMs = 25000;
const kAdSpins = 5;
const kAdCoins = 10;
const kBrokeCoins = 500;
const kFreeCoins = 300;
const kChestMs = 3 * 3600 * 1000;

int prizeFor(int entry, int players) => entry == 0 ? 0 : ((entry * players * 0.9) / 10).round() * 10;

String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
String todayKey() => dayKey(DateTime.now());
String yesterdayKey() => dayKey(DateTime.now().subtract(const Duration(days: 1)));

String hms(int ms) {
  final s = (ms / 1000).ceil();
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, x = s % 60;
  return '$h:${m.toString().padLeft(2, '0')}:${x.toString().padLeft(2, '0')}';
}

// ---------------- the player's profile (kept on this device) ----------------

class Profile {
  String lang = '';
  String name = '';
  int color = 0xFFF5C451;
  int coins = 1000;
  int xp = 0;
  int games = 0, wins = 0, calls = 0, hits = 0, best = 0;
  String tableTheme = 'velvet';
  String cardDesign = 'classic';
  List<String> ownedTables = ['velvet'];
  List<String> ownedCards = ['classic'];
  List<Map<String, dynamic>> history = []; // recent games, newest first
  List<Map<String, dynamic>> inbox = []; // notifications, newest first
  List<Map<String, dynamic>> messages = []; // messages from friends, newest first
  bool reduceMotion = false;
  String spinDay = '', adSpinDay = '';
  int adSpins = 0;
  String dailyDay = '';
  int streak = 0;
  String adCoinDay = '';
  int adCoins = 0;
  bool sound = true, vib = true;
  String speed = 'normal';
  int sinceAd = 0;
  int chestAt = 0;
  Map<String, dynamic>? md; // today's mission progress

  Map<String, dynamic> toJson() => {
    'lang': lang,
    'name': name,
    'color': color,
    'coins': coins,
    'xp': xp,
    'games': games,
    'wins': wins,
    'calls': calls,
    'hits': hits,
    'best': best,
    'tableTheme': tableTheme,
    'cardDesign': cardDesign,
    'ownedTables': ownedTables,
    'ownedCards': ownedCards,
    'history': history,
    'inbox': inbox,
    'messages': messages,
    'reduceMotion': reduceMotion,
    'spinDay': spinDay,
    'adSpinDay': adSpinDay,
    'adSpins': adSpins,
    'dailyDay': dailyDay,
    'streak': streak,
    'adCoinDay': adCoinDay,
    'adCoins': adCoins,
    'sound': sound,
    'vib': vib,
    'speed': speed,
    'sinceAd': sinceAd,
    'chestAt': chestAt,
    'md': md,
  };

  void load(Map<String, dynamic> j) {
    T g<T>(String k, T d) => j[k] is T ? j[k] as T : d;
    lang = g('lang', lang);
    name = g('name', name);
    color = g('color', color);
    coins = g('coins', coins);
    xp = g('xp', xp);
    games = g('games', games);
    wins = g('wins', wins);
    calls = g('calls', calls);
    hits = g('hits', hits);
    best = g('best', best);
    List<Map<String, dynamic>> maps(String k) =>
        [for (final x in (j[k] as List? ?? const [])) if (x is Map) x.cast<String, dynamic>()];
    tableTheme = g('tableTheme', tableTheme);
    cardDesign = g('cardDesign', cardDesign);
    ownedTables = (j['ownedTables'] as List?)?.cast<String>().toList() ?? ownedTables;
    ownedCards = (j['ownedCards'] as List?)?.cast<String>().toList() ?? ownedCards;
    history = maps('history');
    inbox = maps('inbox');
    messages = maps('messages');
    reduceMotion = g('reduceMotion', reduceMotion);
    // Profiles from the first version: carry over the old table colours.
    if (j['tableTheme'] == null && j['theme'] is String) {
      tableTheme = kOldThemeMap[j['theme']] ?? 'velvet';
      final old = (j['owned'] as List?)?.cast<String>() ?? const [];
      ownedTables = {'velvet', for (final o in old) kOldThemeMap[o] ?? 'velvet'}.toList();
    }
    if (!ownedTables.contains(tableTheme)) tableTheme = 'velvet';
    if (!ownedCards.contains(cardDesign)) cardDesign = 'classic';
    spinDay = g('spinDay', spinDay);
    adSpinDay = g('adSpinDay', adSpinDay);
    adSpins = g('adSpins', adSpins);
    dailyDay = g('dailyDay', dailyDay);
    streak = g('streak', streak);
    adCoinDay = g('adCoinDay', adCoinDay);
    adCoins = g('adCoins', adCoins);
    sound = g('sound', sound);
    vib = g('vib', vib);
    speed = g('speed', speed);
    sinceAd = g('sinceAd', sinceAd);
    chestAt = g('chestAt', chestAt);
    md = (j['md'] as Map?)?.cast<String, dynamic>();
  }
}

enum Screen { lang, home, tables, friends, lobby, game, store }

class Seat {
  Seat(this.name, this.color, {this.me = false});
  final String name;
  final int color;
  final bool me;
}

/// A table waiting for players (online, friends room or computer).
class Lobby {
  Lobby({
    required this.kind,
    required this.entry,
    required this.prize,
    required this.n,
    required this.mode,
    this.code = '',
    this.host = false,
  });
  final String kind; // online, friends, cpu
  final int entry, prize, n;
  final String mode;
  final String code;
  final bool host;
  final List<Seat> seats = [];
}

enum ToastType { success, warning, error, info }

class ToastItem {
  ToastItem(this.id, this.text, this.type, this.title);
  final int id;
  final String text;
  final ToastType type;
  final String? title;
}

class AdRequest {
  AdRequest(this.rewarded, this.onDone);
  final bool rewarded;
  final VoidCallback onDone;
}

/// Everything outside the card table: screens, coins, rewards, settings.
class AppState extends ChangeNotifier implements StoreWallet {
  AppState._();
  static final AppState I = AppState._();

  final Profile p = Profile();
  SharedPreferences? _prefs;
  final Random rng = Random();

  Screen screen = Screen.lang;
  String pickLang = 'en';
  int selPlayers = 4;
  String selMode = 'classic';
  String kind = 'online';
  String friendsTab = 'create';
  Lobby? lobby;
  Timer? _lobbyTimer;
  bool dailyShown = false;
  String storeTab = 'cards';
  bool phonePreview = false;

  /// Set by the game screen: what the system back button does during a game.
  VoidCallback? gameBack;

  // Overlays the root screen draws.
  final List<ToastItem> toasts = [];
  int _toastSeq = 0;
  int coinBurstId = 0;
  int confettiId = 0;
  AdRequest? ad;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString('kf_profile');
      if (raw != null) p.load(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Storage can be blocked (private mode). The game still works, it just won't remember.
    }
    currentLang = p.lang.isEmpty ? 'en' : p.lang;
    pickLang = currentLang;
    screen = p.lang.isEmpty ? Screen.lang : Screen.home;
    if (p.inbox.isEmpty && p.messages.isEmpty) _seedInbox();
  }

  void _seedInbox() {
    final now = DateTime.now().millisecondsSinceEpoch;
    p.inbox = [
      {'id': 'w1', 'type': 'gift', 'title': 'nWelcomeT', 'body': 'nWelcomeB', 't': now, 'read': false},
      {'id': 'w2', 'type': 'store', 'title': 'nStoreT', 'body': 'nStoreB', 't': now - 60000, 'read': false},
    ];
    p.messages = [
      {'from': 'Priya', 'color': 0xFFA597FF, 'text': 'msgHi', 't': now - 120000, 'read': false},
      {'from': 'Kabir', 'color': 0xFF56D1B9, 'text': 'msgRematch', 't': now - 3600000, 'read': false},
    ];
    save();
  }

  void save() {
    try {
      _prefs?.setString('kf_profile', jsonEncode(p.toJson()));
    } catch (_) {}
  }

  void refresh() => notifyListeners();

  /// Safe to call at any time: if a frame is being built right now, it waits until the frame is done.
  @override
  void notifyListeners() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks || phase == SchedulerPhase.midFrameMicrotasks) {
      if (_pendingNotify) return;
      _pendingNotify = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _pendingNotify = false;
        super.notifyListeners();
      });
      return;
    }
    super.notifyListeners();
  }

  bool _pendingNotify = false;

  String get meName => p.name.isEmpty ? t('you') : p.name;
  @override
  int get level => p.xp ~/ 300 + 1;
  double get levelProgress => (p.xp % 300) / 300;

  // ---------------- cosmetics store ----------------

  late final StoreService store = LocalStoreService(this);

  @override
  int get coins => p.coins;

  @override
  List<String> ownedOf(StoreKind kind) => kind == StoreKind.card ? p.ownedCards : p.ownedTables;

  @override
  void commitPurchase(StoreKind kind, String id, int price) {
    p.coins -= price;
    ownedOf(kind).add(id);
    save();
    notifyListeners();
  }

  void equipCard(String id) {
    if (!p.ownedCards.contains(id)) return;
    p.cardDesign = id;
    save();
    notifyListeners();
  }

  void equipTable(String id) {
    if (!p.ownedTables.contains(id)) return;
    p.tableTheme = id;
    save();
    notifyListeners();
  }

  // ---------------- notifications inbox & messages ----------------

  int get unreadInbox => p.inbox.where((n) => n['read'] != true).length;
  int get unreadMessages => p.messages.where((n) => n['read'] != true).length;

  /// Adds an entry to the notifications inbox. Title/body are i18n keys or plain text.
  void notify(String type, String title, String body, [Map<String, Object?> args = const {}]) {
    p.inbox.insert(0, {
      'id': '${DateTime.now().microsecondsSinceEpoch}',
      'type': type,
      'title': title,
      'body': body,
      'args': args.map((k, v) => MapEntry(k, '$v')),
      't': DateTime.now().millisecondsSinceEpoch,
      'read': false,
    });
    if (p.inbox.length > 40) p.inbox.removeRange(40, p.inbox.length);
    save();
    notifyListeners();
  }

  void markInboxRead() {
    for (final n in p.inbox) {
      n['read'] = true;
    }
    save();
    notifyListeners();
  }

  void markMessagesRead() {
    for (final n in p.messages) {
      n['read'] = true;
    }
    save();
    notifyListeners();
  }

  void clearInbox() {
    p.inbox.clear();
    save();
    notifyListeners();
  }

  // ---------------- feedback ----------------

  final Map<String, int> _lastPlay = {};

  void sfx(String k) {
    if (!p.sound) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - (_lastPlay[k] ?? 0) < 40) return;
    _lastPlay[k] = now;
    try {
      final pl = AudioPlayer();
      pl.onPlayerComplete.first.then((_) => pl.dispose());
      pl.play(AssetSource('sfx/$k.wav'), mode: PlayerMode.lowLatency).catchError((_) {});
    } catch (_) {}
  }

  void vibrate([int ms = 40]) {
    if (!p.vib) return;
    try {
      ms >= 40 ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    } catch (_) {}
  }

  /// Shows a short notification at the top. At most 3 stay on screen; older ones leave first.
  void toast(String m, {ToastType type = ToastType.info, String? title}) {
    final item = ToastItem(++_toastSeq, m, type, title);
    toasts.add(item);
    while (toasts.length > 3) {
      toasts.removeAt(0);
    }
    final ms = type == ToastType.error || type == ToastType.warning ? 3200 : 2400;
    Timer(Duration(milliseconds: ms), () => dismissToast(item.id));
    notifyListeners();
  }

  void dismissToast(int id) {
    final before = toasts.length;
    toasts.removeWhere((x) => x.id == id);
    if (toasts.length != before) notifyListeners();
  }

  void addCoins(int n, {bool burst = false}) {
    p.coins += n;
    save();
    if (burst) {
      coinBurstId++;
      Timer(const Duration(milliseconds: 700), () => sfx('coin'));
    } else {
      sfx('coin');
    }
    notifyListeners();
  }

  void confetti() {
    confettiId++;
    notifyListeners();
  }

  // ---------------- missions & chest ----------------

  Map<String, dynamic> get md {
    if (p.md == null || p.md!['day'] != todayKey()) {
      p.md = {'day': todayKey(), 'games': 0, 'wins': 0, 'hits': 0, 'spins': 0, 'ads': 0, 'claimed': <String>[]};
    }
    return p.md!;
  }

  int mVal(String id) => (md[id] as num?)?.toInt() ?? 0;
  List<String> get mClaimed => (md['claimed'] as List).cast<String>();

  void track(String k, [int n = 1]) {
    md[k] = mVal(k) + n;
    save();
  }

  int get missionsClaimable => kMissions.where((m) => mVal(m.id) >= m.n && !mClaimed.contains(m.id)).length;

  bool claimMission(String id) {
    final m = kMissions.firstWhere((x) => x.id == id);
    if (mVal(id) < m.n || mClaimed.contains(id)) return false;
    md['claimed'] = [...mClaimed, id];
    addCoins(m.reward, burst: true);
    toast(t('gotCoins', {'n': m.reward}), type: ToastType.success);
    return true;
  }

  int get chestLeft => max(0, p.chestAt - DateTime.now().millisecondsSinceEpoch);

  void openChest() {
    final amt = 150 + rng.nextInt(26) * 10;
    p.chestAt = DateTime.now().millisecondsSinceEpoch + kChestMs;
    addCoins(amt, burst: true);
    toast(t('gotCoins', {'n': fmt(amt)}), type: ToastType.success);
  }

  // ---------------- daily / spin ----------------

  ({bool claimed, int day}) get dailyState {
    final claimed = p.dailyDay == todayKey();
    final day = claimed ? p.streak : (p.dailyDay == yesterdayKey() ? p.streak % 7 + 1 : 1);
    return (claimed: claimed, day: day);
  }

  void claimDaily(int mult) {
    final st = dailyState;
    if (st.claimed) return;
    final amt = kDaily[st.day - 1] * mult;
    p.streak = st.day;
    p.dailyDay = todayKey();
    addCoins(amt, burst: true);
    toast(t('gotCoins', {'n': fmt(amt)}), type: ToastType.success);
  }

  bool get spinFree => p.spinDay != todayKey();
  int get adSpinsLeft => kAdSpins - (p.adSpinDay == todayKey() ? p.adSpins : 0);
  int get adCoinsLeft => kAdCoins - (p.adCoinDay == todayKey() ? p.adCoins : 0);

  /// Picks the winning segment of the lucky spin.
  int pickSpin() {
    var r = rng.nextDouble() * kSegWeight.reduce((a, b) => a + b);
    var i = 0;
    while ((r -= kSegWeight[i]) > 0) {
      i++;
    }
    return i;
  }

  // ---------------- ads (simulated) ----------------

  void showAd({required bool rewarded, required VoidCallback onDone}) {
    ad = AdRequest(rewarded, onDone);
    notifyListeners();
  }

  void closeAd() {
    final a = ad;
    ad = null;
    if (a != null && a.rewarded) track('ads');
    notifyListeners();
    a?.onDone();
  }

  /// Every second finished game shows a short ad.
  void maybeInterstitial(VoidCallback cb, {bool skip = false}) {
    p.sinceAd++;
    save();
    if (p.sinceAd >= 2 && !skip) {
      p.sinceAd = 0;
      save();
      showAd(rewarded: false, onDone: cb);
    } else {
      cb();
    }
  }

  // ---------------- navigation ----------------

  void go(Screen s) {
    _lobbyTimer?.cancel();
    if (s == Screen.home) lobby = null;
    screen = s;
    notifyListeners();
  }

  void setLang(String code) {
    p.lang = code;
    currentLang = code;
    save();
    screen = Screen.home;
    notifyListeners();
  }

  void openStore([String tab = 'cards']) {
    storeTab = tab;
    go(Screen.store);
  }

  /// System back button: returns true if it was handled.
  bool back() {
    switch (screen) {
      case Screen.home:
      case Screen.lang:
        return false;
      case Screen.game:
        gameBack?.call();
        return true;
      default:
        go(Screen.home);
        return true;
    }
  }

  void openLangPicker() {
    pickLang = p.lang.isEmpty ? 'en' : p.lang;
    screen = Screen.lang;
    notifyListeners();
  }


  // ---------------- lobby ----------------

  Seat get _me => Seat('', p.color, me: true);

  void _addBot(Lobby l) {
    final used = l.seats.map((s) => s.name).toSet();
    final free = kPool.where((x) => !used.contains(x.$1)).toList();
    final pick = free[rng.nextInt(free.length)];
    l.seats.add(Seat(pick.$1, pick.$2));
  }

  String _genCode() {
    const a = 'ABCDEFGHJKMNPQRSTUVWXYZ';
    return List.generate(4, (_) => a[rng.nextInt(a.length)]).join();
  }

  /// Returns false when there are not enough coins (the caller shows the "broke" sheet).
  bool startTable(String id) {
    final tb = kTables.firstWhere((x) => x.id == id);
    if (tb.entry > p.coins) return false;
    final l = Lobby(kind: kind, entry: tb.entry, prize: prizeFor(tb.entry, selPlayers), n: selPlayers, mode: selMode);
    l.seats.add(_me);
    lobby = l;
    if (kind == 'cpu') {
      while (l.seats.length < l.n) {
        _addBot(l);
      }
      beginGame();
    } else {
      screen = Screen.lobby;
      notifyListeners();
      _lobbyTick();
    }
    return true;
  }

  void createRoom() {
    final l = Lobby(kind: 'friends', entry: 0, prize: 0, n: selPlayers, mode: selMode, code: _genCode(), host: true);
    l.seats.add(_me);
    lobby = l;
    screen = Screen.lobby;
    notifyListeners();
    _lobbyTick();
  }

  void joinRoom(String code) {
    final l = Lobby(kind: 'friends', entry: 0, prize: 0, n: selPlayers, mode: selMode, code: code);
    _addBot(l);
    l.seats.add(_me);
    lobby = l;
    screen = Screen.lobby;
    notifyListeners();
    _lobbyTick();
  }

  void _lobbyTick() {
    _lobbyTimer?.cancel();
    final l = lobby;
    if (screen != Screen.lobby || l == null) return;
    if (l.seats.length < l.n) {
      final ms = l.kind == 'friends' ? 1200 + rng.nextInt(1200) : 500 + rng.nextInt(700);
      _lobbyTimer = Timer(Duration(milliseconds: ms), () {
        _addBot(l);
        sfx('tap');
        notifyListeners();
        _lobbyTick();
      });
    } else if (!(l.kind == 'friends' && l.host)) {
      _lobbyTimer = Timer(const Duration(milliseconds: 900), beginGame);
    }
  }

  /// Set by the game screen holder: starts a new game from the current lobby.
  int gameId = 0;

  /// Returns false if the player can no longer pay the entry.
  bool beginGame() {
    _lobbyTimer?.cancel();
    final l = lobby;
    if (l == null) return false;
    if (l.entry > 0) {
      if (p.coins < l.entry) {
        screen = Screen.tables;
        notifyListeners();
        return false;
      }
      p.coins -= l.entry;
      save();
      toast(t('entryPaid', {'n': fmt(l.entry)}), type: ToastType.warning);
    }
    final mi = l.seats.indexWhere((s) => s.me);
    final rot = [...l.seats.sublist(mi), ...l.seats.sublist(0, mi)];
    l.seats
      ..clear()
      ..addAll(rot);
    gameId++;
    screen = Screen.game;
    notifyListeners();
    return true;
  }

  /// After a game: play again with the same table.
  void playAgain(VoidCallback onBroke) {
    final l = lobby;
    if (l == null) {
      go(Screen.home);
      return;
    }
    if (l.entry > p.coins) {
      kind = l.kind;
      go(Screen.tables);
      onBroke();
      return;
    }
    if (l.kind == 'online') {
      l.seats
        ..clear()
        ..add(_me);
      screen = Screen.lobby;
      notifyListeners();
      _lobbyTick();
    } else {
      beginGame();
    }
  }

  void startRoom() => beginGame();

  /// Called when a game ends: coins, stats, XP, missions.
  int finishGame({required int rank, required int total, required int hits, required int rounds}) {
    final l = lobby;
    final won = rank == 1 ? (l?.prize ?? 0) : 0;
    p.coins += won;
    p.games++;
    if (rank == 1) p.wins++;
    p.best = max(p.best, total);
    p.calls += rounds;
    p.hits += hits;
    final lvBefore = level;
    p.xp += 20 + hits * 10 + (rank == 1 ? 50 : 0);
    p.history.insert(0, {
      't': DateTime.now().millisecondsSinceEpoch,
      'kind': l?.kind ?? 'cpu',
      'mode': l?.mode ?? 'classic',
      'n': l?.n ?? 4,
      'rank': rank,
      'score': total,
      'won': won,
      'entry': l?.entry ?? 0,
    });
    if (p.history.length > 20) p.history.removeRange(20, p.history.length);
    if (level > lvBefore) {
      notify('star', 'nLevelT', 'nLevelB', {'n': level});
      Timer(const Duration(milliseconds: 1600), () => toast(t('nLevelB', {'n': level}), type: ToastType.success, title: t('nLevelT')));
    }
    if (won > 0) notify('trophy', 'nWinT', 'nWinB', {'n': fmt(won)});
    track('games');
    if (rank == 1) track('wins');
    track('hits', hits);
    save();
    if (won > 0) {
      coinBurstId++;
      Timer(const Duration(milliseconds: 700), () => sfx('coin'));
    } else {
      sfx('fan');
    }
    if (rank == 1) confettiId++;
    notifyListeners();
    return won;
  }

  void leaveGame() {
    p.games++;
    save();
    go(Screen.home);
  }
}
