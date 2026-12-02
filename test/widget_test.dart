import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/theme/theme.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/home/widgets/productivity_card.dart';

void main() {
  testWidgets('Planora theme and Today Focus smoke test', (
    WidgetTester tester,
  ) async {
    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final sampleTasks = [
      TaskModel(
        id: 1,
        title: 'Write tests',
        note: '',
        date: today,
        color: 0xFF00B2E7,
        isCompleted: true,
      ),
      TaskModel(
        id: 2,
        title: 'Ship release',
        note: '',
        date: today,
        color: 0xFF00B2E7,
        isCompleted: false,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: DAppTheme.lightTheme,
        darkTheme: DAppTheme.darkTheme,
        home: Scaffold(
          body: DProductivityCard(tasks: sampleTasks, streakDays: 3),
        ),
      ),
    );

    expect(find.text("Today's Focus"), findsOneWidget);
    expect(find.text('3 day streak'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });
}
