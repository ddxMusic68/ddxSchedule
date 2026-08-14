import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import '../models/day_of_week.dart';
import '../models/day_type_model.dart';

class WeekMenu extends StatelessWidget {
  const WeekMenu({
    super.key,
    required this.assignments,
    required this.onDayTap,
  });

  final Map<Weekday, DayType?> assignments;
  final ValueChanged<Weekday> onDayTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final day in Weekday.values)
          _DayTile(
            day: day,
            dayType: assignments[day],
            onTap: () => onDayTap(day),
          ),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.dayType,
    required this.onTap,
  });

  final Weekday day;
  final DayType? dayType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final assigned = dayType != null;
    final fill = assigned ? scheme.primaryContainer : scheme.surfaceContainerHighest;
    final foreground =
        assigned ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Text(
                  day.shortLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: foreground.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  assigned ? Icons.check_circle : Icons.block,
                  size: 18,
                  color: foreground,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    dayType?.name ?? '--',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 13, color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'WeekMenu', size: Size(360, 420))
Widget weekMenuPreview() {
  const workday = DayType(id: 'preview_work', name: 'Work');
  const restday = DayType(id: 'preview_rest', name: 'Rest');
  return WeekMenu(
    onDayTap: (_) {},
    assignments: {
      Weekday.monday: workday,
      Weekday.tuesday: workday,
      Weekday.wednesday: workday,
      Weekday.thursday: workday,
      Weekday.friday: workday,
      Weekday.saturday: restday,
      Weekday.sunday: restday,
    },
  );
}
