import 'dart:convert';

import 'i18n_data.dart';
import 'i18n_extra.dart';

/// The six languages: code, native name, English name.
late final List<List<String>> kLangs;
late final Map<String, dynamic> _all;

/// Language used for text right now (set by the app state).
String currentLang = 'en';

void initI18n() {
  final d = jsonDecode(kI18nJson) as Map<String, dynamic>;
  kLangs = [for (final l in d['langs'] as List) (l as List).cast<String>()];
  _all = d['i18n'] as Map<String, dynamic>;
  final extra = jsonDecode(kI18nExtraJson) as Map<String, dynamic>;
  extra.forEach((lang, m) {
    final target = (_all[lang] ??= <String, dynamic>{}) as Map<String, dynamic>;
    target.addAll((m as Map).cast<String, dynamic>());
  });
}

dynamic _raw(String k, [String? lang]) {
  final lg = lang ?? currentLang;
  return (_all[lg] as Map<String, dynamic>?)?[k] ?? (_all['en'] as Map<String, dynamic>)[k];
}

/// Translated text, with {placeholders} filled in.
String t(String k, [Map<String, Object?> o = const {}, String? lang]) {
  final s = _raw(k, lang);
  if (s is! String) return k;
  return s.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => '${o[m[1]] ?? ''}');
}

/// A list of texts (chat lines, rules).
List<String> tl(String k) => ((_raw(k) as List?) ?? const []).cast<String>();

/// A map of texts (suit names, theme names).
String tm(String k, String key) => ((_raw(k) as Map?)?[key] as String?) ?? key;

/// Indian style number: 1,00,000.
String fmt(num n) {
  final neg = n < 0;
  final s = n.abs().round().toString();
  if (s.length <= 3) return neg ? '-$s' : s;
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${neg ? '-' : ''}${parts.join(',')},$last3';
}
