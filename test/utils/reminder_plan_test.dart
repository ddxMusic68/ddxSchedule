import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/utils/reminder_plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const work = DayType(
    id: 'work',
    name: 'Workday',
    color: Colors.blue,
    timeBlocks: [
      TimeBlock(
        id: 'b1',
        name: 'Standup',
        startMinutes: 540,
        endMinutes: 570,
        color: Colors.green,
      ),
    ],
  );

  test('nextOccurrence returns today when the time is still ahead', () {
    final now = DateTime(2026, 8, 14, 6); // Friday 6am
    final next = nextOccurrence(Weekday.friday, 540, now);
    expect(next, DateTime(2026, 8, 14, 9, 0));
  });

  test('nextOccurrence rolls to next week when the time has passed', () {
    final now = DateTime(2026, 8, 14, 12); // Friday noon
    final next = nextOccurrence(Weekday.friday, 540, now);
    expect(next, DateTime(2026, 8, 21, 9, 0));
  });

  test('nextOccurrence finds an earlier weekday later in the week', () {
    final now = DateTime(2026, 8, 14, 12); // Friday noon
    final next = nextOccurrence(Weekday.sunday, 600, now);
    expect(next, DateTime(2026, 8, 16, 10, 0));
  });

  test('planReminders schedules one reminder per assigned block', () {
    final specs = planReminders(
      dayTypes: const [work],
      weekMapping: const {
        Weekday.monday: 'work',
        Weekday.friday: 'work',
        Weekday.saturday: null,
      },
      now: DateTime(2026, 8, 14, 12),
    );

    expect(specs, hasLength(2));
    expect(specs[0].title, 'Standup');
    expect(specs[0].body, contains('Workday'));
    expect(specs[0].when.weekday, Weekday.monday.index + 1);
    expect(specs[1].when.weekday, Weekday.friday.index + 1);
  });

  test('planReminders skips assignments to missing day types', () {
    final specs = planReminders(
      dayTypes: const [work],
      weekMapping: const {Weekday.monday: 'unknown'},
      now: DateTime(2026, 8, 14, 12),
    );
    expect(specs, isEmpty);
  });

  test('stableId is deterministic and distinct per weekday', () {
    expect(stableId(Weekday.monday, 'b1'), stableId(Weekday.monday, 'b1'));
    expect(
      stableId(Weekday.monday, 'b1'),
      isNot(stableId(Weekday.tuesday, 'b1')),
    );
  });
}
