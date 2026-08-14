import '../models/day_of_week.dart';
import '../models/day_type_model.dart';

class ScheduleData {
  const ScheduleData({
    required this.dayTypes,
    required this.weekMapping,
  });

  final List<DayType> dayTypes;
  final Map<Weekday, String?> weekMapping;
}

abstract class ScheduleStore {
  Future<ScheduleData> load();

  Future<void> save({
    required List<DayType> dayTypes,
    required Map<Weekday, String?> weekMapping,
  });

  Future<void> clear();
}
