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

  Widget wrap(ScheduleProvider provider, {DateTime Function()? clock}) {
    return ChangeNotifierProvider<ScheduleProvider>.value(
      value: provider,
      child: MaterialApp(home: HomeScreen(clock: clock ?? DateTime.now)),
    );
  }

  testWidgets('shows the assigned day type and its time blocks', (tester) async {
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Standup',
          startMinutes: 540,
          endMinutes: 570,
        ),
      ],
    );
    final selected = DateTime(2026, 8, 14, 12);
    final provider = buildProvider(ScheduleData(
      dayTypes: const [dayType],
      weekMapping: {
        Weekday.fromDateTime(selected): 'd1',
      },
    ));
    await provider.load();

    await tester.pumpWidget(wrap(provider, clock: () => selected));
    await tester.pump();

    expect(find.text('Workday'), findsOneWidget);
    expect(find.byKey(const ValueKey('time-block-b1')), findsOneWidget);
  });

  testWidgets('shows the current time block in the header', (tester) async {
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Standup',
          description: 'Team sync',
          startMinutes: 540,
          endMinutes: 570,
        ),
      ],
    );
    final selected = DateTime(2026, 8, 14, 9, 15);
    final provider = buildProvider(ScheduleData(
      dayTypes: const [dayType],
      weekMapping: {
        Weekday.fromDateTime(selected): 'd1',
      },
    ));
    await provider.load();

    await tester.pumpWidget(wrap(provider, clock: () => selected));
    await tester.pump();

    final header = find.byKey(const ValueKey('current-block-header'));
    expect(
      find.descendant(of: header, matching: find.text('current: Standup, 9:00 AM-9:30 AM')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: header, matching: find.text('Team sync')),
      findsOneWidget,
    );
  });

  testWidgets('header shows a multiline description without truncation',
      (tester) async {
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Standup',
          description: 'Team sync\nDaily roundup',
          startMinutes: 540,
          endMinutes: 570,
        ),
      ],
    );
    final selected = DateTime(2026, 8, 14, 9, 15);
    final provider = buildProvider(ScheduleData(
      dayTypes: const [dayType],
      weekMapping: {
        Weekday.fromDateTime(selected): 'd1',
      },
    ));
    await provider.load();

    await tester.pumpWidget(wrap(provider, clock: () => selected));
    await tester.pump();

    final header = find.byKey(const ValueKey('current-block-header'));
    final description = tester.widget<Text>(
      find.descendant(of: header, matching: find.text('Team sync\nDaily roundup')),
    );
    expect(description.maxLines, isNull);
    expect(description.overflow, isNull);
  });

  testWidgets('shows a hint when no day type is assigned', (tester) async {
    final provider = buildProvider();
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    expect(find.textContaining('No day type assigned'), findsOneWidget);
  });

  testWidgets('tapping a time block opens a dialog with its details',
      (tester) async {
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Standup',
          description: 'Team sync',
          startMinutes: 540,
          endMinutes: 570,
        ),
      ],
    );
    final selected = DateTime(2026, 8, 14, 12);
    final provider = buildProvider(ScheduleData(
      dayTypes: const [dayType],
      weekMapping: {
        Weekday.fromDateTime(selected): 'd1',
      },
    ));
    await provider.load();

    await tester.pumpWidget(wrap(provider, clock: () => selected));
    await tester.pump();

    expect(find.text('Team sync'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('time-block-b1')));
    await tester.pumpAndSettle();

    expect(find.text('Standup'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);
    expect(find.text('Team sync'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Team sync'), findsNothing);
    expect(find.text('30 min'), findsNothing);
  });

  testWidgets('tapping Edit in block dialog opens the edit form',
      (tester) async {
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Standup',
          description: 'Team sync',
          startMinutes: 540,
          endMinutes: 570,
        ),
      ],
    );
    final selected = DateTime(2026, 8, 14, 12);
    final provider = buildProvider(ScheduleData(
      dayTypes: const [dayType],
      weekMapping: {
        Weekday.fromDateTime(selected): 'd1',
      },
    ));
    await provider.load();

    await tester.pumpWidget(wrap(provider, clock: () => selected));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('time-block-b1')));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Time Block'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('shows a hint when the day type has no time blocks', (tester) async {
    const dayType = DayType(id: 'd1', name: 'Workday');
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
