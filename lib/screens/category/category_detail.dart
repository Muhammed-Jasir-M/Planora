import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/models/category_model.dart';
import 'package:dedo/screens/home/widgets/task_bottom_sheet.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/appbar.dart';
import 'package:dedo/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class CategoryDetailScreen extends StatelessWidget {
  final CategoryModel category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar(
        showBackArrow: true,
        title: Text(
          '${category.name} Tasks',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TaskLoaded) {
            final tasks = state.tasks;

            final filteredTasks =
                tasks.where((task) => task.categoryId == category.id).toList();

            if (filteredTasks.isEmpty) {
              return const Center(child: Text("No tasks in this category"));
            }

            return Padding(
              padding: const EdgeInsets.all(DSizes.md),
              child: ListView.builder(
                itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = filteredTasks[index];

                  return AnimationConfiguration.staggeredList(
                    position: index,
                    child: SlideAnimation(
                      child: FadeInAnimation(
                        child: GestureDetector(
                          onTap: () {
                            taskOptionsBottomSheet(context, task);
                          },
                          child: DTaskTile(
                            title: task.title,
                            note: task.note,
                            startTime: task.startTime,
                            endTime: task.endTime,
                            date: task.date,
                            repeat: task.repeat,
                            remind: task.remind,
                            colorIndex: task.colorIndex,
                            isCompleted: task.isCompleted,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          } else {
            return const Center(child: Text('No Tasks found'));
          }
        },
      ),
    );
  }
}
