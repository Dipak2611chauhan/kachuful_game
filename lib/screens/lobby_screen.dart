import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/premium.dart';
import 'common.dart';
import 'modals.dart';
import 'root.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 6))
    ..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = AppState.I;
    final l = a.lobby;
    if (l == null) return const SizedBox.shrink();
    final full = l.seats.length >= l.n;
    final fr = l.kind == 'friends';
    final status = full ? (fr && l.host ? t('ready') : t('waitStart')) : (fr ? t('waitFriends') : t('finding'));
    return Scaffold(
      body: MenuBackground(
        child: menuPage(context, [
          ScreenHeader(
            title: t(fr ? 'friends' : l.kind),
            onBack: () => a.go(Screen.home),
            onCoins: () => openShop(context),
          ),
          const SizedBox(height: 14),
          if (fr)
            _codeBox(l)
          else ...[
            Center(
              child: RotationTransition(turns: _spin, child: const Icon3D('globe', size: 90)),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                InfoChip(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${t('entry')} '),
                      if (l.entry > 0) const CoinIcon(size: 16),
                      Text(
                        l.entry > 0 ? fmt(l.entry) : t('freeT'),
                        style: body(13, color: KC.gold2, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                if (l.entry > 0)
                  InfoChip(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${t('prize')} '),
                        const CoinIcon(size: 16),
                        Text(
                          fmt(l.prize),
                          style: body(13, color: KC.gold2, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                InfoChip(child: Text(t(l.mode))),
              ],
            ),
          ],
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, box) {
              final w = (box.maxWidth - 20) / 3;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < l.n; i++)
                    SizedBox(width: w, child: _slot(i < l.seats.length ? l.seats[i] : null, fr && i == 0)),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            status,
            textAlign: TextAlign.center,
            style: display(18, color: KC.gold2),
          ),
          if (fr && l.host) ...[
            const SizedBox(height: 14),
            GoldButton(label: t('start'), onTap: full ? a.startRoom : null),
          ],
          if (fr) ...[const SizedBox(height: 12), note(t('simNote'))],
        ]),
      ),
    );
  }

  Widget _codeBox(Lobby l) {
    final a = AppState.I;
    final msg = '${t('code')}: ${l.code} — Kachuful';
    return GoldFrame(
      radius: KR.xl,
      highlight: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      child: Column(
        children: [
          Text(t('code'), style: body(13, color: KC.mute)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final ch in l.code.split(''))
                Container(
                  width: 50,
                  height: 60,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0x80000000),
                    border: Border.all(color: KC.strokeStrong, width: 1.5),
                  ),
                  child: Text(
                    ch,
                    style: display(32, color: KC.gold2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlineGoldButton(
                  label: t('copy'),
                  icon: const AppIcon('copy', size: 18, color: KC.gold2),
                  onTap: () async {
                    try {
                      await Clipboard.setData(ClipboardData(text: l.code));
                      a.toast(t('copied'), type: ToastType.success);
                    } catch (_) {
                      a.toast(l.code);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: KButton(
                  label: 'WhatsApp',
                  icon: 'whatsapp',
                  variant: KVariant.success,
                  onTap: () async {
                    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(msg)}');
                    try {
                      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
                      if (!ok) a.toast(msg);
                    } catch (_) {
                      a.toast(msg);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _slot(Seat? s, bool host) {
    final a = AppState.I;
    if (s == null) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: glassBox(),
        child: Column(
          children: [
            RotationTransition(
              turns: _spin,
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: KC.strokeStrong, width: 2),
                ),
                child: const Align(
                  alignment: Alignment.topCenter,
                  child: CircleAvatar(radius: 4, backgroundColor: KC.gold),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t('slot'),
              style: body(14, color: KC.mute, weight: FontWeight.w500),
            ),
          ],
        ),
      );
    }
    final name = s.me ? a.meName : s.name;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .6, end: 1),
      duration: KMotion.d(350),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: glassBox(),
        child: Column(
          children: [
            PlayerAvatar(name: name, color: Color(s.me ? a.p.color : s.color), size: 46),
            const SizedBox(height: 8),
            Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: body(14, weight: FontWeight.w700),
            ),
            if (host)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: KC.gold, borderRadius: BorderRadius.circular(6)),
                child: Text(
                  t('host'),
                  style: body(10, color: KC.goldInk, weight: FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
