import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kachuful/i18n.dart';
import 'package:kachuful/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    initI18n();
    await AppState.I.init();
  });

  final a = AppState.I;

  test('a reward id pays only once', () {
    final before = a.p.coins;
    expect(a.redeem('test:once', 100, 'bonus'), isTrue);
    expect(a.redeem('test:once', 100, 'bonus'), isFalse);
    expect(a.p.coins, before + 100);
    expect(a.p.coinLog.first['r'], 'bonus');
  });

  test('daily bonus can be claimed once per day, also with the double', () {
    final before = a.p.coins;
    expect(a.claimDaily(1), isTrue);
    expect(a.claimDaily(2), isFalse);
    expect(a.claimDaily(1), isFalse);
    expect(a.p.coins, before + 100); // day 1 = 100
  });

  test('a skipped or failed video never pays; only a completed one returns true', () async {
    Future<bool> run(AdOutcome o) async {
      final f = a.watchRewarded();
      await Future<void>.delayed(Duration.zero);
      expect(a.ad, isNotNull);
      a.ad!.finish(o);
      return f;
    }

    final coins = a.p.coins;
    expect(await run(AdOutcome.skipped), isFalse);
    expect(await run(AdOutcome.failed), isFalse);
    expect(a.p.coins, coins);
    expect(await run(AdOutcome.completed), isTrue);
    expect(a.ad, isNull);
  });

  test('the chest cannot be opened twice', () {
    a.unlockChestNow();
    final amt = a.chestAmount;
    final before = a.p.coins;
    expect(a.openChest(2), isTrue);
    expect(a.p.coins, before + amt * 2);
    expect(a.openChest(), isFalse); // the next chest is locked again
  });

  test('coins and claims survive a reload', () async {
    final coins = a.p.coins;
    final prefs = await SharedPreferences.getInstance();
    final p2 = Profile()..load(jsonDecode(prefs.getString('kf_profile')!) as Map<String, dynamic>);
    expect(p2.coins, coins);
    expect(p2.claimed, contains('test:once'));
  });
}

