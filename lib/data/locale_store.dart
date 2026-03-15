import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'strings.dart';

class LocaleStore extends ChangeNotifier {
  String _locale = 'uz';

  String get locale => _locale;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _locale = prefs.getString('mymahalla_locale') ?? 'uz';
    notifyListeners();
  }

  Future<void> setLocale(String loc) async {
    _locale = loc;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mymahalla_locale', loc);
    notifyListeners();
  }

  String tr(String key) => AppStrings.get(key, _locale);

  String get localeName {
    switch (_locale) {
      case 'ru': return 'Русский';
      case 'uz_cyrl': return 'Ўзбек (Кирилл)';
      default: return "O'zbek (Lotin)";
    }
  }
}
