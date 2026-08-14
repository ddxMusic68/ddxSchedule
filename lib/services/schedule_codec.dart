import '../models/day_of_week.dart';
import '../models/day_type_model.dart';
import 'schedule_store.dart';

Map<String, dynamic> scheduleToJson({
  required List<DayType> dayTypes,
  required Map<Weekday, String?> weekMapping,
}) {
  return {
    'version': 1,
    'dayTypes': dayTypes.map((e) => e.toJson()).toList(),
    'week': {
      for (final entry in weekMapping.entries)
        if (entry.value != null) entry.key.name: entry.value,
    },
  };
}

ScheduleData scheduleFromJson(Map<String, dynamic> json) {
  final dayTypesJson = json['dayTypes'];
  if (dayTypesJson is! List) {
    throw FormatException(
      'This file isn\'t a ddx schedule backup: expected "dayTypes" list, '
      'found keys ${json.keys.toList()}',
    );
  }
  final dayTypes = dayTypesJson.map((e) {
    if (e is! Map<String, dynamic>) {
      throw const FormatException('Malformed day type entry');
    }
    return DayType.fromJson(e);
  }).toList();

  final weekJson = json['week'];
  if (weekJson is! Map) {
    throw FormatException(
      'This file isn\'t a ddx schedule backup: expected "week" object, '
      'found keys ${json.keys.toList()}',
    );
  }
  final weekMapping = <Weekday, String?>{};
  for (final day in Weekday.values) {
    final value = weekJson[day.name];
    weekMapping[day] = value is String ? value : null;
  }

  return ScheduleData(dayTypes: dayTypes, weekMapping: weekMapping);
}
