import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/services/reminder_service.dart';

class FakeReminderScheduler implements ReminderScheduler {
  int initializeCount = 0;
  int cancelAllCount = 0;
  int rescheduleCount = 0;
  bool lastPermissionResult = true;
  List<DayType>? lastDayTypes;
  Map<Weekday, String?>? lastWeekMapping;

  @override
  Future<void> initialize() async {
    initializeCount++;
  }

  @override
  Future<bool> requestPermissions() async => lastPermissionResult;

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
  }

  @override
  Future<void> rescheduleSchedule({
    required List<DayType> dayTypes,
    required Map<Weekday, String?> weekMapping,
  }) async {
    rescheduleCount++;
    lastDayTypes = dayTypes;
    lastWeekMapping = weekMapping;
  }
}
