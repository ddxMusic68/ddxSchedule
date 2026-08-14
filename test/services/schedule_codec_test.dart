import 'dart:convert';

import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/services/schedule_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

  test('round-trips day types and week mapping', () {
    final json = scheduleToJson(
      dayTypes: const [dayType],
      weekMapping: const {
        Weekday.monday: 'd1',
        Weekday.friday: 'd1',
        Weekday.saturday: null,
      },
    );

    expect(json['version'], 1);

    final decoded = scheduleFromJson(
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
    );

    expect(decoded.dayTypes, hasLength(1));
    expect(decoded.dayTypes.first.id, 'd1');
    expect(decoded.dayTypes.first.timeBlocks.first.name, 'Standup');
    expect(decoded.weekMapping[Weekday.monday], 'd1');
    expect(decoded.weekMapping[Weekday.friday], 'd1');
    expect(decoded.weekMapping[Weekday.saturday], isNull);
    expect(decoded.weekMapping[Weekday.tuesday], isNull);
  });

  test('round-trips an empty schedule', () {
    final json = scheduleToJson(
      dayTypes: const [],
      weekMapping: const {},
    );
    final decoded = scheduleFromJson(
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
    );
    expect(decoded.dayTypes, isEmpty);
    expect(decoded.weekMapping, hasLength(Weekday.values.length));
    expect(decoded.weekMapping.values.every((value) => value == null), isTrue);
  });

  test('ignores unknown keys and tolerates an empty week object', () {
    final decoded = scheduleFromJson(const {
      'version': 1,
      'dayTypes': <dynamic>[],
      'week': <String, dynamic>{},
      'futureKey': 'whatever',
    });
    expect(decoded.dayTypes, isEmpty);
    expect(decoded.weekMapping.values.every((value) => value == null), isTrue);
  });

  test('throws FormatException on malformed input', () {
    expect(
      () => scheduleFromJson(const {}),
      throwsFormatException,
    );
    expect(
      () => scheduleFromJson(const {'dayTypes': 'nope'}),
      throwsFormatException,
    );
    expect(
      () => scheduleFromJson(const {'dayTypes': <dynamic>[], 'week': 'nope'}),
      throwsFormatException,
    );
  });
}
