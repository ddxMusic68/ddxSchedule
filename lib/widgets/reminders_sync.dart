import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/settings_provider.dart';
import '../services/reminder_service.dart';

/// Watches the schedule and settings providers and keeps the platform's
/// scheduled reminders in sync: rescheduling whenever the schedule changes
/// while reminders are enabled, and cancelling everything when they are turned
/// off.
class RemindersSync extends StatefulWidget {
  const RemindersSync({
    super.key,
    required this.scheduler,
    required this.child,
  });

  final ReminderScheduler scheduler;
  final Widget child;

  @override
  State<RemindersSync> createState() => _RemindersSyncState();
}

class _RemindersSyncState extends State<RemindersSync> {
  int? _lastRevision;
  bool? _lastEnabled;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  Future<void> _sync() async {
    final schedule = context.read<ScheduleProvider>();
    final settings = context.read<SettingsProvider>();
    final enabled = settings.remindersEnabled;
    final revision = schedule.revision;

    if (_lastEnabled == enabled && _lastRevision == revision) {
      return;
    }
    _lastEnabled = enabled;
    _lastRevision = revision;

    try {
      if (!_initialized) {
        await widget.scheduler.initialize();
        _initialized = true;
      }
      if (enabled) {
        await widget.scheduler.requestPermissions();
        await widget.scheduler.rescheduleSchedule(
          dayTypes: schedule.dayTypes,
          weekMapping: schedule.weekMapping,
        );
      } else {
        await widget.scheduler.cancelAll();
      }
    } catch (error) {
      debugPrint('Reminder sync failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<ScheduleProvider>();
    context.watch<SettingsProvider>();
    return widget.child;
  }
}
