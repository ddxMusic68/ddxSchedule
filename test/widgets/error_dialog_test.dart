import 'package:ddx_schedule/widgets/error_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the error as selectable text with a copy button',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: _Launcher(),
        ),
      ),
    );

    await tester.tap(find.text('Show error'));
    await tester.pumpAndSettle();

    expect(find.text('Something failed'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets('Copy button writes the error to the clipboard',
      (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map<Object?, Object?>)['text'] as String);
        }
        return null;
      },
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: _Launcher(),
        ),
      ),
    );

    await tester.tap(find.text('Show error'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();

    expect(copied, ['FormatException: bad data']);

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });
}

class _Launcher extends StatelessWidget {
  const _Launcher();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton(
        onPressed: () => showCopyableErrorDialog(
          context,
          title: 'Something failed',
          error: const FormatException('bad data'),
        ),
        child: const Text('Show error'),
      ),
    );
  }
}
