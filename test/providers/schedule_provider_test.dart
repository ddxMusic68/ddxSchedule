import 'dart:io';

import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/providers/schedule_provider.dart';
import 'package:ddx_schedule/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('schedule_test');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  ScheduleProvider buildProvider() {
    return ScheduleProvider(
      store: DatabaseService(directoryProvider: () async => tempDir),
    );
  }

  test('adds and persists a day type', () async {
    final provider = buildProvider();
    await provider.load();
    const dayType = DayType(id: 'd1', name: 'Workday', color: Colors.blue);
    await provider.addDayType(dayType);
    expect(provider.dayTypes, hasLength(1));

    final reloaded = buildProvider();
    await reloaded.load();
    expect(reloaded.dayTypes, hasLength(1));
    expect(reloaded.dayTypes.first.name, 'Workday');
  });

  test('assigns day types to weekdays and persists the mapping', () async {
    final provider = buildProvider();
    await provider.load();
    const dayType = DayType(id: 'd1', name: 'Workday', color: Colors.blue);
    await provider.addDayType(dayType);
    await provider.assignDayType(Weekday.monday, dayType.id);
    expect(provider.dayTypeForWeekday(Weekday.monday)?.id, 'd1');
    expect(provider.dayTypeForWeekday(Weekday.tuesday), isNull);

    final reloaded = buildProvider();
    await reloaded.load();
    expect(reloaded.dayTypeForWeekday(Weekday.monday)?.name, 'Workday');
  });

  test('adds and persists a time block to a day type', () async {
    final provider = buildProvider();
    await provider.load();
    const dayType = DayType(id: 'd1', name: 'Workday', color: Colors.blue);
    await provider.addDayType(dayType);
    const block = TimeBlock(
      id: 'b1',
      name: 'Work',
      startMinutes: 540,
      endMinutes: 1020,
      color: Colors.green,
    );
    await provider.addTimeBlock('d1', block);
    expect(provider.getDayTypeById('d1')!.timeBlocks, hasLength(1));

    final reloaded = buildProvider();
    await reloaded.load();
    expect(reloaded.getDayTypeById('d1')!.timeBlocks.first.name, 'Work');
  });

  test('updates and deletes time blocks', () async {
    final provider = buildProvider();
    await provider.load();
    const dayType = DayType(id: 'd1', name: 'Workday', color: Colors.blue);
    await provider.addDayType(dayType);
    const block = TimeBlock(
      id: 'b1',
      name: 'Work',
      startMinutes: 540,
      endMinutes: 1020,
      color: Colors.green,
    );
    await provider.addTimeBlock('d1', block);

    await provider.updateTimeBlock(
      'd1',
      block.copyWith(name: 'Focus', endMinutes: 1080),
    );
    expect(provider.getDayTypeById('d1')!.timeBlocks.first.name, 'Focus');
    expect(provider.getDayTypeById('d1')!.timeBlocks.first.endMinutes, 1080);

    await provider.deleteTimeBlock('d1', 'b1');
    expect(provider.getDayTypeById('d1')!.timeBlocks, isEmpty);
  });

  test('deleting a day type clears week assignments', () async {
    final provider = buildProvider();
    await provider.load();
    const dayType = DayType(id: 'd1', name: 'Workday', color: Colors.blue);
    await provider.addDayType(dayType);
    await provider.assignDayType(Weekday.friday, dayType.id);
    await provider.deleteDayType('d1');
    expect(provider.dayTypes, isEmpty);
    expect(provider.dayTypeForWeekday(Weekday.friday), isNull);
  });

  test('loads an empty schedule when no file exists', () async {
    final provider = buildProvider();
    await provider.load();
    expect(provider.dayTypes, isEmpty);
    expect(provider.weekMapping, isEmpty);
  });
}
