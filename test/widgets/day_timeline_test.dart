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
      ),
      TimeBlock(
        id: 'b2',
        name: 'Evening',
        startMinutes: 1080,
        endMinutes: 1200,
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

  testWidgets('shows block times in AM/PM', (tester) async {
    const blocks = [
      TimeBlock(
        id: 'b1',
        name: 'Morning',
        startMinutes: 0,
        endMinutes: 120,
      ),
      TimeBlock(
        id: 'b2',
        name: 'Evening',
        startMinutes: 1080,
        endMinutes: 1200,
      ),
    ];

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DayTimeline(blocks: blocks))),
    );

    expect(find.text('12:00 AM-2:00 AM'), findsOneWidget);
    expect(find.text('6:00 PM-8:00 PM'), findsOneWidget);
  });

  testWidgets('shows AM/PM labels for every other hour', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DayTimeline(blocks: [], now: null)),
      ),
    );

    expect(find.text('12am'), findsNWidgets(2));
    expect(find.text('2am'), findsOneWidget);
    expect(find.text('12pm'), findsOneWidget);
    expect(find.text('10pm'), findsOneWidget);
    expect(find.text('00:00'), findsNothing);
  });

  testWidgets('fits the full day without overflow at phone height',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 480,
            child: const DayTimeline(blocks: [], now: null),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('12am'), findsNWidgets(2));
    expect(find.text('12pm'), findsOneWidget);
    expect(find.text('10pm'), findsOneWidget);
  });

  testWidgets('renders tiny blocks without text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 480,
            child: const DayTimeline(
              blocks: [
                TimeBlock(
                  id: 'tiny',
                  name: 'Short',
                  startMinutes: 0,
                  endMinutes: 15,
                ),
              ],
              now: null,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Short'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shrinks text to fit short blocks', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 480,
            child: const DayTimeline(
              blocks: [
                TimeBlock(
                  id: 'b1',
                  name: 'Focus',
                  startMinutes: 0,
                  endMinutes: 30,
                ),
              ],
              now: null,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('12:00 AM-12:30 AM'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a block reports it via onBlockTap', (tester) async {
    const blocks = [
      TimeBlock(
        id: 'b1',
        name: 'Standup',
        startMinutes: 540,
        endMinutes: 600,
      ),
    ];
    TimeBlock? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 480,
            child: DayTimeline(
              blocks: blocks,
              now: null,
              selectedBlockId: 'b1',
              onBlockTap: (block) => tapped = block,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('time-block-b1')));
    expect(tapped?.id, 'b1');
  });

  testWidgets('zoom controls reveal text on short blocks and Fit restores',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 480,
            child: const DayTimeline(
              blocks: [
                TimeBlock(
                  id: 'b1',
                  name: 'Focus',
                  startMinutes: 540,
                  endMinutes: 555,
                ),
              ],
              now: null,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Focus'), findsNothing);

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();

    expect(find.text('Focus'), findsOneWidget);

    await tester.tap(find.byTooltip('Fit'));
    await tester.pump();

    expect(find.text('Focus'), findsNothing);
  });
}
