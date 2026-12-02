import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/home/widgets/daily_routine_card.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';

class FakeTaskBloc implements TaskBloc {
  @override
  TaskState get state => const TaskDataLoaded(
    tasks: [],
    weeklyStats: [0, 0, 0, 0, 0, 0, 0],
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

void main() {
  late FakeTaskBloc fakeTaskBloc;

  setUp(() {
    fakeTaskBloc = FakeTaskBloc();
  });

  Widget buildWidget({
    required DateTime selectedDate,
    required List<TaskModel> tasks,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: BlocProvider<TaskBloc>.value(
          value: fakeTaskBloc,
          child: SingleChildScrollView(
            child: DailyRoutineCard(selectedDate: selectedDate, tasks: tasks),
          ),
        ),
      ),
    );
  }

  group('DailyRoutineCard Widget Tests', () {
    testWidgets('displays zero state setup prompt when app has 0 tasks', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildWidget(selectedDate: DateTime.now(), tasks: []),
      );

      expect(find.text("Set Up Today's Schedule"), findsOneWidget);
      expect(find.text('Set Up'), findsOneWidget);
    });

    testWidgets(
      'displays rest day banner when no tasks match the selected date',
      (tester) async {
        // 2026-06-07 is Sunday (weekday 7)
        final sunday = DateTime(2026, 6, 7);
        final weekdayOnlyHabit = TaskModel(
          id: 2,
          title: 'Weekday Workout',
          note: '',
          date: '01/01/2026',
          startTime: '06:30 AM',
          endTime: '07:30 AM',
          color: 0xFF4CAF50,
          recurrenceType: 'weekdays', // Mon-Fri only
        );

        await tester.pumpWidget(
          buildWidget(selectedDate: sunday, tasks: [weekdayOnlyHabit]),
        );

        expect(
          find.text('No tasks scheduled for this day • Rest day 🌿'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'hides "+ Add Activity" on past dates and shows on today/future dates',
      (tester) async {
        final pastDate = DateTime.now().subtract(const Duration(days: 2));
        final today = DateTime.now();

        await tester.pumpWidget(
          buildWidget(
            selectedDate: pastDate,
            tasks: [
              TaskModel(
                id: 99,
                title: 'Future Task',
                note: '',
                date: '01/01/2099',
                color: 0xFF00B2E7,
              ),
            ],
          ),
        );

        expect(find.text('+ Add Activity'), findsNothing);

        await tester.pumpWidget(
          buildWidget(
            selectedDate: today,
            tasks: [
              TaskModel(
                id: 99,
                title: 'Future Task',
                note: '',
                date: '01/01/2099',
                color: 0xFF00B2E7,
              ),
            ],
          ),
        );

        expect(find.text('+ Add Activity'), findsOneWidget);
      },
    );

    testWidgets('hides setup button on past dates when app has 0 tasks', (
      tester,
    ) async {
      final pastDate = DateTime.now().subtract(const Duration(days: 2));

      await tester.pumpWidget(buildWidget(selectedDate: pastDate, tasks: []));

      expect(find.text("Set Up Today's Schedule"), findsOneWidget);
      expect(find.text('Set Up'), findsNothing);
    });

    testWidgets(
      'displays matching routines & today tasks sorted chronologically with progress and checklist',
      (tester) async {
        // 2026-06-01 is Monday (weekday 1)
        final monday = DateTime(2026, 6, 1);

        final items = [
          TaskModel(
            id: 10,
            title: 'Daily Prayer',
            note: '',
            date: '01/01/2026',
            startTime: '05:30 AM',
            endTime: '06:00 AM',
            color: 0xFF00B2E7,
            isCompleted: true,
            recurrenceType: 'daily',
          ),
          TaskModel(
            id: 11,
            title: 'Brush Teeth',
            note: '',
            date: '01/01/2026',
            startTime: '07:00 AM',
            endTime: '07:15 AM',
            color: 0xFF4CAF50,
            isCompleted: false,
            recurrenceType: 'daily',
          ),
          TaskModel(
            id: 12,
            title: 'Gym Workout',
            note: '',
            date: '01/01/2026',
            startTime: '06:30 AM',
            endTime: '07:30 AM',
            color: 0xFF4CAF50,
            isCompleted: false,
            recurrenceType: 'weekdays', // Matches Monday!
          ),
          TaskModel(
            id: 13,
            title: 'Weekend Deep Clean',
            note: '',
            date: '01/01/2026',
            startTime: '10:00 AM',
            endTime: '11:00 AM',
            color: 0xFFFF9800,
            isCompleted: false,
            recurrenceType: 'weekends', // Does NOT match Monday!
          ),
          TaskModel(
            id: 14,
            title: 'Sprint Standup',
            note: '',
            date: '01/06/2026', // One-off task dated June 1, 2026!
            startTime: '10:00 AM',
            endTime: '10:30 AM',
            color: 0xFF4B68FF,
            isCompleted: false,
            recurrenceType: 'none',
          ),
        ];

        await tester.pumpWidget(
          buildWidget(selectedDate: monday, tasks: items),
        );

        // Should match 4 active items: Daily Prayer, Gym Workout, Brush Teeth, Sprint Standup
        expect(find.text('Daily Prayer'), findsOneWidget);
        expect(find.text('Gym Workout'), findsOneWidget);
        expect(find.text('Brush Teeth'), findsOneWidget);
        expect(find.text('Sprint Standup'), findsOneWidget);

        // Weekend Deep Clean should NOT appear on Monday
        expect(find.text('Weekend Deep Clean'), findsNothing);

        // Progress: 1 of 4 completed • 25%
        expect(find.text('1 of 4 completed • 25%'), findsOneWidget);
      },
    );
  });
}
