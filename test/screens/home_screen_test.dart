import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/providers/schedule_provider.dart';
import 'package:ddx_schedule/screens/home_screen.dart';
import 'package:ddx_schedule/services/schedule_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import '../helpers/fake_schedule_store.dart';

void main() {
  ScheduleProvider buildProvider([ScheduleData? data]) {
    return ScheduleProvider(store: FakeScheduleStore(data: data));
  }

  Widget wrap(ScheduleProvider provider) {
    return ChangeNotifierProvider<ScheduleProvider>.value(
      value: provider,
      child: const MaterialApp(home: HomeScreen()),
    );
  }

  testWidgets('shows the assigned day type and its time blocks', (tester) async {
    const dayType = DayType(
      id: 'd1',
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
    final provider = buildProvider(ScheduleData(
      dayTypes: const [dayType],
      weekMapping: {
        Weekday.fromDateTime(DateTime.now()): 'd1',
      },
    ));
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    expect(find.text('Workday'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == Colors.green,
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows a hint when no day type is assigned', (tester) async {
    final provider = buildProvider();
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    expect(find.textContaining('No day type assigned'), findsOneWidget);
  });

  testWidgets('shows a hint when the day type has no time blocks', (tester) async {
    const dayType = DayType(id: 'd1', name: 'Workday', color: Colors.blue);
    final provider = buildProvider(ScheduleData(
      dayTypes: const [dayType],
      weekMapping: {
        Weekday.fromDateTime(DateTime.now()): 'd1',
      },
    ));
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    expect(find.textContaining('no time blocks yet'), findsOneWidget);
  });
}
