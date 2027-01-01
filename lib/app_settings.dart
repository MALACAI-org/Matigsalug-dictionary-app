import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reading choices kept between launches. A storage failure must never stop
/// the offline dictionary from opening, so it only means defaults are used.
class AppSettings {
  AppSettings({
    this.themeMode = ThemeMode.system,
    this.linguistic = false,
    this._store,
  });

  static const _themeKey = 'themeMode';
  static const _linguisticKey = 'linguisticDetails';

  ThemeMode themeMode;
  bool linguistic;
  final SharedPreferencesAsync? _store;

  static Future<AppSettings> load() async {
    try {
      final store = SharedPreferencesAsync();
      final theme = await store.getString(_themeKey);
      return AppSettings(
        themeMode: ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system,
        linguistic: await store.getBool(_linguisticKey) ?? false,
        store: store,
      );
    } catch (error) {
      debugPrint('Settings could not be read: $error');
      return AppSettings();
    }
  }

  Future<void> setThemeMode(ThemeMode value) {
    themeMode = value;
    return _save((store) => store.setString(_themeKey, value.name));
  }

  Future<void> setLinguistic(bool value) {
    linguistic = value;
    return _save((store) => store.setBool(_linguisticKey, value));
  }

  Future<void> _save(
    Future<void> Function(SharedPreferencesAsync) write,
  ) async {
    final store = _store;
    if (store == null) return;
    try {
      await write(store);
    } catch (error) {
      debugPrint('Settings could not be saved: $error');
    }
  }
}
