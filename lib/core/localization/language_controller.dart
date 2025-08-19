// core/localization/language_controller.dart

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageController extends ChangeNotifier {
  static const _kKey = 'smart_camellia_lang';
  String _lang = 'en';

  String get lang => _lang;

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    _lang = sp.getString(_kKey) ?? 'en';
    debugPrint('[Lang] loaded: $_lang');
    notifyListeners();
  }

  Future<void> setLang(String code) async {
    if (code == _lang) return;
    _lang = code;
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kKey, _lang);
    debugPrint('[Lang] changed: $_lang');
    notifyListeners();
  }
}
