import 'package:ddx_schedule/models/time_block_model.dart';
import 'package:ddx_schedule/widgets/day_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders time blocks positioned by time of day', (tester) async {
    const blocks = [
      TimeBlock(
        id: 'b1',
        name: 'Morning',
        startMinutes: 0,
        endMinutes: 120,
        color: Colors.blue,
      ),
      TimeBlock(
        id: 'b2',
        name: 'Evening',
        startMinutes: 1080,
        endMinutes: 1200,
        color: Colors.green,
      ),
    ];

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DayTimeline(blocks: blocks))),
    );

    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Evening'), findsOneWidget);

    final morningTop = tester.getTopLeft(find.text('Morning')).dy;
    final eveningTop = tester.getTopLeft(find.text('Evening')).dy;
    expect(eveningTop, greaterThan(morningTop));
  });

  testWidgets('shows hour labels for the full day', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DayTimeline(blocks: [], now: null)),
      ),
    );

    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('23:00'), findsOneWidget);
  });
}
