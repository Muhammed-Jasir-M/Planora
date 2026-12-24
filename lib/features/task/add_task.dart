import 'package:material_ui/material_ui.dart';
import 'package:planora/features/task/widgets/task_form.dart';
import 'package:planora/shared/widgets/appbar.dart';

class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({
    super.key,
    this.initialRecurrenceType,
    this.initialTitle,
    this.initialNote,
    this.initialDate,
    this.initialCategoryId,
    this.initialPriority,
  });

  final String? initialRecurrenceType;
  final String? initialTitle;
  final String? initialNote;
  final DateTime? initialDate;
  final String? initialCategoryId;
  final int? initialPriority;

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
        initialTitle: initialTitle,
        initialNote: initialNote,
        initialDate: initialDate,
        initialCategoryId: initialCategoryId,
        initialPriority: initialPriority,
      ),
    );
  }
}
