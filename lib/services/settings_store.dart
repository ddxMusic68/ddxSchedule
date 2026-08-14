import 'dart:convert';
import 'dart:io';
import '../utils/app_storage.dart';

abstract class SettingsStore {
  Future<Map<String, dynamic>> load();

  Future<void> save(Map<String, dynamic> json);

  Future<void> clear();
}

class FileSettingsStore implements SettingsStore {
  Future<File> get _file async {
    final directory = await getAppDataDirectory();
    return File('${directory.path}/settings.json');
  }

  @override
  Future<Map<String, dynamic>> load() async {
    final file = await _file;
    if (!await file.exists()) return {};
    final content = await file.readAsString();
    return jsonDecode(content) as Map<String, dynamic>;
  }

  @override
  Future<void> save(Map<String, dynamic> json) async {
    final file = await _file;
    await file.writeAsString(jsonEncode(json));
  }

  @override
  Future<void> clear() async {
    final file = await _file;
    if (await file.exists()) {
      await file.delete();
    }
  }
}
