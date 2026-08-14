import 'dart:convert';
import 'dart:io';
import '../models/day_of_week.dart';
import '../models/day_type_model.dart';
import '../utils/app_storage.dart';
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

    final dayTypes = (json['dayTypes'] as List<dynamic>? ?? [])
        .map((e) => DayType.fromJson(e as Map<String, dynamic>))
        .toList();

    final weekJson = json['week'] as Map<String, dynamic>? ?? {};
    final weekMapping = <Weekday, String?>{};
    for (final day in Weekday.values) {
      weekMapping[day] = weekJson[day.name] as String?;
    }

    return ScheduleData(dayTypes: dayTypes, weekMapping: weekMapping);
  }

  @override
  Future<void> save({
    required List<DayType> dayTypes,
    required Map<Weekday, String?> weekMapping,
  }) async {
    final file = await _file;
    final json = {
      'dayTypes': dayTypes.map((e) => e.toJson()).toList(),
      'week': {
        for (final entry in weekMapping.entries)
          if (entry.value != null) entry.key.name: entry.value,
      },
    };
    await file.writeAsString(jsonEncode(json));
  }

  Future<File> get _file async {
    final directory = await _directoryProvider();
    return File('${directory.path}/schedule.json');
  }
}
