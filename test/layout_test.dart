import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kachuful/i18n.dart';
import 'package:kachuful/main.dart';
import 'package:kachuful/screens/modals.dart';
import 'package:kachuful/screens/root.dart';
import 'package:kachuful/screens/store_screen.dart';
import 'package:kachuful/state/app_state.dart';
import 'package:kachuful/state/store_service.dart';
import 'package:kachuful/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens every screen and popup in all six languages on several screen sizes and fails if
/// anything is too big for its place.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final a = AppState.I;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
    initI18n();
    await a.init();
    initFallbackFonts();
    for (final l in kLangs) {
      currentLang = l[0];
      buildTheme();
      for (final w in FontWeight.values) {
        body(12, weight: w);
      }
      display(12);
      numStyle(12);
    }
    await GoogleFonts.pendingFonts();
  });

  final sheets = <String, void Function(BuildContext)>{
    'broke': openBroke,
    'daily': openDaily,
    'chest': openChestSheet,
    'missions': openMissions,
    'shop': openShop,
    'profile': openProfile,
    'coin history': openCoinHistory,
    'settings': openSettings,
    'rules': openRules,
    'leaderboard': openBoard,
    'spin': openSpin,
    'notifications': openInbox,
    'messages': (c) => openInbox(c, messages: true),
    'conversation': (c) => openConversation(c, a.p.messages.first),
    'recent games': openHistory,
    'store item': (c) => openItem(c, StoreKind.card, 'royal'),
    'buy question': (c) => confirmPurchase(c, StoreKind.card, 'royal'),
    'reward': (c) => showReward(c, amount: 2000, title: t('mHits', {'n': 8}), collect: (_) => true),
  };

  for (final size in const [
    Size(320, 568),
    Size(360, 740),
    Size(430, 932),
    Size(667, 375),
    Size(820, 1180),
    Size(1440, 900),
  ]) {
    testWidgets('everything fits at ${size.width.toInt()} x ${size.height.toInt()}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final problems = <String>{};
      var where = '';
      final old = FlutterError.onError;
      FlutterError.onError = (d) {
        final at = RegExp(r'lib/\S+').firstMatch(d.toString())?.group(0) ?? '';
        problems.add('$where: ${d.exceptionAsString().split('\n').first} $at');
      };
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      }

      try {
        for (final l in kLangs) {
          final now = DateTime.now().millisecondsSinceEpoch;
          a.p
            ..lang = l[0]
            ..name = 'WWWWWWWWWWWWWW'
            ..coins = 1234567
            ..xp = 3000
            ..winStreak = 12
            ..sound = false
            ..vib = false
            ..dailyDay = todayKey()
            ..chestAt = now + 3600000
            ..history = [
              for (final m in kModes.keys)
                {'t': now, 'kind': 'friends', 'mode': m, 'n': 6, 'rank': 1, 'score': 188, 'won': 54000, 'entry': 10000},
            ]
            ..coinLog = [
              for (final r in ['missionX2', 'winX2', 'store']) {'d': -1234567, 'r': r, 't': now},
            ];
          currentLang = l[0];
          a.screen = Screen.home;
          await tester.pumpWidget(KachufulApp(key: ValueKey(l[0])));
          await tester.pump(const Duration(milliseconds: 1400));
          await settle();

          for (final s in [Screen.home, Screen.tables, Screen.friends, Screen.store, Screen.lang]) {
            for (final coins in s == Screen.tables ? [1234567, 0] : [1234567]) {
              where = '${l[0]} ${s.name}';
              a.p.coins = coins;
              a.pickLang = l[0];
              a.go(s);
              await settle();
            }
          }
          a.p.coins = 1234567;
          a.go(Screen.home);
          await settle();
          final ctx = appNavigator.currentContext!;
          for (final e in sheets.entries) {
            where = '${l[0]} ${e.key}';
            e.value(ctx);
            await settle();
            Navigator.of(ctx).popUntil((r) => r.isFirst);
            await settle();
          }
          // The waiting room, then a game with the most players and cards.
          where = '${l[0]} room';
          a
            ..selPlayers = 6
            ..selMode = 'classic'
            ..createRoom();
          await settle();
          where = '${l[0]} game';
          a.kind = 'cpu';
          a.startTable('bronze');
          for (var i = 0; i < 16; i++) {
            await tester.pump(const Duration(milliseconds: 500));
          }
          await tester.tap(find.bySemanticsLabel(t('chat')).first, warnIfMissed: false);
          await settle();
          await tester.tap(find.bySemanticsLabel(t('sb')).first, warnIfMissed: false);
          await settle();
          Navigator.of(ctx).popUntil((r) => r.isFirst);
          // Nobody plays: the round runs out by itself and the results open.
          where = '${l[0]} results';
          for (var i = 0; i < 40; i++) {
            await tester.pump(const Duration(seconds: 8));
          }
          a.go(Screen.home);
          await settle();
          a.toasts.clear();
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      } finally {
        FlutterError.onError = old;
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
