import 'package:flutter/material.dart';

import '../i18n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/premium.dart';
import 'common.dart';
import 'root.dart';

class LangScreen extends StatelessWidget {
  const LangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = AppState.I;
    final lg = a.pickLang;
    return Scaffold(
      body: MenuBackground(
        child: Center(
          child: menuPage(context, [
            const Center(child: KachufulLogo(size: 44)),
            const SizedBox(height: 22),
            Text(
              t('lang', {}, lg),
              textAlign: TextAlign.center,
              style: display(21, color: KC.ink),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, box) {
                final w = (box.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final l in kLangs)
                      GestureDetector(
                        onTap: () {
                          a.sfx('tap');
                          a.pickLang = l[0];
                          a.refresh();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: w,
                          height: 80,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: lg == l[0]
                                  ? [KC.gold.withValues(alpha: .22), KC.gold.withValues(alpha: .05)]
                                  : [KC.surface2, KC.surface],
                            ),
                            border: Border.all(color: lg == l[0] ? KC.gold : KC.stroke, width: 1.5),
                            boxShadow: [
                              if (lg == l[0]) BoxShadow(color: KC.gold.withValues(alpha: .3), blurRadius: 26),
                              const BoxShadow(color: Color(0x59000000), blurRadius: 16, offset: Offset(0, 6)),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l[1], style: body(21, weight: FontWeight.w700)),
                              Text(
                                l[2],
                                style: body(13, color: KC.mute, weight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            GoldButton(label: t('cont', {}, lg), onTap: () => a.setLang(lg)),
          ]),
        ),
      ),
    );
  }
}
