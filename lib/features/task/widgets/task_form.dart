import 'package:dedo/core/constants/category_icons.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/category.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/shared/widgets/button.dart';
import 'package:dedo/shared/widgets/category_picker_sheet.dart';
import 'package:dedo/shared/widgets/color_picker_modal.dart';
import 'package:dedo/shared/widgets/color_swatch_picker.dart';
import 'package:dedo/shared/widgets/option_chip.dart';
import 'package:dedo/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Editorial task form matching Finora's bordered field language.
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
  final _categoryController = TextEditingController();
  final _dateController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();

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

      // Resolve category if it is already available in the bloc state.
      _syncCategoryFromState(context.read<CategoryBloc>().state);
    } else {
      _taskDate = DateTime.now();
      _startTime = TimeOfDay.now();
      _endTime = TimeOfDay(
        hour: (_startTime.hour + 1) % 24,
        minute: _startTime.minute,
      );
      _selectedColor = DColors.primary;
    }

    _refreshScheduleFields();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _categoryController.dispose();
    _dateController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  List<CategoryModel> _categoriesFromState(CategoryState state) {
    if (state is CategoryLoaded) return state.categories;
    if (state is CategorySuccess) return state.categories;
    return const [];
  }

  /// Resolves the edited task's category once the category list is available.
  void _syncCategoryFromState(CategoryState state) {
    final categoryId = widget.task?.categoryId;
    if (categoryId == null || _selectedCategory != null) return;

    for (final category in _categoriesFromState(state)) {
      if (category.id == categoryId) {
        _selectedCategory = category;
        _categoryController.text = category.name;
        return;
      }
    }
  }

  String _formatDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  void _refreshScheduleFields() {
    _dateController.text = _formatDate(_taskDate);
    _startController.text = _formatTimeOfDay(_startTime);
    _endController.text = _formatTimeOfDay(_endTime);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _taskDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && mounted) {
      setState(() {
        _taskDate = picked;
        _refreshScheduleFields();
      });
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
        _refreshScheduleFields();
      });
    }
  }

  Future<void> _openCategoryPicker() async {
    final categories = _categoriesFromState(context.read<CategoryBloc>().state);

    final result = await showCategoryPickerSheet(
      context,
      categories: categories,
      selectedCategory: _selectedCategory,
      showManageAction: true,
    );

    if (!mounted || result == null) return;

    if (result is CategoryModel) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedCategory = result;
        _categoryController.text = result.name;
        _selectedColor = Color(result.color);
      });
    } else if (result == CategoryPickerAction.manage) {
      DHelperFunctions.navigateToScreen(context, const CategoryScreen());
      context.read<CategoryBloc>().add(LoadCategories());
    }
  }

  Future<void> _pickCustomColor() async {
    final chosen = await DColorPickerModal.show(
      context: context,
      initialColor: _selectedColor,
    );
    if (chosen != null && mounted) {
      setState(() => _selectedColor = chosen);
    }
  }

  String _remindLabel(int minutes) {
    if (minutes == 0) return 'None';
    if (minutes == 60) return '1 hour';
    return '$minutes min';
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final task = TaskModel(
      id: widget.isEditing ? widget.task?.id : null,
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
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
    final categoryIconIndex =
        _selectedCategory?.iconIndex.clamp(0, categoryIcons.length - 1) ?? 0;

    return MultiBlocListener(
      listeners: [
        BlocListener<CategoryBloc, CategoryState>(
          listenWhen: (_, state) => _selectedCategory == null,
          listener: (context, state) {
            final previous = _selectedCategory;
            _syncCategoryFromState(state);
            if (previous == null && _selectedCategory != null) {
              setState(() {});
            }
          },
        ),
        BlocListener<TaskBloc, TaskState>(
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
        ),
      ],
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.sm,
          DSizes.defaultSpace,
          DSizes.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                widget.isEditing ? 'Edit Task' : 'New Task',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.isEditing
                    ? 'Update scheduling, category, or reminder.'
                    : 'Organize your day with precision.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      isDark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                ),
              ),
              const SizedBox(height: DSizes.sm),

              // Title
              DTextFormField(
                title: 'Title',
                hintText: 'What needs to be accomplished?',
                prefixIcon: Icons.title_rounded,
                controller: _titleController,
                isRequired: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Task title is required';
                  }
                  return null;
                },
              ),

              // Note
              DTextFormField(
                title: 'Note',
                hintText: 'Add context, subtasks, or a description…',
                prefixIcon: Icons.notes_rounded,
                controller: _noteController,
                maxlines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),

              // Category
              DTextFormField(
                title: 'Category',
                hintText: 'Tap to select a category',
                prefixIcon:
                    _selectedCategory == null
                        ? Icons.category_outlined
                        : categoryIcons[categoryIconIndex],
                controller: _categoryController,
                isRequired: true,
                readOnly: true,
                onTap: _openCategoryPicker,
                suffixWidget: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.chevron_right_rounded, size: 20),
                ),
                validator: (_) {
                  if (_selectedCategory == null) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),

              // Date
              DTextFormField(
                title: 'Date',
                hintText: 'Pick a date',
                prefixIcon: Icons.calendar_today_rounded,
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                suffixWidget: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.expand_more_rounded, size: 20),
                ),
              ),

              // Time window
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DTextFormField(
                      title: 'Start time',
                      hintText: 'Start',
                      prefixIcon: Icons.schedule_rounded,
                      controller: _startController,
                      readOnly: true,
                      onTap: () => _pickTime(true),
                    ),
                  ),
                  const SizedBox(width: DSizes.sm),
                  Expanded(
                    child: DTextFormField(
                      title: 'End time',
                      hintText: 'End',
                      prefixIcon: Icons.schedule_outlined,
                      controller: _endController,
                      readOnly: true,
                      onTap: () => _pickTime(false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DSizes.sm),

              // Reminder
              Text(
                'Reminder',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: DSizes.formLabelSize,
                ),
              ),
              const SizedBox(height: DSizes.xs + 2),
              Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children:
                    _remindOptions.map((minutes) {
                      return DOptionChip(
                        label: _remindLabel(minutes),
                        selected: _selectedRemind == minutes,
                        accentColor: DColors.warmAmber,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedRemind = minutes);
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: DSizes.lg),

              // Accent color
              DColorSwatchPicker(
                label: 'Color accent',
                selectedColor: _selectedColor,
                onColorSelected: (color) {
                  setState(() => _selectedColor = color);
                },
                onCustomTap: _pickCustomColor,
              ),
              const SizedBox(height: DSizes.lg),

              // Submit
              BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  final isLoading = state is TaskLoading;

                  return DButton(
                    btnTitle:
                        isLoading
                            ? 'Saving…'
                            : (widget.isEditing
                                ? 'Update Task'
                                : 'Create Task'),
                    icon:
                        isLoading
                            ? null
                            : (widget.isEditing
                                ? Icons.check_rounded
                                : Icons.add_task_rounded),
                    width: double.infinity,
                    height: 50,
                    btnColor: _selectedColor,
                    textColor:
                        _selectedColor.computeLuminance() > 0.5
                            ? DColors.black
                            : DColors.white,
                    iconColor:
                        _selectedColor.computeLuminance() > 0.5
                            ? DColors.black
                            : DColors.white,
                    onTap: isLoading ? null : _submit,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
