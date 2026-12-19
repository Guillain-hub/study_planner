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
  // PHASE 4: Checks validation, returned goal data, and updated statistics.
  testWidgets('Adding a valid goal updates the summary', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('6'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Goal'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter valid subject and hours.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Biology');
    await tester.enterText(find.byType(TextField).at(1), '4');
    await tester.tap(find.text('Save Goal'));
    await tester.pumpAndSettle();

    expect(find.text('10'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.text('Biology'));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}
