import 'package:dedo/core/constants/category_colors.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/category.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/shared/widgets/button.dart';
import 'package:dedo/shared/widgets/color_picker_modal.dart';
import 'package:dedo/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

/// Redesigned editorial task form matching Finora's clean form layouts.
class DTaskForm extends StatefulWidget {
  const DTaskForm({super.key, this.task, required this.isEditing});

  final TaskModel? task;
  final bool isEditing;

  @override
  State<DTaskForm> createState() => _DTaskFormState();
}

class _DTaskFormState extends State<DTaskForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  CategoryModel? _selectedCategory;
  late DateTime _taskDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  int _selectedRemind = 5;
  late Color _selectedColor;

  final List<int> _remindOptions = [0, 5, 10, 15, 30, 60];

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(LoadCategories());

    if (widget.isEditing && widget.task != null) {
      final task = widget.task!;
      _titleController.text = task.title;
      _noteController.text = task.note;
      _selectedRemind = task.remind;
      _selectedColor = Color(task.color);

      // Parse date
      try {
        final parts = task.date.split('/');
        _taskDate = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      } catch (_) {
        _taskDate = DateTime.now();
      }

      // Parse times
      try {
        final parsedStart = DateFormat('hh:mm a').parse(task.startTime);
        _startTime = TimeOfDay(
          hour: parsedStart.hour,
          minute: parsedStart.minute,
        );
      } catch (_) {
        _startTime = TimeOfDay.now();
      }

      try {
        final parsedEnd = DateFormat('hh:mm a').parse(task.endTime);
        _endTime = TimeOfDay(hour: parsedEnd.hour, minute: parsedEnd.minute);
      } catch (_) {
        _endTime = TimeOfDay(
          hour: (_startTime.hour + 1) % 24,
          minute: _startTime.minute,
        );
      }

      // Match category
      final catState = context.read<CategoryBloc>().state;
      if (catState is CategoryLoaded) {
        _selectedCategory = catState.categories
            .cast<CategoryModel?>()
            .firstWhere((c) => c?.id == task.categoryId, orElse: () => null);
      }
    } else {
      _taskDate = DateTime.now();
      _startTime = TimeOfDay.now();
      _endTime = TimeOfDay(
        hour: (_startTime.hour + 1) % 24,
        minute: _startTime.minute,
      );
      _selectedColor = DColors.primary;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);
  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _taskDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _taskDate = picked);
    }
  }

  Future<void> _pickTime(BuildContext context, bool isStart) async {
    final initial = isStart ? _startTime : _endTime;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _validateAndSubmit() {
    final title = _titleController.text.trim();
    final note = _noteController.text.trim();

    if (title.isEmpty) {
      DHelperFunctions.showSnackBar(
        title: 'Error',
        message: 'Task title is required.',
        icon: Icons.error,
        bgColor: DColors.terracotta,
        context: context,
      );
      return;
    }

    if (_selectedCategory == null) {
      DHelperFunctions.showSnackBar(
        title: 'Error',
        message: 'Please choose a category.',
        icon: Icons.error,
        bgColor: DColors.terracotta,
        context: context,
      );
      return;
    }

    final task = TaskModel(
      id: widget.isEditing ? widget.task?.id : null,
      title: title,
      note: note,
      date: _formatDate(_taskDate),
      startTime: _formatTimeOfDay(_startTime),
      endTime: _formatTimeOfDay(_endTime),
      remind: _selectedRemind,
      color: _selectedColor.toARGB32(),
      categoryId: _selectedCategory!.id,
      isCompleted:
          widget.isEditing ? (widget.task?.isCompleted ?? false) : false,
      createdAt:
          widget.isEditing
              ? widget.task?.createdAt
              : DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
      completedAt: widget.isEditing ? widget.task?.completedAt : null,
    );

    if (widget.isEditing) {
      context.read<TaskBloc>().add(UpdateTask(task));
    } else {
      context.read<TaskBloc>().add(AddTask(task));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskSuccess) {
          Navigator.pop(context);
        }
        if (state is TaskError) {
          DHelperFunctions.showSnackBar(
            title: 'Error',
            message: state.message,
            icon: Icons.error,
            context: context,
            bgColor: DColors.terracotta,
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DSizes.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                widget.isEditing ? 'Edit Task' : 'New Task',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.isEditing
                    ? 'Update scheduling, priority, or category.'
                    : 'Organize your day with precision.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      isDark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                ),
              ),
              const SizedBox(height: DSizes.lg),

              // Title Input
              DTextFormField(
                title: 'Title',
                hintText: 'What needs to be accomplished?',
                prefixIcon: Icons.title_rounded,
                controller: _titleController,
              ),
              const SizedBox(height: DSizes.md),

              // Note Input
              DTextFormField(
                title: 'Note / Details',
                hintText: 'Add context, subtasks, or description...',
                prefixIcon: Icons.notes_rounded,
                controller: _noteController,
                maxlines: 3,
              ),
              const SizedBox(height: DSizes.md),

              // Category Picker Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Category',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton.icon(
                    onPressed:
                        () => DHelperFunctions.navigateToScreen(
                          context,
                          const CategoryScreen(),
                        ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Manage'),
                    style: TextButton.styleFrom(
                      foregroundColor: DColors.primary,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DSizes.xs),
              BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, state) {
                  List<CategoryModel> categories = [];
                  if (state is CategoryLoaded) {
                    categories = state.categories;
                  } else if (state is CategorySuccess) {
                    categories = state.categories;
                  }

                  if (categories.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(DSizes.md),
                      decoration: BoxDecoration(
                        color: isDark ? DColors.cardDark : DColors.cardLight,
                        borderRadius: BorderRadius.circular(DSizes.cardRadius),
                        border: Border.all(
                          color:
                              isDark ? DColors.darkBorder : DColors.lightBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, size: 18),
                          const SizedBox(width: DSizes.sm),
                          const Expanded(
                            child: Text('No categories created yet.'),
                          ),
                          TextButton(
                            onPressed:
                                () => DHelperFunctions.navigateToScreen(
                                  context,
                                  const CategoryScreen(),
                                ),
                            child: const Text('Create Category'),
                          ),
                        ],
                      ),
                    );
                  }

                  // Default select first if none chosen
                  _selectedCategory ??= categories.first;

                  return SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final isSelected = _selectedCategory?.id == cat.id;
                        final catColor = Color(cat.color);
                        final iconIndex = cat.iconIndex.clamp(
                          0,
                          CategoryScreen.categoryIcons.length - 1,
                        );

                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() {
                              _selectedCategory = cat;
                              _selectedColor = catColor;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? catColor.withValues(
                                        alpha: isDark ? 0.25 : 0.15,
                                      )
                                      : (isDark
                                          ? DColors.cardDark
                                          : DColors.cardLight),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? catColor
                                        : (isDark
                                            ? DColors.darkBorder
                                            : DColors.lightBorder),
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CategoryScreen.categoryIcons[iconIndex],
                                  size: 15,
                                  color: catColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight:
                                        isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                    color:
                                        isSelected
                                            ? (isDark
                                                ? Colors.white
                                                : Colors.black)
                                            : (isDark
                                                ? DColors.darkInkSecondary
                                                : DColors.lightInkSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: DSizes.lg),

              // Date & Time Grouped Card
              Container(
                padding: const EdgeInsets.all(DSizes.md),
                decoration: BoxDecoration(
                  color: isDark ? DColors.cardDark : DColors.cardLight,
                  borderRadius: BorderRadius.circular(DSizes.cardRadius),
                  border: Border.all(
                    color: isDark ? DColors.darkBorder : DColors.lightBorder,
                    width: 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Schedule & Timeline',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: DSizes.md),

                    // Date Row
                    Row(
                      children: [
                        const Icon(
                          FontAwesomeIcons.calendarDay,
                          size: 16,
                          color: DColors.primary,
                        ),
                        const SizedBox(width: DSizes.sm),
                        Text(
                          'Date:',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () => _pickDate(context),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? DColors.darkSurfaceSubtle
                                      : DColors.lightSurfaceSubtle,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    isDark
                                        ? DColors.darkBorder
                                        : DColors.lightBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  _formatDate(_taskDate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_drop_down, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: DSizes.lg),

                    // Time Row
                    Row(
                      children: [
                        const Icon(
                          FontAwesomeIcons.clock,
                          size: 16,
                          color: DColors.secondary,
                        ),
                        const SizedBox(width: DSizes.sm),
                        Text(
                          'Time Window:',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () => _pickTime(context, true),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? DColors.darkSurfaceSubtle
                                      : DColors.lightSurfaceSubtle,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    isDark
                                        ? DColors.darkBorder
                                        : DColors.lightBorder,
                              ),
                            ),
                            child: Text(
                              _formatTimeOfDay(_startTime),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text('–'),
                        ),
                        InkWell(
                          onTap: () => _pickTime(context, false),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? DColors.darkSurfaceSubtle
                                      : DColors.lightSurfaceSubtle,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    isDark
                                        ? DColors.darkBorder
                                        : DColors.lightBorder,
                              ),
                            ),
                            child: Text(
                              _formatTimeOfDay(_endTime),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: DSizes.lg),

                    // Reminder Row
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_outlined,
                          size: 18,
                          color: DColors.warmAmber,
                        ),
                        const SizedBox(width: DSizes.sm),
                        Text(
                          'Notification Alert:',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        DropdownButton<int>(
                          value: _selectedRemind,
                          underline: const SizedBox.shrink(),
                          borderRadius: BorderRadius.circular(10),
                          items:
                              _remindOptions.map((minutes) {
                                return DropdownMenuItem<int>(
                                  value: minutes,
                                  child: Text(
                                    minutes == 0
                                        ? 'None'
                                        : '$minutes min before',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                );
                              }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedRemind = val);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DSizes.lg),

              // Color Palette Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Color Accent',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final chosen = await DColorPickerModal.show(
                        context: context,
                        initialColor: _selectedColor,
                      );
                      if (chosen != null) {
                        setState(() => _selectedColor = chosen);
                      }
                    },
                    icon: const Icon(Icons.colorize_rounded, size: 16),
                    label: const Text('Custom Color'),
                    style: TextButton.styleFrom(
                      foregroundColor: DColors.primary,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DSizes.xs),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categoryColorSwatches.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final color = categoryColorSwatches[index];
                    final isSelected =
                        _selectedColor.toARGB32() == color.toARGB32();

                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected
                                    ? (isDark ? Colors.white : Colors.black)
                                    : Colors.transparent,
                            width: isSelected ? 2.5 : 0,
                          ),
                        ),
                        child:
                            isSelected
                                ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color:
                                      color.computeLuminance() > 0.5
                                          ? Colors.black
                                          : Colors.white,
                                )
                                : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: DSizes.xl),

              // Submit Action
              BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  final isLoading = state is TaskLoading;

                  return DButton(
                    btnTitle:
                        isLoading
                            ? 'Saving...'
                            : (widget.isEditing
                                ? 'Update Task'
                                : 'Create Task'),
                    width: double.infinity,
                    height: 50,
                    btnColor: _selectedColor,
                    textColor:
                        _selectedColor.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white,
                    onTap: isLoading ? null : _validateAndSubmit,
                  );
                },
              ),
              const SizedBox(height: DSizes.lg),
            ],
          ),
        ),
      ),
    );
  }
}
