import 'dart:convert';
import 'dart:io';
import '../models/day_type_model.dart';
import '../models/day_of_week.dart';
import '../utils/app_storage.dart';
import 'schedule_codec.dart';
import 'schedule_store.dart';

class DatabaseService implements ScheduleStore {
  DatabaseService({Future<Directory> Function()? directoryProvider})
      : _directoryProvider = directoryProvider ?? getAppDataDirectory;

  final Future<Directory> Function() _directoryProvider;

  @override
  Future<ScheduleData> load() async {
    final file = await _file;
    if (!await file.exists()) {
      return const ScheduleData(dayTypes: [], weekMapping: {});
    }
    final content = await file.readAsString();
    final json = jsonDecode(content) as Map<String, dynamic>;
    return scheduleFromJson(json);
  }

  @override
  Future<void> save({
    required List<DayType> dayTypes,
    required Map<Weekday, String?> weekMapping,
  }) async {
    final file = await _file;
    final json = scheduleToJson(dayTypes: dayTypes, weekMapping: weekMapping);
    await file.writeAsString(jsonEncode(json));
  }

  @override
  Future<void> clear() async {
    final file = await _file;
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<File> get _file async {
    final directory = await _directoryProvider();
    return File('${directory.path}/schedule.json');
  }
}
