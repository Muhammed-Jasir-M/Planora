import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/color_swatch_picker.dart';
import 'package:planora/shared/widgets/settings_section_card.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// Opens the create/edit sheet and returns the note to save, or null on cancel.
Future<NoteModel?> showNoteFormSheet(
  BuildContext context, {
  required List<CategoryModel> categories,
  NoteModel? note,
}) async {
  final isDark = DHelperFunctions.isDarkMode(context);

  return showModalBottomSheet<NoteModel>(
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
          child: _NoteFormSheet(note: note, categories: categories),
        ),
      );
    },
  );
}

class _NoteFormSheet extends StatefulWidget {
  const _NoteFormSheet({required this.categories, this.note});

  final List<CategoryModel> categories;
  final NoteModel? note;

  @override
  State<_NoteFormSheet> createState() => _NoteFormSheetState();
}

class _NoteFormSheetState extends State<_NoteFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final TextEditingController _categoryController;
  late Color _selectedColor;
  CategoryModel? _selectedCategory;
  late bool _isPinned;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = TextEditingController(text: widget.note?.body ?? '');
    _selectedColor = Color(widget.note?.color ?? NoteModel.defaultColor);
    final matchingCategories = widget.categories
        .where((c) => c.id == widget.note?.categoryId)
        .toList();
    _selectedCategory = matchingCategories.isEmpty
        ? null
        : matchingCategories.first;
    _categoryController = TextEditingController(
      text: _selectedCategory?.name ?? '',
    );
    _isPinned = widget.note?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final result = await showCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedCategory: _selectedCategory,
      allowAllOption: true,
      title: 'Tag note',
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
      NoteModel(
        id: widget.note?.id,
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        color: _selectedColor.toARGB32(),
        categoryId: _selectedCategory?.id,
        isPinned: _isPinned,
        createdAt: widget.note?.createdAt ?? now,
        updatedAt: now,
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
                widget.note == null ? 'New note' : 'Edit note',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: DSizes.sm),
              DTextFormField(
                controller: _titleController,
                title: 'Title',
                hintText: 'Give this note a title',
                prefixIcon: Icons.title_rounded,
                isRequired: true,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a title'
                    : null,
              ),
              DTextFormField(
                controller: _bodyController,
                title: 'Body',
                hintText: 'Write your note...',
                prefixIcon: Icons.notes_rounded,
                maxlines: 5,
                textCapitalization: TextCapitalization.sentences,
              ),
              DTextFormField(
                controller: _categoryController,
                title: 'Category tag',
                hintText: 'Optional task category',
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
                subtitle: 'Keep this note at the top of the list',
                iconColor: DColors.warmAmber,
                value: _isPinned,
                onChanged: (value) => setState(() => _isPinned = value),
              ),
              const SizedBox(height: DSizes.md),
              DButton(
                btnTitle: widget.note == null ? 'Create note' : 'Save changes',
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
