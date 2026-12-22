import 'package:flutter/material.dart';

import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/premium.dart';
import 'modals.dart';
import 'common.dart';
import 'root.dart';
import 'tables_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = AppState.I;
    final create = a.friendsTab == 'create';
    return Scaffold(
      body: MenuBackground(
        child: menuPage(context, [
          ScreenHeader(title: t('friends'), onBack: () => a.go(Screen.home), onCoins: () => openShop(context)),
          const SizedBox(height: 10),
          const Center(child: Icon3D('friends', size: 96)),
          const SizedBox(height: 10),
          Seg(
            labels: [t('create'), t('join')],
            selected: create ? 0 : 1,
            onChanged: (i) {
              a.sfx('tap');
              a.friendsTab = i == 0 ? 'create' : 'join';
              a.refresh();
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: glassBox(r: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (create) ...[
                  optionPickers(),
                  const SizedBox(height: 14),
                  GoldButton(label: t('create'), onTap: a.createRoom),
                ] else ...[
                  label(t('enter')),
                  TextField(
                    controller: _code,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.characters,
                    style: body(26, color: KC.gold2, weight: FontWeight.w800).copyWith(letterSpacing: 9),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'ABCD',
                      hintStyle: body(
                        26,
                        color: KC.mute.withValues(alpha: .35),
                        weight: FontWeight.w800,
                      ).copyWith(letterSpacing: 9),
                      filled: true,
                      fillColor: const Color(0x66000000),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: KC.stroke, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: KC.gold, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GoldButton(
                    label: t('joinBtn'),
                    onTap: () {
                      final c = _code.text.trim().toUpperCase();
                      if (c.length < 4) {
                        a.toast(t('enter'));
                        return;
                      }
                      a.joinRoom(c);
                    },
                  ),
                ],
                const SizedBox(height: 14),
                note(t('friendsFree')),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AdBanner(line1: t('ad'), line2: t('adSample')),
        ]),
      ),
    );
  }
}
