import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kachuful/i18n.dart';
import 'package:kachuful/main.dart';
import 'package:kachuful/screens/modals.dart';
import 'package:kachuful/state/app_state.dart';
import 'package:kachuful/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Real-screen checks for bugs found while playing the game.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final a = AppState.I;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
    initI18n();
    await a.init();
    a.p
      ..lang = 'en'
      ..sound = false
      ..vib = false
      ..dailyDay = todayKey();
    // Load the app's real fonts, so text has its real width.
    initFallbackFonts();
    buildTheme();
    for (final w in FontWeight.values) {
      body(12, weight: w);
    }
    display(12);
    numStyle(12);
    await GoogleFonts.pendingFonts();
  });

  Future<void> start(WidgetTester tester, {Size size = const Size(390, 844), Screen screen = Screen.home}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    a.screen = screen;
    await tester.pumpWidget(const KachufulApp());
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  BuildContext ctx(WidgetTester tester) => tester.element(find.byType(Scaffold).first);

  testWidgets('back during a video skips the video and keeps the reward popup', (tester) async {
    await start(tester);
    var paid = 0;
    showReward(
      ctx(tester),
      amount: 100,
      title: 'Test',
      collect: (m) {
        paid += 100 * m;
        return true;
      },
    );
    await settle(tester);
    await tester.tap(find.text(t('watchDouble', {'n': '200'})));
    await settle(tester);
    expect(a.ad, isNotNull);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(a.ad, isNull, reason: 'the video closes');
    expect(find.text(t('collectN', {'n': '100'})), findsOneWidget, reason: 'the reward is still there');
    // Back on the popup itself collects the normal reward, once.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(paid, 100);
    expect(find.text(t('collectN', {'n': '100'})), findsNothing);
    await stop(tester);
  });

  testWidgets('a fully watched video doubles the reward', (tester) async {
    await start(tester);
    var paid = 0;
    showReward(
      ctx(tester),
      amount: 100,
      title: 'Test',
      collect: (m) {
        paid += 100 * m;
        return true;
      },
    );
    await settle(tester);
    await tester.tap(find.text(t('watchDouble', {'n': '200'})));
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.tap(find.text(t('collect')));
    await settle(tester);
    await settle(tester);
    expect(paid, 200);
    expect(find.text(t('collectN', {'n': '100'})), findsNothing);
    await stop(tester);
  });

  testWidgets('text fields stay above the keyboard', (tester) async {
    for (final size in const [Size(320, 568), Size(360, 640), Size(390, 844), Size(844, 390)]) {
      await start(tester, size: size);
      final kb = size.height < 500 ? 180.0 : size.height * .42;
      Future<void> check(String what) async {
        await settle(tester);
        await tester.showKeyboard(find.byType(TextField).last);
        tester.view.viewInsets = FakeViewPadding(bottom: kb);
        await settle(tester);
        final r = tester.getRect(find.byType(TextField).last);
        expect(r.bottom, lessThanOrEqualTo(size.height - kb + 1), reason: '$what at $size');
        expect(r.top, greaterThanOrEqualTo(0), reason: '$what at $size');
        expect(tester.takeException(), isNull, reason: '$what at $size');
        tester.view.viewInsets = FakeViewPadding.zero;
        await settle(tester);
      }

      openConversation(ctx(tester), a.p.messages.first);
      await check('friend chat');
      await tester.binding.handlePopRoute();
      await settle(tester);
      openProfile(ctx(tester));
      await check('profile name');
      await tester.binding.handlePopRoute();
      await settle(tester);

      a.kind = 'cpu';
      a.startTable('practice');
      await settle(tester);
      await tester.tap(find.bySemanticsLabel(t('chat')).first);
      await check('table chat');
      a.go(Screen.home);
      await settle(tester);
      await stop(tester);
    }
  });

  testWidgets('back from the language screen returns home when it was opened from Settings', (tester) async {
    await start(tester);
    a.openLangPicker();
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(a.screen, Screen.home);
    await stop(tester);
  });

  testWidgets('no vibration when vibration is switched off', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method.startsWith('HapticFeedback')) calls.add(c.method);
      return null;
    });
    await start(tester);
    a.kind = 'cpu';
    a.selPlayers = 3;
    a.startTable('practice');
    // Wait for your turn to call, then call.
    final call = find.bySemanticsLabel(RegExp('^${t('yourCall')} \\d'));
    for (var i = 0; i < 60 && call.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester);
    await tester.tap(call.first);
    await settle(tester);
    expect(calls, isEmpty);
    a.go(Screen.home);
    await settle(tester);
    await stop(tester);
  });

  testWidgets('the Deal button is on screen on a landscape phone with 6 players', (tester) async {
    await start(tester, size: const Size(667, 375));
    a.kind = 'cpu';
    a.selPlayers = 6;
    a.startTable('practice');
    final deal = find.text(t('deal', {'n': 2}));
    for (var i = 0; i < 80 && deal.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 6));
    }
    await settle(tester);
    expect(tester.getRect(deal).bottom, lessThan(375));
    await tester.tap(deal);
    await settle(tester);
    expect(deal, findsNothing);
    a.go(Screen.home);
    await settle(tester);
    await stop(tester);
  });

  test('leaving a paid game ends the win streak; a free game does not count', () {
    a.p
      ..coins = 1000
      ..winStreak = 3
      ..games = 5;
    a.kind = 'cpu';
    a.startTable('practice');
    a.leaveGame();
    expect((a.p.winStreak, a.p.games), (3, 5));
    a.startTable('bronze');
    a.leaveGame();
    expect((a.p.winStreak, a.p.games), (0, 6));
    expect(a.p.coins, 900);
  });

  test('typed messages are never translated', () {
    expect(messageText('home'), 'home');
    expect(messageText('{n} coins'), '{n} coins');
    expect(messageText('msgHi'), t('msgHi'));
  });
}
