import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/home/widgets/overdue_task_list.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';

class FakeTaskBloc implements TaskBloc {
  FakeTaskBloc(this._tasks);
  final List<TaskModel> _tasks;

  @override
  TaskState get state => TaskDataLoaded(
    tasks: _tasks,
    weeklyStats: const [0, 0, 0, 0, 0, 0, 0],
    streakDays: 0,
  );

  @override
  Stream<TaskState> get stream => const Stream.empty();

  @override
  bool get isClosed => false;

  @override
  void add(TaskEvent event) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCategoryBloc implements CategoryBloc {
  @override
  CategoryState get state => const CategoryLoaded([]);

  @override
  Stream<CategoryState> get stream => const Stream.empty();

  @override
  bool get isClosed => false;

  @override
  void add(CategoryEvent event) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Widget buildWidget(List<TaskModel> tasks) {
    return MaterialApp(
      home: Scaffold(
        body: MultiBlocProvider(
          providers: [
            BlocProvider<TaskBloc>.value(value: FakeTaskBloc(tasks)),
            BlocProvider<CategoryBloc>.value(value: FakeCategoryBloc()),
          ],
          child: const SingleChildScrollView(child: DOverdueTaskList()),
        ),
      ),
    );
  }

  group('DOverdueTaskList Widget Tests', () {
    testWidgets('renders SizedBox.shrink when there are no overdue tasks', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWidget([
          TaskModel(
            id: 1,
            title: 'Future Task',
            note: '',
            date: '31/12/2099',
            color: 0xFF00B2E7,
          ),
        ]),
      );

      expect(find.textContaining('Overdue'), findsNothing);
      expect(find.byType(DOverdueTaskList), findsOneWidget);
    });

    testWidgets('renders overdue tasks when past one-off tasks exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWidget([
          TaskModel(
            id: 2,
            title: 'Old Past Task',
            note: '',
            date: '01/01/2020',
            color: 0xFF00B2E7,
            isCompleted: false,
            recurrenceType: 'none',
          ),
        ]),
      );

      expect(find.text('Overdue (1)'), findsOneWidget);
      expect(find.text('Old Past Task'), findsOneWidget);
    });

    testWidgets('ignores recurring habits even if start date is in past', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWidget([
          TaskModel(
            id: 3,
            title: 'Daily Prayer',
            note: '',
            date: '01/01/2020',
            color: 0xFF00B2E7,
            isCompleted: false,
            recurrenceType: 'daily',
          ),
        ]),
      );

      // Recurring habits do not show up in Overdue section
      expect(find.textContaining('Overdue'), findsNothing);
      expect(find.text('Daily Prayer'), findsNothing);
    });
  });
}
