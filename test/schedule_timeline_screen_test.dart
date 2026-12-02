import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/data/repositories/task_repository.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/home/schedule_timeline_screen.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';

class FakeTaskRepo extends TaskRepository {
  FakeTaskRepo(super.dbHelper);

  @override
  Future<List<TaskModel>> getAllTasks({String? forDate}) async {
    return [
      TaskModel(
        id: 101,
        title: 'Morning Yoga',
        note: '',
        date: '01/01/2026',
        startTime: '06:00 AM',
        endTime: '06:30 AM',
        color: 0xFF4CAF50,
        isCompleted: true,
        recurrenceType: 'daily',
      ),
    ];
  }
}

class FakeTaskBloc implements TaskBloc {
  FakeTaskBloc(this._repo);
  final TaskRepository _repo;

  static final _defaultTasks = [
    TaskModel(
      id: 101,
      title: 'Morning Yoga',
      note: '',
      date: '01/01/2026',
      startTime: '06:00 AM',
      endTime: '06:30 AM',
      color: 0xFF4CAF50,
      isCompleted: true,
      recurrenceType: 'daily',
    ),
  ];

  @override
  TaskRepository get taskRepo => _repo;

  @override
  TaskState get state => TaskDataLoaded(
    tasks: _defaultTasks,
    weeklyStats: const [0, 0, 0, 0, 0, 0, 0],
    streakDays: 1,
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
  Widget buildWidget() {
    final fakeRepo = FakeTaskRepo(DBHelper.instance);
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<TaskBloc>.value(value: FakeTaskBloc(fakeRepo)),
          BlocProvider<CategoryBloc>.value(value: FakeCategoryBloc()),
        ],
        child: const ScheduleTimelineScreen(),
      ),
    );
  }

  group('ScheduleTimelineScreen Widget Tests', () {
    testWidgets('renders Schedule Timeline screen with appbar and timeline', (
      tester,
    ) async {
      await tester.pumpWidget(buildWidget());
      await tester.pumpAndSettle();

      expect(find.text('Schedule Timeline'), findsOneWidget);
      expect(find.text("Today's Schedule"), findsOneWidget);
      expect(find.text('Morning Yoga'), findsOneWidget);
    });
  });
}
