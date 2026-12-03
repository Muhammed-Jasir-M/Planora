import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/checklist_model.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/color_swatch_picker.dart';
import 'package:planora/shared/widgets/settings_section_card.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// Opens the create/edit sheet and returns the list to save, or null on cancel.
Future<ChecklistModel?> showChecklistFormSheet(
  BuildContext context, {
  required List<CategoryModel> categories,
  ChecklistModel? checklist,
}) async {
  final isDark = DHelperFunctions.isDarkMode(context);

  return showModalBottomSheet<ChecklistModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(DSizes.borderRadiusXl),
      ),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9,
          ),
          child: _ChecklistFormSheet(
            checklist: checklist,
            categories: categories,
          ),
        ),
      );
    },
  );
}

class _ChecklistFormSheet extends StatefulWidget {
  const _ChecklistFormSheet({required this.categories, this.checklist});

  final List<CategoryModel> categories;
  final ChecklistModel? checklist;

  @override
  State<_ChecklistFormSheet> createState() => _ChecklistFormSheetState();
}

class _ChecklistFormSheetState extends State<_ChecklistFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _categoryController;
  late Color _selectedColor;
  CategoryModel? _selectedCategory;
  late bool _isPinned;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.checklist?.title ?? '',
    );
    _noteController = TextEditingController(text: widget.checklist?.note ?? '');
    _selectedColor = Color(
      widget.checklist?.color ?? ChecklistModel.defaultColor,
    );
    final matches = widget.categories
        .where((c) => c.id == widget.checklist?.categoryId)
        .toList();
    _selectedCategory = matches.isEmpty ? null : matches.first;
    _categoryController = TextEditingController(
      text: _selectedCategory?.name ?? '',
    );
    _isPinned = widget.checklist?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final result = await showCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedCategory: _selectedCategory,
      allowAllOption: true,
      title: 'Tag list',
    );
    if (!mounted) return;

    if (result is CategoryModel) {
      setState(() {
        _selectedCategory = result;
        _categoryController.text = result.name;
      });
    } else if (result == CategoryPickerAction.all) {
      setState(() {
        _selectedCategory = null;
        _categoryController.clear();
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now().toIso8601String();
    Navigator.pop(
      context,
      ChecklistModel(
        id: widget.checklist?.id,
        title: _titleController.text.trim(),
        note: _noteController.text.trim(),
        color: _selectedColor.toARGB32(),
        categoryId: _selectedCategory?.id,
        isPinned: _isPinned,
        createdAt: widget.checklist?.createdAt ?? now,
        updatedAt: now,
        items: widget.checklist?.items ?? const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.xs,
          DSizes.defaultSpace,
          DSizes.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.checklist == null ? 'New quick list' : 'Edit quick list',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: DSizes.sm),
              DTextFormField(
                controller: _titleController,
                title: 'List name',
                hintText: 'e.g. Groceries or Travel packing',
                prefixIcon: Icons.checklist_rounded,
                isRequired: true,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a list name'
                    : null,
              ),
              DTextFormField(
                controller: _noteController,
                title: 'Note',
                hintText: 'e.g. Budget ₹1,500, store notes...',
                prefixIcon: Icons.notes_rounded,
                textCapitalization: TextCapitalization.sentences,
              ),
              DTextFormField(
                controller: _categoryController,
                title: 'Category',
                hintText: 'Optional category',
                prefixIcon: Icons.label_outline_rounded,
                suffixIcon: Icons.keyboard_arrow_down_rounded,
                readOnly: true,
                onTap: _pickCategory,
                onIconPressed: _pickCategory,
              ),
              DColorSwatchPicker(
                selectedColor: _selectedColor,
                onColorSelected: (color) =>
                    setState(() => _selectedColor = color),
              ),
              const SizedBox(height: DSizes.sm),
              DSettingsSwitchTile(
                icon: Icons.push_pin_outlined,
                title: 'Pin to top',
                subtitle: 'Keep this list at the top of Quick Lists',
                iconColor: DColors.warmAmber,
                value: _isPinned,
                onChanged: (value) => setState(() => _isPinned = value),
              ),
              const SizedBox(height: DSizes.md),
              DButton(
                btnTitle: widget.checklist == null
                    ? 'Create list'
                    : 'Save changes',
                icon: Icons.check_rounded,
                width: double.infinity,
                btnColor: isDark ? DColors.darkSurfaceSubtle : DColors.primary,
                textColor: isDark ? DColors.darkInkPrimary : DColors.black,
                iconColor: isDark ? DColors.primary : DColors.black,
                onTap: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
