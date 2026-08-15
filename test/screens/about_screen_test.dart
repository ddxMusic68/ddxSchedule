import 'package:ddx_schedule/screens/about_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpAbout(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the app name and a description', (tester) async {
    await pumpAbout(tester);

    expect(find.text('ddx Schedule'), findsOneWidget);
    expect(find.text('About this app'), findsOneWidget);
    expect(find.textContaining('my name is Jackson'), findsOneWidget);
  });

  testWidgets('shows the website link', (tester) async {
    await pumpAbout(tester);

    expect(find.text('Website'), findsOneWidget);
    expect(
      find.text('https://ddxmusic68.github.io/ddxwebsite/'),
      findsOneWidget,
    );
  });
}
