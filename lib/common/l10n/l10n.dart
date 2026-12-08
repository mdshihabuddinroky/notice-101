import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

extension L10nContext on BuildContext {
  // the context makes the widget rebuild on a language change
  String t(String key, {Map<String, String>? args}) => key.tr(context: this, namedArgs: args);

  bool get isBangla => locale.languageCode == 'bn';

  String digits(num value) {
    final text = value.toString();
    if (!isBangla) return text;
    const bn = '০১২৩৪৫৬৭৮৯';
    return text.replaceAllMapped(RegExp(r'\d'), (m) => bn[int.parse(m[0]!)]);
  }
}
