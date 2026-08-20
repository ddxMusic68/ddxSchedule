import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../models/day_of_week.dart';
import '../models/day_type_model.dart';
import '../models/time_block_model.dart';
import '../services/database_service.dart';
import '../services/schedule_codec.dart';
import '../services/schedule_store.dart';

class ScheduleProvider extends ChangeNotifier {
  ScheduleProvider({ScheduleStore? store})
      : _store = store ?? DatabaseService();

  final ScheduleStore _store;

  List<DayType> _dayTypes = [];
  Map<Weekday, String?> _weekMapping = {};
  int _revision = 0;

  /// Incremented on every loaded or persisted change so dependents can detect
  /// schedule mutations without comparing list identities.
  int get revision => _revision;

  List<DayType> get dayTypes => List.unmodifiable(_dayTypes);
  Map<Weekday, String?> get weekMapping => Map.unmodifiable(_weekMapping);

  DayType? getDayTypeById(String? id) {
    if (id == null) return null;
    for (final dayType in _dayTypes) {
      if (dayType.id == id) return dayType;
    }
    return null;
  }

  DayType? dayTypeForWeekday(Weekday day) {
    return getDayTypeById(_weekMapping[day]);
  }

  Future<void> load() async {
    final data = await _store.load();
    _dayTypes = data.dayTypes;
    _weekMapping = data.weekMapping;
    _revision++;
    notifyListeners();
  }

  Future<void> addDayType(DayType dayType) async {
    _dayTypes = [..._dayTypes, dayType];
    await _persist();
  }

  Future<void> updateDayType(DayType dayType) async {
    _dayTypes = [
      for (final day in _dayTypes) day.id == dayType.id ? dayType : day,
    ];
    await _persist();
  }

  Future<void> deleteDayType(String id) async {
    _dayTypes = _dayTypes.where((day) => day.id != id).toList();
    _weekMapping = {
      for (final entry in _weekMapping.entries)
        entry.key: entry.value == id ? null : entry.value,
    };
    await _persist();
  }

  Future<void> addTimeBlock(String dayTypeId, TimeBlock block) async {
    _dayTypes = [
      for (final day in _dayTypes)
        if (day.id == dayTypeId)
          day.copyWith(timeBlocks: [...day.timeBlocks, block])
        else
          day,
    ];
    await _persist();
  }

  Future<void> updateTimeBlock(String dayTypeId, TimeBlock block) async {
    _dayTypes = [
      for (final day in _dayTypes)
        if (day.id == dayTypeId)
          day.copyWith(timeBlocks: [
            for (final existing in day.timeBlocks)
              existing.id == block.id ? block : existing,
          ])
        else
          day,
    ];
    await _persist();
  }

  Future<void> bulkUpdateTimeBlocks(
    String dayTypeId,
    List<TimeBlock> blocks,
  ) async {
    _dayTypes = [
      for (final day in _dayTypes)
        if (day.id == dayTypeId)
          day.copyWith(timeBlocks: blocks)
        else
          day,
    ];
    await _persist();
  }

  Future<void> deleteTimeBlock(String dayTypeId, String blockId) async {
    _dayTypes = [
      for (final day in _dayTypes)
        if (day.id == dayTypeId)
          day.copyWith(
            timeBlocks:
                day.timeBlocks.where((block) => block.id != blockId).toList(),
          )
        else
          day,
    ];
    await _persist();
  }

  Future<void> assignDayType(Weekday day, String? dayTypeId) async {
    _weekMapping = {..._weekMapping, day: dayTypeId};
    await _persist();
  }

  String exportJson() {
    return jsonEncode(
      scheduleToJson(dayTypes: _dayTypes, weekMapping: _weekMapping),
    );
  }

  Future<void> importJson(String content) async {
    final data = scheduleFromJson(jsonDecode(content) as Map<String, dynamic>);
    _dayTypes = data.dayTypes;
    _weekMapping = data.weekMapping;
    await _persist();
  }

  Future<void> clearAll() async {
    await _store.clear();
    _dayTypes = [];
    _weekMapping = {};
    _revision++;
    notifyListeners();
  }

  Future<void> _persist() async {
    await _store.save(
      dayTypes: _dayTypes,
      weekMapping: _weekMapping,
    );
    _revision++;
    notifyListeners();
  }
}
