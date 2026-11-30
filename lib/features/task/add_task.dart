import 'package:flutter/material.dart';
import 'package:planora/features/task/widgets/task_form.dart';
import 'package:planora/shared/widgets/appbar.dart';

class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key, this.initialRecurrenceType});

  final String? initialRecurrenceType;

  @override
  Widget build(BuildContext context) {
    final isRoutine =
        initialRecurrenceType != null && initialRecurrenceType != 'none';

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: isRoutine ? 'New Routine Activity' : 'New Task',
        showBackArrow: true,
      ),
      body: DTaskForm(
        isEditing: false,
        initialRecurrenceType: initialRecurrenceType,
      ),
    );
  }
}
