import 'package:flutter_test/flutter_test.dart';
import 'package:kachuful/cosmetics/cosmetics.dart';
import 'package:kachuful/state/store_service.dart';
import 'package:kachuful/widgets/premium.dart';

class FakeWallet implements StoreWallet {
  FakeWallet(this.coins, {this.level = 1});
  @override
  int coins;
  @override
  int level;
  final cards = <String>['classic'];
  final tables = <String>['velvet'];
  @override
  List<String> ownedOf(StoreKind kind) => kind == StoreKind.card ? cards : tables;
  @override
  void commitPurchase(StoreKind kind, String id, int price) {
    coins -= price;
    ownedOf(kind).add(id);
  }
}

void main() {
  test('catalogue has 10 card designs and 10 table themes with unique ids', () {
    expect(kCardDesigns.length, 10);
    expect(kTableThemes.length, 10);
    expect(kCardDesigns.map((d) => d.id).toSet().length, 10);
    expect(kTableThemes.map((t) => t.id).toSet().length, 10);
  });

  test('buying takes the catalogue price and adds the item once', () async {
    final w = FakeWallet(5000);
    final s = LocalStoreService(w);
    expect(await s.buy(StoreKind.card, 'royal'), PurchaseResult.ok);
    expect(w.coins, 5000 - 1500);
    expect(await s.buy(StoreKind.card, 'royal'), PurchaseResult.alreadyOwned);
    expect(w.coins, 3500);
    expect(w.cards.where((x) => x == 'royal').length, 1);
  });

  test('not enough coins, level lock and unknown items are refused', () async {
    final w = FakeWallet(500);
    final s = LocalStoreService(w);
    expect(await s.buy(StoreKind.table, 'diamond'), PurchaseResult.notEnoughCoins);
    expect(w.coins, 500);
    final rich = FakeWallet(99999, level: 2);
    expect(await LocalStoreService(rich).buy(StoreKind.card, 'limited'), PurchaseResult.locked);
    rich.level = 5;
    expect(await LocalStoreService(rich).buy(StoreKind.card, 'limited'), PurchaseResult.ok);
    expect(await s.buy(StoreKind.card, 'nope'), PurchaseResult.unknownItem);
  });

  test('badge shows 99+ above 99', () {
    expect(KBadge.label(5), '5');
    expect(KBadge.label(99), '99');
    expect(KBadge.label(100), '99+');
    expect(KBadge.label(2500), '99+');
  });
}
