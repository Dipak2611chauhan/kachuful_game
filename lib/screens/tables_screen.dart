import 'package:flutter/material.dart';

import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/premium.dart';
import 'common.dart';
import 'modals.dart';
import 'root.dart';

/// Players / mode pickers used by the tables and friends screens.
Widget optionPickers() {
  final a = AppState.I;
  final modes = kModes.keys.toList();
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      label(t('players')),
      Seg(
        labels: const ['3', '4', '5', '6'],
        selected: a.selPlayers - 3,
        onChanged: (i) {
          a.sfx('tap');
          a.selPlayers = i + 3;
          a.refresh();
        },
      ),
      const SizedBox(height: 14),
      label(t('mode')),
      Seg(
        labels: [for (final m in modes) t(m)],
        subs: [
          for (final m in modes) t('rounds', {'n': kModes[m]!.length}),
        ],
        selected: modes.indexOf(a.selMode),
        onChanged: (i) {
          a.sfx('tap');
          a.selMode = modes[i];
          a.refresh();
        },
      ),
    ],
  );
}

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = AppState.I;
    final list = kTables.where((tb) => a.kind == 'cpu' || tb.entry > 0).toList();
    return Scaffold(
      body: MenuBackground(
        child: menuPage(context, [
          ScreenHeader(title: t(a.kind), onBack: () => a.go(Screen.home), onCoins: () => openShop(context)),
          const SizedBox(height: 14),
          optionPickers(),
          const SizedBox(height: 14),
          label(t('tables')),
          for (final tb in list) Padding(padding: const EdgeInsets.only(bottom: 12), child: _tableCard(context, tb)),
          const SizedBox(height: 2),
          AdBanner(line1: t('ad'), line2: t('adSample')),
        ]),
      ),
    );
  }

  Widget _tableCard(BuildContext context, TableInfo tb) {
    final a = AppState.I;
    final lock = tb.entry > a.p.coins;
    void go() {
      if (!a.startTable(tb.id)) openBroke(context);
    }

    return PressScale(
      onTap: go,
      label: t(tb.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(KR.lg),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(Color(tb.a), KC.surface, .35)!, KC.surface],
          ),
          border: Border.all(color: Color(tb.m2).withValues(alpha: .55)),
          boxShadow: KShadow.md,
        ),
        child: Row(
          children: [
            Container(
              width: KT.sz(56),
              height: KT.sz(56),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(tb.m1), Color(tb.m2)],
                ),
                boxShadow: [BoxShadow(color: Color(tb.m2).withValues(alpha: .45), blurRadius: 14)],
              ),
              child: AppIcon(tb.icon, size: KT.sz(28), color: Color.lerp(Color(tb.b), Colors.black, .2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t(tb.id), style: display(18)),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      _info(t('entry'), tb.entry > 0 ? fmt(tb.entry) : t('freeT'), coin: tb.entry > 0),
                      if (tb.entry > 0) _info(t('prize'), fmt(prizeFor(tb.entry, a.selPlayers)), coin: true, gold: true),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GreenButton(
              grey: lock,
              onTap: go,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (lock) ...[const AppIcon('lock', size: 15, color: KC.dim), const SizedBox(width: 4)],
                  Text(lock ? t('lockedNeed', {'n': fmt(tb.entry)}) : t('play')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String k, String v, {bool coin = false, bool gold = false}) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$k ', style: body(12, color: KC.mute)),
          if (coin) ...[const CoinIcon(size: 15), const SizedBox(width: 3)],
          Text(v, style: numStyle(13, color: gold ? KC.gold2 : KC.ink)),
        ],
      ));
}
