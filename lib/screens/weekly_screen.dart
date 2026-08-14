import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/day_of_week.dart';
import '../models/day_type_model.dart';
import '../providers/schedule_provider.dart';
import '../widgets/week_menu.dart';

class WeeklyScreen extends StatelessWidget {
  const WeeklyScreen({super.key});

  void _openPicker(BuildContext context, Weekday day) {
    final schedule = context.read<ScheduleProvider>();
    final currentId = schedule.weekMapping[day];

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Assign day type - ${day.label}',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              if (schedule.dayTypes.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    'No day types yet. Create one in the Edit tab.',
                    style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                        ),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      _DayTypeOption(
                        label: 'None',
                        selected: currentId == null,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          schedule.assignDayType(day, null);
                        },
                      ),
                      for (final dayType in schedule.dayTypes)
                        _DayTypeOption(
                          label: dayType.name,
                          color: dayType.color,
                          selected: currentId == dayType.id,
                          onTap: () {
                            Navigator.pop(sheetContext);
                            schedule.assignDayType(day, dayType.id);
                          },
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleProvider>();
    final assignments = <Weekday, DayType?>{
      for (final day in Weekday.values) day: schedule.dayTypeForWeekday(day),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Week')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WeekMenu(
            assignments: assignments,
            onDayTap: (day) => _openPicker(context, day),
          ),
          const SizedBox(height: 16),
          Text(
            'Tap a day to choose which day type it uses.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _DayTypeOption extends StatelessWidget {
  const _DayTypeOption({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Row(
        children: [
          if (color != null) ...[
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
