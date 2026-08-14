import 'package:flutter/foundation.dart';
import '../services/settings_store.dart';

enum AppThemeMode { light, dark, system }

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SettingsStore? store})
      : _store = store ?? FileSettingsStore();

  final SettingsStore _store;

  AppThemeMode _themeMode = AppThemeMode.system;
  bool _remindersEnabled = false;

  AppThemeMode get themeMode => _themeMode;
  bool get remindersEnabled => _remindersEnabled;

  Future<void> loadSettings() async {
    try {
      final json = await _store.load();
      _themeMode = AppThemeMode.values.firstWhere(
        (e) => e.name == json['themeMode'],
        orElse: () => AppThemeMode.system,
      );
      _remindersEnabled = json['remindersEnabled'] as bool? ?? false;
      notifyListeners();
    } catch (e) {
      // Use defaults
    }
  }

  void setThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    _saveSettings();
    notifyListeners();
  }

  void setRemindersEnabled(bool enabled) {
    _remindersEnabled = enabled;
    _saveSettings();
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    await _store.save({
      'themeMode': _themeMode.name,
      'remindersEnabled': _remindersEnabled,
    });
  }

  Future<void> reset() async {
    await _store.clear();
    _themeMode = AppThemeMode.system;
    _remindersEnabled = false;
    notifyListeners();
  }
}
