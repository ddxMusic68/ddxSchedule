import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TimeBlock', () {
    const block = TimeBlock(
      id: 'b1',
      name: 'Work',
      description: 'Focus',
      startMinutes: 540,
      endMinutes: 1020,
    );

    test('serializes to and from JSON', () {
      final decoded = TimeBlock.fromJson(block.toJson());
      expect(decoded.id, 'b1');
      expect(decoded.name, 'Work');
      expect(decoded.description, 'Focus');
      expect(decoded.startMinutes, 540);
      expect(decoded.endMinutes, 1020);
    });

    test('serializes a missing description as empty', () {
      final json = block.toJson()..remove('description');
      expect(TimeBlock.fromJson(json).description, '');
    });

    test('computes duration', () {
      expect(block.durationMinutes, 480);
    });

    test('detects overlaps', () {
      const a = TimeBlock(
        id: 'a',
        name: 'a',
        startMinutes: 0,
        endMinutes: 60,
      );
      const b = TimeBlock(
        id: 'b',
        name: 'b',
        startMinutes: 30,
        endMinutes: 90,
      );
      const c = TimeBlock(
        id: 'c',
        name: 'c',
        startMinutes: 60,
        endMinutes: 120,
      );
      expect(a.overlapsWith(b), isTrue);
      expect(a.overlapsWith(c), isFalse);
    });

    test('copyWith replaces only given fields', () {
      final copy = block.copyWith(name: 'Sleep', startMinutes: 120);
      expect(copy.name, 'Sleep');
      expect(copy.startMinutes, 120);
      expect(copy.id, 'b1');
      expect(copy.endMinutes, 1020);
    });
  });
}
