import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/providers/schedule_provider.dart';
import 'package:ddx_schedule/providers/settings_provider.dart';
import 'package:ddx_schedule/services/schedule_store.dart';
import 'package:ddx_schedule/widgets/reminders_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import '../helpers/fake_reminder_scheduler.dart';
import '../helpers/fake_schedule_store.dart';
import '../helpers/fake_settings_store.dart';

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

  late SettingsProvider settings;
  late ScheduleProvider schedule;
  late FakeReminderScheduler scheduler;

  setUp(() async {
    settings = SettingsProvider(store: FakeSettingsStore());
    schedule = ScheduleProvider(
      store: FakeScheduleStore(
        data: ScheduleData(
          dayTypes: const [work],
          weekMapping: const {Weekday.monday: 'work'},
        ),
      ),
    );
    scheduler = FakeReminderScheduler();
  });

  Future<void> pumpSync(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
          ChangeNotifierProvider<ScheduleProvider>.value(value: schedule),
        ],
        child: MaterialApp(
          home: RemindersSync(
            scheduler: scheduler,
            child: const Scaffold(body: SizedBox()),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('cancels reminders when disabled and schedules when enabled',
      (tester) async {
    await settings.loadSettings();
    await schedule.load();

    await pumpSync(tester);
    expect(scheduler.initializeCount, 1);
    expect(scheduler.cancelAllCount, 1);
    expect(scheduler.rescheduleCount, 0);

    settings.setRemindersEnabled(true);
    await tester.pump();
    await tester.pump();

    expect(scheduler.rescheduleCount, 1);
    expect(scheduler.lastDayTypes, isNotEmpty);
    expect(scheduler.lastWeekMapping?[Weekday.monday], 'work');

    settings.setRemindersEnabled(false);
    await tester.pump();
    await tester.pump();

    expect(scheduler.cancelAllCount, 2);
    expect(scheduler.rescheduleCount, 1);
  });

  testWidgets('reschedules when the schedule changes while enabled',
      (tester) async {
    await settings.loadSettings();
    await schedule.load();
    settings.setRemindersEnabled(true);
    await pumpSync(tester);
    await tester.pump();

    final before = scheduler.rescheduleCount;
    expect(before, 1);

    await schedule.addTimeBlock(
      'work',
      const TimeBlock(
        id: 'b2',
        name: 'Lunch',
        startMinutes: 720,
        endMinutes: 780,
        color: Colors.orange,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(scheduler.rescheduleCount, greaterThan(before));
    expect(scheduler.lastDayTypes!.first.timeBlocks, hasLength(2));
  });

  testWidgets('does not reschedule when nothing changes', (tester) async {
    await settings.loadSettings();
    await schedule.load();
    settings.setRemindersEnabled(true);

    await pumpSync(tester);
    await tester.pump();
    final before = scheduler.rescheduleCount;
    expect(before, 1);

    await tester.pump();
    await tester.pump();

    expect(scheduler.rescheduleCount, before);
  });
}
