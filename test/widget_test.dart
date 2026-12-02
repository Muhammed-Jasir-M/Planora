import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/theme/theme.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/subtask_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/home/widgets/productivity_card.dart';
import 'package:planora/shared/widgets/task_tile.dart';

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

  testWidgets(
    'Narrow width (320px) and large font scale (1.4x) render without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
      final category = CategoryModel(
        id: '1',
        name: 'Deep Focus & Engineering',
        color: 0xFF00B2E7,
      );
      final longTask = TaskModel(
        id: 1,
        title:
            'Review quarterly architecture RFC and finalize database migration checklist',
        note: 'Long note for layout wrapping verification',
        date: today,
        startTime: '09:00 AM',
        endTime: '11:30 AM',
        color: 0xFF00B2E7,
        categoryId: '1',
        isCompleted: false,
        subtasks: const [
          SubtaskModel(title: 'Draft schema', isCompleted: true),
          SubtaskModel(title: 'Run tests', isCompleted: false),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: DAppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.4),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    DProductivityCard(tasks: [longTask], streakDays: 14),
                    DTaskTile(
                      task: longTask,
                      category: category,
                      showDate: true,
                      onTap: () {},
                      onToggle: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    },
  );
}
