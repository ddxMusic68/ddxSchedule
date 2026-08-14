import '../models/day_of_week.dart';
import '../models/day_type_model.dart';
import 'time_format.dart';

class ReminderSpec {
  const ReminderSpec({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
  });

  final int id;
  final String title;
  final String body;
  final DateTime when;
}

/// Computes the reminder notifications that should be scheduled for the
/// current schedule: one per time block, on every weekday that has the block's
/// day type assigned, at the block's start time.
List<ReminderSpec> planReminders({
  required List<DayType> dayTypes,
  required Map<Weekday, String?> weekMapping,
  required DateTime now,
}) {
  final specs = <ReminderSpec>[];

  for (final weekday in Weekday.values) {
    final dayTypeId = weekMapping[weekday];
    if (dayTypeId == null) continue;

    DayType? dayType;
    for (final candidate in dayTypes) {
      if (candidate.id == dayTypeId) {
        dayType = candidate;
        break;
      }
    }
    if (dayType == null) continue;

    for (final block in dayType.timeBlocks) {
      specs.add(
        ReminderSpec(
          id: stableId(weekday, block.id),
          title: block.name,
          body: '${dayType.name} · '
              '${formatMinutes(block.startMinutes)}-'
              '${formatMinutes(block.endMinutes)}',
          when: nextOccurrence(weekday, block.startMinutes, now),
        ),
      );
    }
  }

  return specs;
}

/// Returns the next [DateTime] that falls on [weekday] at [startMinutes],
/// strictly after [now]. If that time has already passed today, returns it
/// next week instead.
DateTime nextOccurrence(Weekday weekday, int startMinutes, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  var diff = (weekday.index + 1) - today.weekday;
  if (diff < 0) diff += 7;

  final hour = startMinutes ~/ 60;
  final minute = startMinutes % 60;

  var start = DateTime(
    today.year,
    today.month,
    today.day + diff,
    hour,
    minute,
  );
  if (!start.isAfter(now)) {
    start = DateTime(
      today.year,
      today.month,
      today.day + diff + 7,
      hour,
      minute,
    );
  }
  return start;
}

/// Deterministic notification id for a (weekday, block) pair so reminders can
/// be rescheduled without accumulating duplicates.
int stableId(Weekday weekday, String blockId) {
  final input = '${weekday.index}:$blockId';
  var hash = 0;
  for (final unit in input.codeUnits) {
    hash = (hash * 31 + unit) & 0x3fffffff;
  }
  return hash;
}
