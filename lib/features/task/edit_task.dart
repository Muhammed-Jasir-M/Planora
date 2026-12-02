import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/task/widgets/task_form.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:material_ui/material_ui.dart';

class EditTaskScreen extends StatelessWidget {
  // The task object to be edited, passed in from the previous screen
  final TaskModel task;

  const EditTaskScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Editorial app bar with back arrow and screen title
      appBar: tabScreenAppBar(context, title: 'Edit Task', showBackArrow: true),
      // Body contains the task form widget pre-filled with the task
      body: DTaskForm(task: task, isEditing: true),
    );
  }
}
