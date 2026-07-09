import 'package:flutter/material.dart';

class LocaleProvider extends ChangeNotifier {
  String _locale = 'vi';

  String get locale => _locale;

  bool get isEnglish => _locale == 'en';

  void toggleLocale() {
    _locale = _locale == 'vi' ? 'en' : 'vi';
    notifyListeners();
  }

  void setLocale(String lang) {
    if (_locale != lang) {
      _locale = lang;
      notifyListeners();
    }
  }
}
