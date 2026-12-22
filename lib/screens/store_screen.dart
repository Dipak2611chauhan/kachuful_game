import 'package:flutter/material.dart';

import '../cosmetics/cosmetics.dart';
import '../game/cards.dart';
import '../i18n.dart';
import '../state/app_state.dart';
import '../state/store_service.dart';
import '../theme.dart';
import '../widgets/playing_card.dart';
import '../widgets/premium.dart';
import 'modals.dart';
import 'root.dart';

/// Card designs and table themes. Bought with game coins; only the look changes.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = AppState.I;
    final pad = MediaQuery.paddingOf(context);
    final w = MediaQuery.sizeOf(context).width;
    final cards = a.storeTab == 'cards';
    final cols = w >= 1200 ? 5 : (w >= 900 ? 4 : (w >= 600 ? 3 : 2));
    final ids = cards ? [for (final d in kCardDesigns) d.id] : [for (final t in kTableThemes) t.id];
    final kind = cards ? StoreKind.card : StoreKind.table;

    return Scaffold(
      backgroundColor: KC.bg,
      body: MenuBackground(
        child: Padding(
          padding: EdgeInsets.fromLTRB(KS.lg + pad.left, pad.top + KS.sm, KS.lg + pad.right, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                children: [
                  ScreenHeader(title: t('store'), onBack: () => a.go(Screen.home), onCoins: () => openShop(context)),
                  const SizedBox(height: KS.md),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Seg(
                      labels: [t('cardDesigns'), t('tableThemes')],
                      selected: cards ? 0 : 1,
                      onChanged: (i) {
                        a.storeTab = i == 0 ? 'cards' : 'tables';
                        a.refresh();
                      },
                    ),
                  ),
                  const SizedBox(height: KS.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cards ? t('cardStoreSub') : t('tableStoreSub'),
                          style: Ty.caption,
                        ),
                      ),
                      if (!cards && a.p.tableTheme != 'velvet')
                        PressScale(
                          onTap: () {
                            a.equipTable('velvet');
                            a.toast(t('resetDone'), type: ToastType.info);
                          },
                          label: t('resetDefault'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              AppIcon('reset', size: 15, color: KC.gold),
                              const SizedBox(width: 4),
                              Text(t('resetDefault'), style: body(12.5, color: KC.gold, weight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: KS.sm),
                  Expanded(
                    child: GridView.builder(
                      padding: EdgeInsets.only(bottom: pad.bottom + KS.xxl),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        mainAxisSpacing: KS.md,
                        crossAxisSpacing: KS.md,
                        mainAxisExtent: KT.sz(cards ? 238 : 214),
                      ),
                      itemCount: ids.length,
                      itemBuilder: (context, i) => _StoreTile(kind: kind, id: ids[i]),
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

/// Item state as the player sees it.
enum ItemState { equipped, owned, buyable, locked }

ItemState itemState(StoreKind kind, String id) {
  final a = AppState.I;
  final equipped = kind == StoreKind.card ? a.p.cardDesign == id : a.p.tableTheme == id;
  if (equipped) return ItemState.equipped;
  if (a.ownedOf(kind).contains(id)) return ItemState.owned;
  final info = StoreService.lookup(kind, id)!;
  if (a.level < info.minLevel) return ItemState.locked;
  return ItemState.buyable;
}

String itemName(StoreKind kind, String id) =>
    kind == StoreKind.card ? t('designName_$id') : t('themeName_$id');

/// The big picture of an item.
Widget itemPreview(StoreKind kind, String id, {double scale = 1}) {
  if (kind == StoreKind.card) {
    final d = cardDesignById(id);
    final cw = KT.sz(50) * scale;
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(colors: [Color.lerp(d.backAccent, KC.bg, .55)!, KC.bg2], radius: .9),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      // Shrinks the cards on narrow phones instead of cutting them off.
      child: FittedBox(fit: BoxFit.scaleDown, child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.rotate(angle: -.14, child: CardBack(width: cw, design: d)),
          SizedBox(width: cw * .08),
          Transform.translate(
            offset: Offset(0, -cw * .08),
            child: CardFace(card: const PlayingCard(Suit.spades, 14), width: cw, design: d),
          ),
          SizedBox(width: cw * .08),
          Transform.rotate(angle: .14, child: CardFace(card: const PlayingCard(Suit.hearts, 13), width: cw, design: d)),
        ],
      )),
    );
  }
  final th = tableThemeById(id);
  final cw = KT.sz(30) * scale;
  return CustomPaint(
    painter: FeltPainter(th, radius: 0),
    child: Center(
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Transform.rotate(angle: -.2, child: CardFace(card: const PlayingCard(Suit.diamonds, 12), width: cw)),
        SizedBox(width: cw * .2),
        Transform.rotate(angle: .15, child: CardFace(card: const PlayingCard(Suit.clubs, 14), width: cw)),
      ]),
    ),
  );
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({required this.kind, required this.id});
  final StoreKind kind;
  final String id;

  @override
  Widget build(BuildContext context) {
    final st = itemState(kind, id);
    final info = StoreService.lookup(kind, id)!;
    final tag = kind == StoreKind.card ? cardDesignById(id).tag : tableThemeById(id).tag;
    return PressScale(
      onTap: () => openItem(context, kind, id),
      label: itemName(kind, id),
      child: GoldFrame(
        highlight: st == ItemState.equipped,
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(KR.md),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    itemPreview(kind, id),
                    if (st == ItemState.locked)
                      Container(
                        color: const Color(0x99000000),
                        alignment: Alignment.center,
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          AppIcon('lock', size: 26, color: KC.mute),
                          const SizedBox(height: 4),
                          Text(t('levelReq', {'n': info.minLevel}), style: body(12, color: KC.mute, weight: FontWeight.w600)),
                        ]),
                      ),
                    if (tag != null) Positioned(top: 6, left: 6, child: KTag(t('tag_$tag'), color: _tagColor(tag), dark: tag == 'festival')),
                    if (st == ItemState.equipped)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color: KC.success, shape: BoxShape.circle),
                          child: AppIcon('check', size: 13, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(itemName(kind, id), maxLines: 1, overflow: TextOverflow.ellipsis, style: display(15)),
            const SizedBox(height: 6),
            _stateButton(context, st, info.price),
          ],
        ),
      ),
    );
  }

  Widget _stateButton(BuildContext context, ItemState st, int price) {
    switch (st) {
      case ItemState.equipped:
        return KButton(label: t('equipped'), onTap: null, size: 'sm', icon: 'check');
      case ItemState.owned:
        return KButton(label: t('equip'), onTap: () => equipItem(kind, id), size: 'sm', variant: KVariant.secondary);
      case ItemState.locked:
        return KButton(label: t('locked'), onTap: () => openItem(context, kind, id), size: 'sm', variant: KVariant.secondary, icon: 'lock');
      case ItemState.buyable:
        return KButton(
          label: fmt(price),
          leading: const CoinIcon(size: 18),
          onTap: () => confirmPurchase(context, kind, id),
          size: 'sm',
          variant: KVariant.success,
        );
    }
  }
}

Color _tagColor(String tag) => switch (tag) {
      'new' => KC.info,
      'festival' => KC.gold,
      'limited' => KC.purple,
      _ => KC.danger,
    };

void equipItem(StoreKind kind, String id) {
  final a = AppState.I;
  if (kind == StoreKind.card) {
    a.equipCard(id);
  } else {
    a.equipTable(id);
  }
  a.toast(t('equippedMsg', {'n': itemName(kind, id)}), type: ToastType.success);
}

/// Large preview with details and the right action.
Future<void> openItem(BuildContext context, StoreKind kind, String id) {
  return showSheet(context, (ctx) {
    final st = itemState(kind, id);
    final info = StoreService.lookup(kind, id)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(itemName(kind, id), textAlign: TextAlign.center, style: Ty.h1),
        const SizedBox(height: 4),
        Text(
          kind == StoreKind.card ? t('designDesc_$id') : t('themeDesc_$id'),
          textAlign: TextAlign.center,
          style: Ty.bodyS,
        ),
        const SizedBox(height: KS.lg),
        ClipRRect(
          borderRadius: BorderRadius.circular(KR.lg),
          child: SizedBox(height: KT.sz(200), child: itemPreview(kind, id, scale: 1.7)),
        ),
        const SizedBox(height: KS.sm),
        Text(t('looksOnly'), textAlign: TextAlign.center, style: Ty.caption),
        const SizedBox(height: KS.lg),
        switch (st) {
          ItemState.equipped => KButton(label: t('equipped'), onTap: null, icon: 'check'),
          ItemState.owned => KButton(
              label: t('equip'),
              onTap: () {
                equipItem(kind, id);
                Navigator.of(ctx).maybePop();
              },
            ),
          ItemState.locked => KButton(label: t('levelReq', {'n': info.minLevel}), onTap: null, icon: 'lock'),
          ItemState.buyable => KButton(
              label: '${t('buy')}  ${fmt(info.price)}',
              leading: const CoinIcon(size: 22),
              onTap: () async {
                final ok = await confirmPurchase(context, kind, id);
                if (ok && ctx.mounted) Navigator.of(ctx).maybePop();
              },
            ),
        },
      ],
    );
  });
}

/// "Buy X for N coins?" then the store checks and completes the purchase.
Future<bool> confirmPurchase(BuildContext context, StoreKind kind, String id) async {
  final a = AppState.I;
  final info = StoreService.lookup(kind, id)!;
  if (a.ownedOf(kind).contains(id)) {
    a.toast(t('alreadyOwned'), type: ToastType.info);
    return false;
  }
  final yes = await showConfirm(
    context,
    icon: kind == StoreKind.card ? 'cards' : 'table',
    title: t('confirmBuyT'),
    message: t('confirmBuyB', {'item': itemName(kind, id), 'n': fmt(info.price)}),
    extra: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(t('balanceAfter'), style: Ty.bodyS),
        const SizedBox(width: 6),
        const CoinIcon(size: 18),
        const SizedBox(width: 4),
        Text(fmt(a.p.coins - info.price),
            style: numStyle(14, color: a.p.coins >= info.price ? KC.gold2 : KC.danger)),
      ],
    ),
    confirm: t('buy'),
  );
  if (yes != true) return false;
  final res = await a.store.buy(kind, id);
  switch (res) {
    case PurchaseResult.ok:
      a.sfx('coin');
      a.confetti();
      if (kind == StoreKind.card) {
        a.equipCard(id);
      } else {
        a.equipTable(id);
      }
      a.toast(t('boughtB', {'n': itemName(kind, id)}), type: ToastType.success, title: t('boughtT'));
      a.notify('bag', 'boughtT', 'boughtB', {'n': itemName(kind, id)});
      return true;
    case PurchaseResult.alreadyOwned:
      a.toast(t('alreadyOwned'), type: ToastType.info);
    case PurchaseResult.notEnoughCoins:
      a.toast(t('needMore', {'n': fmt(info.price - a.p.coins)}), type: ToastType.error, title: t('broke'));
      if (context.mounted) openBroke(context);
    case PurchaseResult.locked:
      a.toast(t('levelReq', {'n': info.minLevel}), type: ToastType.warning);
    case PurchaseResult.unknownItem:
      a.toast(t('storeError'), type: ToastType.error);
  }
  return false;
}
