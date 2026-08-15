import 'package:ddx_schedule/providers/schedule_provider.dart';
import 'package:ddx_schedule/providers/settings_provider.dart';
import 'package:ddx_schedule/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import '../helpers/fake_schedule_store.dart';
import '../helpers/fake_settings_store.dart';

void main() {
  Widget wrap({
    required ScheduleProvider schedule,
    required SettingsProvider settings,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ScheduleProvider>.value(value: schedule),
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
      ],
      child: const MaterialApp(home: SettingsScreen()),
    );
  }

  testWidgets('Clear Local Data confirms, clears, and reports success',
      (tester) async {
    final schedule = ScheduleProvider(store: FakeScheduleStore());
    await schedule.load();
    final settings = SettingsProvider(store: FakeSettingsStore());

    await tester.pumpWidget(wrap(schedule: schedule, settings: settings));

    await tester.scrollUntilVisible(
      find.text('Clear Local Data'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.ensureVisible(find.text('Clear Local Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear Local Data'));
    await tester.pumpAndSettle();

    expect(find.text('Clear local data?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Clear local data?'), findsNothing);
    expect(schedule.revision, 1);

    await tester.tap(find.text('Clear Local Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(find.text('Local data cleared'), findsOneWidget);
    expect(settings.themeMode, AppThemeMode.system);
  });

  testWidgets('Learn more about this app opens the About screen',
      (tester) async {
    final schedule = ScheduleProvider(store: FakeScheduleStore());
    await schedule.load();
    final settings = SettingsProvider(store: FakeSettingsStore());

    await tester.pumpWidget(wrap(schedule: schedule, settings: settings));

    await tester.scrollUntilVisible(
      find.text('Learn more about this app'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.ensureVisible(find.text('Learn more about this app'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn more about this app'));
    await tester.pumpAndSettle();

    expect(find.text('About'), findsOneWidget);
    expect(find.textContaining('my name is Jackson'), findsOneWidget);
    expect(
      find.text('https://ddxmusic68.github.io/ddxwebsite/'),
      findsOneWidget,
    );
  });
}
