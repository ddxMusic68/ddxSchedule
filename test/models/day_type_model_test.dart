import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DayType', () {
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      description: '9 to 5',
      color: Colors.blue,
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Work',
          startMinutes: 540,
          endMinutes: 1020,
          color: Colors.green,
        ),
      ],
    );

    test('serializes to and from JSON including time blocks', () {
      final decoded = DayType.fromJson(dayType.toJson());
      expect(decoded.id, 'd1');
      expect(decoded.name, 'Workday');
      expect(decoded.description, '9 to 5');
      expect(decoded.color.toARGB32(), const Color(0xFF2196F3).toARGB32());
      expect(decoded.timeBlocks, hasLength(1));
      expect(decoded.timeBlocks.first.name, 'Work');
      expect(decoded.timeBlocks.first.startMinutes, 540);
    });

    test('serializes a missing description as empty', () {
      final json = dayType.toJson()..remove('description');
      expect(DayType.fromJson(json).description, '');
    });

    test('detects overlapping time blocks', () {
      const overlapping = DayType(
        id: 'd2',
        name: 'Bad',
        color: Colors.red,
        timeBlocks: [
          TimeBlock(
            id: 'a',
            name: 'a',
            startMinutes: 0,
            endMinutes: 100,
            color: Colors.green,
          ),
          TimeBlock(
            id: 'b',
            name: 'b',
            startMinutes: 90,
            endMinutes: 200,
            color: Colors.blue,
          ),
        ],
      );
      expect(overlapping.hasOverlappingBlocks(), isTrue);
    });

    test('returns false when blocks do not overlap', () {
      expect(dayType.hasOverlappingBlocks(), isFalse);
    });

    test('copyWith preserves time blocks', () {
      final copy = dayType.copyWith(name: 'Restday');
      expect(copy.name, 'Restday');
      expect(copy.timeBlocks, hasLength(1));
    });
  });
}
