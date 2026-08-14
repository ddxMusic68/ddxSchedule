import 'package:ddx_schedule/providers/settings_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/fake_settings_store.dart';

void main() {
  test('persists theme mode and remindersEnabled', () async {
    final store = FakeSettingsStore();
    final provider = SettingsProvider(store: store);

    provider.setThemeMode(AppThemeMode.dark);
    provider.setRemindersEnabled(true);
    await pumpEventQueue();

    expect(store.data['themeMode'], AppThemeMode.dark.name);
    expect(store.data['remindersEnabled'], isTrue);
  });

  test('loadSettings restores remindersEnabled', () async {
    final store = FakeSettingsStore({
      'themeMode': 'dark',
      'remindersEnabled': true,
    });
    final provider = SettingsProvider(store: store);
    await provider.loadSettings();

    expect(provider.themeMode, AppThemeMode.dark);
    expect(provider.remindersEnabled, isTrue);
  });

  test('loadSettings defaults when no file data exists', () async {
    final provider = SettingsProvider(store: FakeSettingsStore());
    await provider.loadSettings();

    expect(provider.themeMode, AppThemeMode.system);
    expect(provider.remindersEnabled, isFalse);
  });

  test('reset clears saved settings and restores defaults', () async {
    final store = FakeSettingsStore({
      'themeMode': 'dark',
      'remindersEnabled': true,
    });
    final provider = SettingsProvider(store: store);
    await provider.loadSettings();

    await provider.reset();

    expect(provider.themeMode, AppThemeMode.system);
    expect(provider.remindersEnabled, isFalse);
    expect(store.data, isEmpty);
  });
}
