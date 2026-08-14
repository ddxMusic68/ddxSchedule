import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/services/schedule_store.dart';

class FakeScheduleStore implements ScheduleStore {
  FakeScheduleStore({ScheduleData? data})
      : _data = data ?? const ScheduleData(dayTypes: [], weekMapping: {});

  ScheduleData _data;

  ScheduleData get data => _data;

  @override
  Future<ScheduleData> load() async => _data;

  @override
  Future<void> save({
    required List<DayType> dayTypes,
    required Map<Weekday, String?> weekMapping,
  }) async {
    _data = ScheduleData(dayTypes: dayTypes, weekMapping: weekMapping);
  }

  @override
  Future<void> clear() async {
    _data = const ScheduleData(dayTypes: [], weekMapping: {});
  }
}
