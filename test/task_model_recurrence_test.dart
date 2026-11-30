import 'package:flutter_test/flutter_test.dart';
import 'package:planora/data/models/task_model.dart';

void main() {
  group('TaskModel Recurrence Tests', () {
    test('non-recurring task matches only exact date', () {
      final task = TaskModel(
        title: 'One-off Task',
        note: 'Note',
        date: '25/12/2026',
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        color: 0xFF00B2E7,
        recurrenceType: 'none',
      );

      expect(task.isRecurring, isFalse);
      expect(task.recurrenceLabel, '');
      expect(task.matchesDate(DateTime(2026, 12, 25)), isTrue);
      expect(task.matchesDate(DateTime(2026, 12, 26)), isFalse);
    });

    test('daily recurring task matches dates on or after start date', () {
      final task = TaskModel(
        title: 'Daily Prayer',
        note: 'Prayer habit',
        date: '01/01/2026',
        startTime: '05:30 AM',
        endTime: '06:00 AM',
        color: 0xFF00B2E7,
        recurrenceType: 'daily',
      );

      expect(task.isRecurring, isTrue);
      expect(task.recurrenceLabel, 'Daily');
      expect(task.matchesDate(DateTime(2025, 12, 31)), isFalse);
      expect(task.matchesDate(DateTime(2026, 1, 1)), isTrue);
      expect(task.matchesDate(DateTime(2026, 6, 15)), isTrue);
    });

    test('weekdays recurring task matches Monday through Friday', () {
      final task = TaskModel(
        title: 'Work Routine',
        note: 'Weekdays routine',
        date: '01/01/2026',
        startTime: '09:00 AM',
        endTime: '10:00 AM',
        color: 0xFF00B2E7,
        recurrenceType: 'weekdays',
      );

      expect(task.isRecurring, isTrue);
      expect(task.recurrenceLabel, 'Weekdays');

      // 2026-06-01 is Monday (weekday 1)
      expect(task.matchesDate(DateTime(2026, 6, 1)), isTrue);
      // 2026-06-05 is Friday (weekday 5)
      expect(task.matchesDate(DateTime(2026, 6, 5)), isTrue);
      // 2026-06-06 is Saturday (weekday 6)
      expect(task.matchesDate(DateTime(2026, 6, 6)), isFalse);
      // 2026-06-07 is Sunday (weekday 7)
      expect(task.matchesDate(DateTime(2026, 6, 7)), isFalse);
    });

    test('weekends recurring task matches Saturday and Sunday', () {
      final task = TaskModel(
        title: 'Weekend Clean',
        note: 'Weekend chore',
        date: '01/01/2026',
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        color: 0xFF00B2E7,
        recurrenceType: 'weekends',
      );

      expect(task.isRecurring, isTrue);
      expect(task.recurrenceLabel, 'Weekends');

      // 2026-06-05 is Friday
      expect(task.matchesDate(DateTime(2026, 6, 5)), isFalse);
      // 2026-06-06 is Saturday
      expect(task.matchesDate(DateTime(2026, 6, 6)), isTrue);
      // 2026-06-07 is Sunday
      expect(task.matchesDate(DateTime(2026, 6, 7)), isTrue);
    });

    test('custom recurring task matches specified days of week', () {
      final task = TaskModel(
        title: 'Gym Workout',
        note: 'Mon, Wed, Fri workout',
        date: '01/01/2026',
        startTime: '06:30 AM',
        endTime: '07:30 AM',
        color: 0xFF00B2E7,
        recurrenceType: 'custom',
        recurrenceDays: '1,3,5',
      );

      expect(task.isRecurring, isTrue);
      expect(task.recurrenceLabel, 'Mon, Wed, Fri');

      // 2026-06-01 is Monday
      expect(task.matchesDate(DateTime(2026, 6, 1)), isTrue);
      // 2026-06-02 is Tuesday
      expect(task.matchesDate(DateTime(2026, 6, 2)), isFalse);
      // 2026-06-03 is Wednesday
      expect(task.matchesDate(DateTime(2026, 6, 3)), isTrue);
      // 2026-06-04 is Thursday
      expect(task.matchesDate(DateTime(2026, 6, 4)), isFalse);
      // 2026-06-05 is Friday
      expect(task.matchesDate(DateTime(2026, 6, 5)), isTrue);
    });

    test('serialization toMap and fromMap preserves recurrence fields', () {
      final original = TaskModel(
        id: 42,
        title: 'Brush Teeth',
        note: 'Morning routine',
        date: '15/03/2026',
        startTime: '07:00 AM',
        endTime: '07:15 AM',
        color: 0xFF4CAF50,
        remind: 5,
        isCompleted: false,
        categoryId: 'health_id',
        recurrenceType: 'daily',
        recurrenceDays: null,
      );

      final map = original.toMap();
      expect(map['recurrenceType'], 'daily');
      expect(map['recurrenceDays'], isNull);

      final restored = TaskModel.fromMap(map);
      expect(restored.id, 42);
      expect(restored.title, 'Brush Teeth');
      expect(restored.recurrenceType, 'daily');
      expect(restored.isRecurring, isTrue);
      expect(restored.recurrenceLabel, 'Daily');
    });
  });
}
