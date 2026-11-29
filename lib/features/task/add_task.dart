import 'package:planora/features/task/widgets/task_form.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:flutter/material.dart';

class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Editorial app bar with back arrow and screen title
      appBar: tabScreenAppBar(context, title: 'New Task', showBackArrow: true),
      // Body contains the task form widget with isEditing false (creating a task)
      body: const DTaskForm(isEditing: false),
    );
  }
}
