import 'dart:io';

import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/providers/schedule_provider.dart';
import 'package:ddx_schedule/services/database_service.dart';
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
    const dayType = DayType(id: 'd1', name: 'Workday');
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
    const dayType = DayType(id: 'd1', name: 'Workday');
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
    const dayType = DayType(id: 'd1', name: 'Workday');
    await provider.addDayType(dayType);
    const block = TimeBlock(
      id: 'b1',
      name: 'Work',
      startMinutes: 540,
      endMinutes: 1020,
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
    const dayType = DayType(id: 'd1', name: 'Workday');
    await provider.addDayType(dayType);
    const block = TimeBlock(
      id: 'b1',
      name: 'Work',
      startMinutes: 540,
      endMinutes: 1020,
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
    const dayType = DayType(id: 'd1', name: 'Workday');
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

  test('exportJson and importJson round-trip replaces the schedule', () async {
    final provider = buildProvider();
    await provider.load();
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      description: 'Office',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Standup',
          startMinutes: 540,
          endMinutes: 570,
        ),
      ],
    );
    await provider.addDayType(dayType);
    await provider.assignDayType(Weekday.monday, dayType.id);

    final json = provider.exportJson();

    final other = buildProvider();
    await other.load();
    await other.addDayType(const DayType(id: 'd2', name: 'Weekend'));
    await other.assignDayType(Weekday.sunday, 'd2');

    await other.importJson(json);

    expect(other.dayTypes, hasLength(1));
    expect(other.getDayTypeById('d1')!.name, 'Workday');
    expect(other.getDayTypeById('d1')!.timeBlocks.first.name, 'Standup');
    expect(other.dayTypeForWeekday(Weekday.monday)?.id, 'd1');
    expect(other.dayTypeForWeekday(Weekday.sunday), isNull);

    final reloaded = buildProvider();
    await reloaded.load();
    expect(reloaded.dayTypes, hasLength(1));
    expect(reloaded.dayTypeForWeekday(Weekday.monday)?.id, 'd1');
  });

  test('importJson throws on invalid content', () async {
    final provider = buildProvider();
    await provider.load();
    await expectLater(
      provider.importJson('not json'),
      throwsFormatException,
    );
    await expectLater(
      provider.importJson('{"week": {}}'),
      throwsFormatException,
    );
  });

  test('clearAll empties the schedule and persists', () async {
    final provider = buildProvider();
    await provider.load();
    const dayType = DayType(id: 'd1', name: 'Workday');
    await provider.addDayType(dayType);
    await provider.assignDayType(Weekday.monday, dayType.id);

    await provider.clearAll();

    expect(provider.dayTypes, isEmpty);
    expect(provider.weekMapping, isEmpty);

    final reloaded = buildProvider();
    await reloaded.load();
    expect(reloaded.dayTypes, isEmpty);
    expect(reloaded.weekMapping, isEmpty);
  });

  test('export to a real file can be imported back', () async {
    final source = buildProvider();
    await source.load();
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Standup',
          startMinutes: 540,
          endMinutes: 570,
        ),
      ],
    );
    await source.addDayType(dayType);
    await source.assignDayType(Weekday.wednesday, dayType.id);

    final backupFile = File('${tempDir.path}/backup.json');
    await backupFile.writeAsString(source.exportJson());

    final target = buildProvider();
    await target.load();
    await target.addDayType(const DayType(id: 'd2', name: 'Weekend'));
    await target.importJson(await backupFile.readAsString());

    expect(target.dayTypes, hasLength(1));
    expect(target.getDayTypeById('d1')!.timeBlocks.first.name, 'Standup');
    expect(target.dayTypeForWeekday(Weekday.wednesday)?.id, 'd1');
  });

  test('importJson reports the format problem on a non-backup file', () async {
    final provider = buildProvider();
    await provider.load();
    Object? error;
    try {
      await provider.importJson('{"themeMode": "system"}');
    } catch (e) {
      error = e;
    }
    expect(error, isA<FormatException>());
    expect('$error', contains('expected "dayTypes"'));
    expect('$error', contains('themeMode'));
  });
}
