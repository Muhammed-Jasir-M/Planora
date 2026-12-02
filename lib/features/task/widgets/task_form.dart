import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/enum.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/subtask_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/shared/widgets/category_form_sheet.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/features/task/widgets/subtask_editor.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/color_picker_modal.dart';
import 'package:planora/shared/widgets/color_swatch_picker.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// Editorial task form matching bordered field styling with habit routines support.
class DTaskForm extends StatefulWidget {
  const DTaskForm({
    super.key,
    this.task,
    required this.isEditing,
    this.initialRecurrenceType,
    this.initialTitle,
    this.initialDate,
    this.initialCategoryId,
    this.initialPriority,
  });

  final TaskModel? task;
  final bool isEditing;
  final String? initialRecurrenceType;
  final String? initialTitle;
  final DateTime? initialDate;
  final String? initialCategoryId;
  final int? initialPriority;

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
  int _selectedPriority = 1;
  late Color _selectedColor;

  String _selectedRecurrenceType = 'none';
  Set<int> _selectedCustomDays = {1, 3, 5};
  DateTime? _recurrenceEndDate;
  List<SubtaskModel> _subtasks = [];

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
      _selectedPriority = task.priority;
      _selectedColor = Color(task.color);
      _selectedRecurrenceType = task.recurrenceType;
      _recurrenceEndDate = DHelperFunctions.parseDate(task.recurrenceEndDate);
      _subtasks = List<SubtaskModel>.from(task.subtasks);
      if (task.recurrenceDays != null && task.recurrenceDays!.isNotEmpty) {
        _selectedCustomDays =
            task.recurrenceDays!
                .split(',')
                .map(int.tryParse)
                .whereType<int>()
                .toSet();
        if (_selectedCustomDays.isEmpty) {
          _selectedCustomDays = {1, 3, 5};
        }
      }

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
      if (widget.initialTitle != null) {
        _titleController.text = widget.initialTitle!;
      }
      _taskDate = widget.initialDate ?? DateTime.now();
      _startTime = TimeOfDay.now();
      _endTime = TimeOfDay(
        hour: (_startTime.hour + 1) % 24,
        minute: _startTime.minute,
      );
      _selectedColor = DColors.primary;
      _selectedPriority = widget.initialPriority ?? 1;
      _selectedRecurrenceType = widget.initialRecurrenceType ?? 'none';
      _selectedCustomDays = {1, 3, 5};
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

  CategoryModel? _findCategoryByName(List<String> candidateNames) {
    final categories = _categoriesFromState(context.read<CategoryBloc>().state);
    for (final name in candidateNames) {
      for (final cat in categories) {
        if (cat.name.toLowerCase().contains(name.toLowerCase())) {
          return cat;
        }
      }
    }
    return categories.isNotEmpty ? categories.first : null;
  }

  void _applyPreset({
    required String title,
    required String note,
    required String recurrence,
    required TimeOfDay start,
    required TimeOfDay end,
    required List<String> candidateCategories,
  }) {
    HapticFeedback.mediumImpact();
    setState(() {
      _titleController.text = title;
      _noteController.text = note;
      _selectedRecurrenceType = recurrence;
      _startTime = start;
      _endTime = end;
      _refreshScheduleFields();
      final cat = _findCategoryByName(candidateCategories);
      if (cat != null) {
        _selectedCategory = cat;
        _categoryController.text = cat.name;
        _selectedColor = Color(cat.color);
      }
    });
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
    final now = DateTime.now();
    // New tasks may use past dates in the current month, but not previous months.
    // Editing keeps the wider range so an existing task's date is not silently moved.
    final firstDate =
        widget.isEditing
            ? now.subtract(const Duration(days: 365))
            : DateTime(now.year, now.month, 1);
    final initial = _taskDate.isBefore(firstDate) ? firstDate : _taskDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: now.add(const Duration(days: 365 * 2)),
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
      await showCategoryFormSheet(context);
      if (mounted) {
        context.read<CategoryBloc>().add(LoadCategories());
      }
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

  String _formatCustomDays(Set<int> days) {
    const names = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };
    final sorted = days.toList()..sort();
    return sorted.map((d) => names[d]).join(', ');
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
      recurrenceType: _selectedRecurrenceType,
      recurrenceEndDate:
          _selectedRecurrenceType != 'none' && _recurrenceEndDate != null
              ? _formatDate(_recurrenceEndDate!)
              : null,
      priority: _selectedPriority,
      recurrenceDays:
          _selectedRecurrenceType == 'custom'
              ? (_selectedCustomDays.toList()..sort()).join(',')
              : null,
      subtasks: _subtasks,
    );

    if (widget.isEditing) {
      context.read<TaskBloc>().add(UpdateTask(task));
    } else {
      context.read<TaskBloc>().add(AddTask(task));
    }
  }

  @override
  Widget build(BuildContext context) {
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
              // Routine Presets (Quick Habits)
              if (!widget.isEditing) ...[
                Text(
                  'Routine Presets',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: DSizes.formLabelSize,
                  ),
                ),
                const SizedBox(height: DSizes.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      DOptionChip(
                        label: '🪥 Brushing',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Brush Teeth',
                              note: 'Morning oral care routine',
                              recurrence: 'daily',
                              start: const TimeOfDay(hour: 7, minute: 0),
                              end: const TimeOfDay(hour: 7, minute: 15),
                              candidateCategories: [
                                'Health',
                                'Routine',
                                'Personal',
                              ],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '🏃 Workout',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Workout',
                              note: 'Physical exercise & stretching',
                              recurrence: 'weekdays',
                              start: const TimeOfDay(hour: 6, minute: 30),
                              end: const TimeOfDay(hour: 7, minute: 30),
                              candidateCategories: [
                                'Fitness',
                                'Health',
                                'Personal',
                              ],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '💧 Drink Water',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Drink Water',
                              note:
                                  'Morning glass of water & hydration tracking',
                              recurrence: 'daily',
                              start: const TimeOfDay(hour: 8, minute: 0),
                              end: const TimeOfDay(hour: 8, minute: 15),
                              candidateCategories: [
                                'Health',
                                'Routine',
                                'Personal',
                              ],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '🧘 Meditation',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Meditation',
                              note: '10-minute mindfulness & breathing break',
                              recurrence: 'daily',
                              start: const TimeOfDay(hour: 7, minute: 30),
                              end: const TimeOfDay(hour: 7, minute: 45),
                              candidateCategories: [
                                'Personal',
                                'Health',
                                'Routine',
                              ],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '💻 Deep Work',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Deep Work Block',
                              note:
                                  'Focused, distraction-free work or study session',
                              recurrence: 'weekdays',
                              start: const TimeOfDay(hour: 9, minute: 30),
                              end: const TimeOfDay(hour: 11, minute: 0),
                              candidateCategories: [
                                'Work',
                                'Study',
                                'Personal',
                              ],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '📖 Reading',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Daily Reading',
                              note: 'Read 15-20 pages of a book',
                              recurrence: 'daily',
                              start: const TimeOfDay(hour: 21, minute: 0),
                              end: const TimeOfDay(hour: 21, minute: 30),
                              candidateCategories: [
                                'Study',
                                'Personal',
                                'Work',
                              ],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '🚶 Evening Walk',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Evening Walk',
                              note: '30-minute walk and fresh air',
                              recurrence: 'daily',
                              start: const TimeOfDay(hour: 18, minute: 0),
                              end: const TimeOfDay(hour: 18, minute: 30),
                              candidateCategories: [
                                'Fitness',
                                'Health',
                                'Personal',
                              ],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '📝 Journaling',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Daily Journaling',
                              note: 'Evening reflection, gratitude & notes',
                              recurrence: 'daily',
                              start: const TimeOfDay(hour: 21, minute: 45),
                              end: const TimeOfDay(hour: 22, minute: 0),
                              candidateCategories: ['Personal', 'Routine'],
                            ),
                      ),
                      const SizedBox(width: DSizes.xs + 2),
                      DOptionChip(
                        label: '😴 Sleep Routine',
                        selected: false,
                        compact: true,
                        onTap:
                            () => _applyPreset(
                              title: 'Wind Down & Sleep',
                              note: 'Evening wind-down & 8hr restorative sleep',
                              recurrence: 'daily',
                              start: const TimeOfDay(hour: 22, minute: 30),
                              end: const TimeOfDay(hour: 6, minute: 30),
                              candidateCategories: ['Health', 'Personal'],
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DSizes.md),
              ],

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
                title:
                    _selectedRecurrenceType == 'none' ? 'Date' : 'Start Date',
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

              // Recurrence / Repeat
              Text(
                'Repeat / Recurrence',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: DSizes.formLabelSize,
                ),
              ),
              const SizedBox(height: DSizes.xs + 2),
              Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children: [
                  DOptionChip(
                    label: 'Once',
                    selected: _selectedRecurrenceType == 'none',
                    accentColor: _selectedColor,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedRecurrenceType = 'none');
                    },
                  ),
                  DOptionChip(
                    label: 'Daily',
                    selected: _selectedRecurrenceType == 'daily',
                    accentColor: _selectedColor,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedRecurrenceType = 'daily');
                    },
                  ),
                  DOptionChip(
                    label: 'Weekdays',
                    selected: _selectedRecurrenceType == 'weekdays',
                    accentColor: _selectedColor,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedRecurrenceType = 'weekdays');
                    },
                  ),
                  DOptionChip(
                    label: 'Weekends',
                    selected: _selectedRecurrenceType == 'weekends',
                    accentColor: _selectedColor,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedRecurrenceType = 'weekends');
                    },
                  ),
                  DOptionChip(
                    label: 'Custom',
                    selected: _selectedRecurrenceType == 'custom',
                    accentColor: _selectedColor,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedRecurrenceType = 'custom');
                    },
                  ),
                ],
              ),
              if (_selectedRecurrenceType == 'custom') ...[
                const SizedBox(height: DSizes.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final dayEntry in [
                      (1, 'M'),
                      (2, 'T'),
                      (3, 'W'),
                      (4, 'T'),
                      (5, 'F'),
                      (6, 'S'),
                      (7, 'S'),
                    ])
                      DOptionChip(
                        compact: true,
                        label: dayEntry.$2,
                        selected: _selectedCustomDays.contains(dayEntry.$1),
                        accentColor: _selectedColor,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (_selectedCustomDays.contains(dayEntry.$1)) {
                              if (_selectedCustomDays.length > 1) {
                                _selectedCustomDays.remove(dayEntry.$1);
                              }
                            } else {
                              _selectedCustomDays.add(dayEntry.$1);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: DSizes.xs),
                Text(
                  'Repeats on: ${_formatCustomDays(_selectedCustomDays)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(
                      context,
                    ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                  ),
                ),
              ],
              if (_selectedRecurrenceType != 'none') ...[
                const SizedBox(height: DSizes.sm),
                Wrap(
                  spacing: DSizes.sm,
                  runSpacing: DSizes.sm,
                  children: [
                    DOptionChip(
                      label: 'No end date',
                      selected: _recurrenceEndDate == null,
                      accentColor: _selectedColor,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _recurrenceEndDate = null);
                      },
                    ),
                    DOptionChip(
                      label:
                          _recurrenceEndDate == null
                              ? 'Set end date'
                              : 'Ends ${DateFormat('d MMM yyyy').format(_recurrenceEndDate!)}',
                      icon: Icons.event_rounded,
                      selected: _recurrenceEndDate != null,
                      accentColor: _selectedColor,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate:
                              _recurrenceEndDate ??
                              _taskDate.add(const Duration(days: 30)),
                          firstDate: _taskDate,
                          lastDate: DateTime(2100),
                        );
                        if (picked != null && mounted) {
                          setState(() => _recurrenceEndDate = picked);
                        }
                      },
                    ),
                  ],
                ),
              ],
              const SizedBox(height: DSizes.md),

              SubtaskEditor(
                subtasks: _subtasks,
                onChanged: (next) => setState(() => _subtasks = next),
              ),
              const SizedBox(height: DSizes.md),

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

              // Priority
              Text(
                'Priority',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: DSizes.sm),
              Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children:
                    TaskPriority.values.map((p) {
                      return DOptionChip(
                        label: p.label,
                        selected: _selectedPriority == p.value,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedPriority = p.value);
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
