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
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/task/add_task.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// Opens a fast, low-friction Quick-Add bottom sheet for capturing a task.
Future<void> showQuickAddTaskSheet(BuildContext context) {
  final isDark = DHelperFunctions.isDarkMode(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _QuickAddTaskSheet(),
  );
}

class _QuickAddTaskSheet extends StatefulWidget {
  const _QuickAddTaskSheet();

  @override
  State<_QuickAddTaskSheet> createState() => _QuickAddTaskSheetState();
}

class _QuickAddTaskSheetState extends State<_QuickAddTaskSheet> {
  final _titleController = TextEditingController();
  final _titleFocusNode = FocusNode();

  late DateTime _selectedDate;
  int _datePreset = 0; // 0 = Today, 1 = Tomorrow, 2 = Custom
  String? _selectedCategoryId;
  TaskPriority _selectedPriority = TaskPriority.medium;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    _titleFocusNode.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _datePreset = 2;
      });
    }
  }

  void _openFullForm() {
    final title = _titleController.text.trim();
    final date = _selectedDate;
    final categoryId = _selectedCategoryId;
    final priority = _selectedPriority.value;

    Navigator.of(context).pop();
    DHelperFunctions.navigateToScreen(
      context,
      AddTaskScreen(
        initialTitle: title.isEmpty ? null : title,
        initialDate: date,
        initialCategoryId: categoryId,
        initialPriority: priority,
      ),
    );
  }

  void _submit(List<CategoryModel> categories) {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Please enter a task title');
      return;
    }

    final selectedCategory =
        _selectedCategoryId == null
            ? null
            : categories.where((c) => c.id == _selectedCategoryId).firstOrNull;
    final colorValue = selectedCategory?.color ?? DColors.primary.toARGB32();
    final nowIso = DateTime.now().toIso8601String();

    final task = TaskModel(
      title: title,
      note: '',
      date: DateFormat('dd/MM/yyyy').format(_selectedDate),
      color: colorValue,
      remind: 0,
      categoryId: _selectedCategoryId,
      priority: _selectedPriority.value,
      createdAt: nowIso,
      updatedAt: nowIso,
    );

    HapticFeedback.lightImpact();
    context.read<TaskBloc>().add(AddTask(task));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, catState) {
        List<CategoryModel> categories = [];
        if (catState is CategoryLoaded) {
          categories = catState.categories;
        } else if (catState is CategorySuccess) {
          categories = catState.categories;
        }

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                DSizes.sm,
                DSizes.defaultSpace,
                DSizes.lg + bottomInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: DSizes.sm),
                      decoration: BoxDecoration(
                        color:
                            DHelperFunctions.isDarkMode(context)
                                ? DColors.darkBorder
                                : DColors.lightBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Quick Add',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _openFullForm,
                        icon: const Icon(Icons.open_in_full_rounded, size: 15),
                        label: const Text('Full form'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DColors.primary,
                          backgroundColor: DColors.primary.withValues(
                            alpha: 0.08,
                          ),
                          side: BorderSide(
                            color: DColors.primary.withValues(alpha: 0.45),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: DSizes.sm + 2,
                            vertical: DSizes.xs,
                          ),
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusMd,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DSizes.sm),
                  DTextFormField(
                    controller: _titleController,
                    focusNode: _titleFocusNode,
                    autofocus: true,
                    title: 'Task title',
                    hintText: 'e.g. Call dentist, Review PR...',
                    prefixIcon: Icons.task_alt_rounded,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_titleError != null) {
                        setState(() => _titleError = null);
                      }
                    },
                    onFieldSubmitted: (_) => _submit(categories),
                  ),
                  if (_titleError != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _titleError!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: DColors.terracotta,
                      ),
                    ),
                  ],
                  const SizedBox(height: DSizes.md),
                  Text(
                    'When',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: DSizes.xs),
                  Wrap(
                    spacing: DSizes.xs,
                    runSpacing: DSizes.xs,
                    children: [
                      DOptionChip(
                        label: 'Today',
                        icon: Icons.today_rounded,
                        selected: _datePreset == 0,
                        onTap: () {
                          setState(() {
                            _datePreset = 0;
                            _selectedDate = today;
                          });
                        },
                      ),
                      DOptionChip(
                        label: 'Tomorrow',
                        icon: Icons.wb_sunny_outlined,
                        selected: _datePreset == 1,
                        onTap: () {
                          setState(() {
                            _datePreset = 1;
                            _selectedDate = tomorrow;
                          });
                        },
                      ),
                      DOptionChip(
                        label:
                            _datePreset == 2
                                ? DateFormat('d MMM').format(_selectedDate)
                                : 'Pick date',
                        icon: Icons.calendar_month_rounded,
                        selected: _datePreset == 2,
                        onTap: _pickCustomDate,
                      ),
                    ],
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    'Priority',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: DSizes.xs),
                  Wrap(
                    spacing: DSizes.xs,
                    runSpacing: DSizes.xs,
                    children:
                        TaskPriority.values.map((p) {
                          return DOptionChip(
                            label: p.label,
                            selected: _selectedPriority == p,
                            onTap: () => setState(() => _selectedPriority = p),
                          );
                        }).toList(),
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: DSizes.md),
                    Text(
                      'Category',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: DSizes.xs),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return DOptionChip(
                              label: 'None',
                              selected: _selectedCategoryId == null,
                              onTap:
                                  () => setState(
                                    () => _selectedCategoryId = null,
                                  ),
                            );
                          }
                          final cat = categories[index - 1];
                          return DOptionChip(
                            label: cat.name,
                            icon:
                                categoryIcons[cat.iconIndex.clamp(
                                  0,
                                  categoryIcons.length - 1,
                                )],
                            selected: _selectedCategoryId == cat.id,
                            onTap:
                                () => setState(
                                  () => _selectedCategoryId = cat.id,
                                ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: DSizes.lg),
                  DButton(
                    btnTitle: 'Add Task',
                    icon: Icons.add_rounded,
                    width: double.infinity,
                    onTap: () => _submit(categories),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
