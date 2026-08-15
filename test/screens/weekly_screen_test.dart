import 'package:ddx_schedule/models/day_of_week.dart';
import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/providers/schedule_provider.dart';
import 'package:ddx_schedule/providers/settings_provider.dart';
import 'package:ddx_schedule/screens/weekly_screen.dart';
import 'package:ddx_schedule/services/schedule_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import '../helpers/fake_schedule_store.dart';
import '../helpers/fake_settings_store.dart';

void main() {
  ScheduleProvider buildProvider([ScheduleData? data]) {
    return ScheduleProvider(store: FakeScheduleStore(data: data));
  }

  Widget wrap(ScheduleProvider provider) {
    return ChangeNotifierProvider<ScheduleProvider>.value(
      value: provider,
      child: const MaterialApp(home: WeeklyScreen()),
    );
  }

  testWidgets('shows the week with unassigned days', (tester) async {
    final provider = buildProvider();
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    for (final day in Weekday.values) {
      expect(find.text(day.shortLabel), findsOneWidget);
    }
  });

  testWidgets('assigns a day type to a day from the picker', (tester) async {
    const dayType = DayType(id: 'd1', name: 'Restday');
    final provider = buildProvider(
      const ScheduleData(dayTypes: [dayType], weekMapping: {}),
    );
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    await tester.tap(find.text('Mon'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Assign day type'), findsOneWidget);
    await tester.tap(find.text('Restday'));
    await tester.pumpAndSettle();

    expect(provider.dayTypeForWeekday(Weekday.monday)?.id, 'd1');
  });

  testWidgets('clears an assignment by choosing None', (tester) async {
    const dayType = DayType(id: 'd1', name: 'Restday');
    final provider = buildProvider(
      const ScheduleData(
        dayTypes: [dayType],
        weekMapping: {Weekday.monday: 'd1'},
      ),
    );
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pump();

    await tester.tap(find.text('Mon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('None'));
    await tester.pumpAndSettle();

    expect(provider.dayTypeForWeekday(Weekday.monday), isNull);
  });

  testWidgets('settings icon opens the settings screen', (tester) async {
    final provider = buildProvider();
    await provider.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScheduleProvider>.value(value: provider),
          ChangeNotifierProvider<SettingsProvider>.value(
            value: SettingsProvider(store: FakeSettingsStore()),
          ),
        ],
        child: const MaterialApp(home: WeeklyScreen()),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
  });
}
