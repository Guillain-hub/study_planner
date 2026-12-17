// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/main.dart';

void main() {
  testWidgets('Phase 3 statistics update with goals',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('6'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('7'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.text('New Study Goal'));
    await tester.pump();
    expect(find.text('1'), findsWidgets);
    expect(find.text('3'), findsOneWidget);
  });
}
