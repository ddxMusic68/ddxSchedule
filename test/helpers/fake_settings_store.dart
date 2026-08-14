import 'package:ddx_schedule/services/settings_store.dart';

class FakeSettingsStore implements SettingsStore {
  FakeSettingsStore([Map<String, dynamic>? data]) : data = {...?data};

  Map<String, dynamic> data;

  @override
  Future<Map<String, dynamic>> load() async => Map.of(data);

  @override
  Future<void> save(Map<String, dynamic> json) async {
    data = Map.of(json);
  }

  @override
  Future<void> clear() async {
    data = {};
  }
}
