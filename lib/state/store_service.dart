import '../cosmetics/cosmetics.dart';

/// What the store sells. Only looks: nothing here changes card values, suits or rules.
enum StoreKind { card, table }

enum PurchaseResult { ok, alreadyOwned, notEnoughCoins, locked, unknownItem }

/// A wallet + inventory that a store can read and change.
abstract class StoreWallet {
  int get coins;
  int get level;
  List<String> ownedOf(StoreKind kind);
  void commitPurchase(StoreKind kind, String id, int price);
}

/// The store's rules, kept apart from the UI so a real server can take over later.
///
/// Today the game has no backend, so [LocalStoreService] checks everything on the device
/// using game coins (a virtual currency, no real money). When a server exists, swap in a
/// `RemoteStoreService` that sends the item id to the server, lets the server check price,
/// level, ownership and balance, and only then updates the wallet from the server's answer.
/// The client must never be trusted to confirm its own purchase.
abstract class StoreService {
  Future<PurchaseResult> buy(StoreKind kind, String id);

  /// Price and unlock level come from the catalogue, never from the caller.
  static ({int price, int minLevel})? lookup(StoreKind kind, String id) {
    switch (kind) {
      case StoreKind.card:
        for (final d in kCardDesigns) {
          if (d.id == id) return (price: d.price, minLevel: d.minLevel);
        }
      case StoreKind.table:
        for (final t in kTableThemes) {
          if (t.id == id) return (price: t.price, minLevel: 0);
        }
    }
    return null;
  }
}

class LocalStoreService implements StoreService {
  LocalStoreService(this.wallet);
  final StoreWallet wallet;
  bool _busy = false;

  @override
  Future<PurchaseResult> buy(StoreKind kind, String id) async {
    // One purchase at a time, so a double tap cannot buy twice.
    if (_busy) return PurchaseResult.alreadyOwned;
    _busy = true;
    try {
      final item = StoreService.lookup(kind, id);
      if (item == null) return PurchaseResult.unknownItem;
      if (wallet.ownedOf(kind).contains(id)) return PurchaseResult.alreadyOwned;
      if (wallet.level < item.minLevel) return PurchaseResult.locked;
      if (wallet.coins < item.price) return PurchaseResult.notEnoughCoins;
      wallet.commitPurchase(kind, id, item.price);
      return PurchaseResult.ok;
    } finally {
      _busy = false;
    }
  }
}
