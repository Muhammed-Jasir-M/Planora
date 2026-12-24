import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/theme/theme.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/subtask_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/home/widgets/productivity_card.dart';
import 'package:planora/features/hub/hub_screen.dart';
import 'package:planora/features/insights/widgets/category_breakdown_card.dart';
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
        title: 'Review quarterly architecture RFC and finalize database migration checklist',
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

  testWidgets(
    'HubScreen renders grouped sections and all 7 tools without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: DAppTheme.lightTheme,
          home: HubScreen(
            onOpenCalendar: () {},
            onOpenNotes: () {},
            onOpenVault: () {},
            onOpenChecklists: () {},
            onOpenCategories: () {},
            onOpenFocusTimer: () {},
            onOpenSettings: () {},
          ),
        ),
      );

      expect(find.text('Workspace'), findsOneWidget);
      expect(find.text('Focus & Security'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Quick Lists'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Focus Timer'), findsOneWidget);
      expect(find.text('Secret Vault'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'DCategoryBreakdownCard sorts 100% first -> 0% last and collapses beyond 3',
    (WidgetTester tester) async {
      final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
      final categories = [
        CategoryModel(id: 'c0', name: 'ZeroCat', color: 0xFF00B2E7),
        CategoryModel(id: 'c100', name: 'FullCat', color: 0xFF4CAF50),
        CategoryModel(id: 'c50', name: 'HalfCat', color: 0xFFFF9800),
        CategoryModel(id: 'c25', name: 'QuarterCat', color: 0xFF9C27B0),
      ];
      final tasks = [
        TaskModel(
          id: 1,
          title: 'Z1',
          note: '',
          date: today,
          color: 0xFF00B2E7,
          categoryId: 'c0',
          isCompleted: false,
        ),
        TaskModel(
          id: 2,
          title: 'F1',
          note: '',
          date: today,
          color: 0xFF4CAF50,
          categoryId: 'c100',
          isCompleted: true,
        ),
        TaskModel(
          id: 3,
          title: 'H1',
          note: '',
          date: today,
          color: 0xFFFF9800,
          categoryId: 'c50',
          isCompleted: true,
        ),
        TaskModel(
          id: 4,
          title: 'H2',
          note: '',
          date: today,
          color: 0xFFFF9800,
          categoryId: 'c50',
          isCompleted: false,
        ),
        TaskModel(
          id: 5,
          title: 'Q1',
          note: '',
          date: today,
          color: 0xFF9C27B0,
          categoryId: 'c25',
          isCompleted: true,
        ),
        TaskModel(
          id: 6,
          title: 'Q2',
          note: '',
          date: today,
          color: 0xFF9C27B0,
          categoryId: 'c25',
          isCompleted: false,
        ),
        TaskModel(
          id: 7,
          title: 'Q3',
          note: '',
          date: today,
          color: 0xFF9C27B0,
          categoryId: 'c25',
          isCompleted: false,
        ),
        TaskModel(
          id: 8,
          title: 'Q4',
          note: '',
          date: today,
          color: 0xFF9C27B0,
          categoryId: 'c25',
          isCompleted: false,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: DAppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DCategoryBreakdownCard(
                categories: categories,
                tasks: tasks,
              ),
            ),
          ),
        ),
      );

      expect(find.text('FullCat'), findsOneWidget);
      expect(find.text('HalfCat'), findsOneWidget);
      expect(find.text('QuarterCat'), findsOneWidget);
      expect(find.text('ZeroCat'), findsNothing);
      expect(find.text('Show more (1)'), findsOneWidget);

      await tester.tap(find.text('Show more (1)'));
      await tester.pumpAndSettle();

      expect(find.text('ZeroCat'), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);
    },
  );
}
