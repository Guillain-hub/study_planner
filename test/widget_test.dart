import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:study_planner/database_helper.dart';
import 'package:study_planner/main.dart';

void main() {
  late Directory testDatabaseDirectory;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    testDatabaseDirectory = await Directory.systemTemp.createTemp(
      'study_planner_test_',
    );
    await databaseFactoryFfiNoIsolate.setDatabasesPath(
      testDatabaseDirectory.path,
    );
    await DatabaseHelper.instance.database;
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
    await testDatabaseDirectory.delete(recursive: true);
  });

  testWidgets('Goals persist when completed and deleted', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('No study goals yet. Tap + to add one!'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Biology');
    await tester.enterText(find.byType(TextField).at(1), '4');
    await tester.tap(find.text('Save Goal'));
    await tester.pumpAndSettle();

    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Biology'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await DatabaseHelper.instance.close();
      await DatabaseHelper.instance.database;
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete goal'));
    await tester.pumpAndSettle();
    expect(find.text('Biology'), findsNothing);
    expect(find.text('No study goals yet. Tap + to add one!'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await DatabaseHelper.instance.close();
      await DatabaseHelper.instance.database;
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Biology'), findsNothing);
    expect(find.text('No study goals yet. Tap + to add one!'), findsOneWidget);
  });
}
