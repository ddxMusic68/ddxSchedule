import 'package:ddx_schedule/models/day_type_model.dart';
import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/providers/schedule_provider.dart';
import 'package:ddx_schedule/providers/settings_provider.dart';
import 'package:ddx_schedule/screens/edit_screen.dart';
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
      child: const MaterialApp(home: EditScreen()),
    );
  }

  testWidgets('creates a day type from the form', (tester) async {
    final provider = buildProvider();
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Day Type'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Weekend');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Weekend'), findsOneWidget);
    expect(provider.dayTypes, hasLength(1));
    expect(provider.dayTypes.first.name, 'Weekend');
  });

  testWidgets('keeps a multiline day type description', (tester) async {
    final provider = buildProvider();
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Day Type'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Weekend');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Relax.\nNo meetings.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Relax.\nNo meetings.'), findsOneWidget);
    expect(provider.dayTypes.first.description, 'Relax.\nNo meetings.');
  });

  testWidgets('shows a multiline time block description in the list',
      (tester) async {
    const dayType = DayType(id: 'd1', name: 'Workday');
    final provider = buildProvider(
      const ScheduleData(dayTypes: [dayType], weekMapping: {}),
    );
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Time Blocks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Focus');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Deep work.\nNo distractions.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('9:00 AM - 5:00 PM - Deep work.\nNo distractions.'),
      findsOneWidget,
    );
    expect(
      provider.getDayTypeById('d1')!.timeBlocks.first.description,
      'Deep work.\nNo distractions.',
    );
  });

  testWidgets('adds a time block to an existing day type', (tester) async {
    const dayType = DayType(id: 'd1', name: 'Workday');
    final provider = buildProvider(
      const ScheduleData(dayTypes: [dayType], weekMapping: {}),
    );
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Time Blocks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Focus');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Focus'), findsOneWidget);
    expect(provider.getDayTypeById('d1')!.timeBlocks, hasLength(1));
    expect(provider.getDayTypeById('d1')!.timeBlocks.first.name, 'Focus');
  });

  testWidgets('rejects a time block that overlaps an existing one', (tester) async {
    const dayType = DayType(
      id: 'd1',
      name: 'Workday',
      timeBlocks: [
        TimeBlock(
          id: 'b1',
          name: 'Existing',
          startMinutes: 480,
          endMinutes: 600,
        ),
      ],
    );
    final provider = buildProvider(
      const ScheduleData(dayTypes: [dayType], weekMapping: {}),
    );
    await provider.load();

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Time Blocks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Overlap');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('must not overlap'), findsOneWidget);
    expect(provider.getDayTypeById('d1')!.timeBlocks, hasLength(1));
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
        child: const MaterialApp(home: EditScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
  });
}
