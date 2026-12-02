import 'package:planora/core/constants/category_colors.dart';
import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/category_tile.dart';
import 'package:planora/shared/widgets/color_picker_modal.dart';
import 'package:planora/shared/widgets/color_swatch_picker.dart';
import 'package:planora/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the create/edit category sheet.
Future<void> showCategoryFormSheet(
  BuildContext context, {
  CategoryModel? category,
}) {
  final isDark = DHelperFunctions.isDarkMode(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => CategoryFormSheet(category: category),
  );
}

/// Editorial category form with live preview, palette and icon picker.
class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet({super.key, this.category});

  final CategoryModel? category;

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late Color _selectedColor;
  late int _selectedIconIndex;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedColor =
        widget.category == null
            ? categoryColorSwatches.first
            : Color(widget.category!.color);
    _selectedIconIndex = (widget.category?.iconIndex ?? 0).clamp(
      0,
      categoryIcons.length - 1,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final catState = context.read<CategoryBloc>().state;
    final existingCategories =
        catState is CategoryLoaded
            ? catState.categories
            : catState is CategorySuccess
            ? catState.categories
            : const <CategoryModel>[];
    final isDuplicate = existingCategories.any(
      (c) =>
          c.name.trim().toLowerCase() == name.toLowerCase() &&
          c.id != widget.category?.id,
    );
    if (isDuplicate) {
      DHelperFunctions.showSnackBar(
        title: 'Duplicate Category',
        message: 'A category named "$name" already exists.',
        icon: Icons.warning_amber_rounded,
        context: context,
        bgColor: DColors.warmAmber,
      );
      return;
    }

    final color = _selectedColor.toARGB32();

    if (_isEditing) {
      context.read<CategoryBloc>().add(
        UpdateCategory(
          CategoryModel(
            id: widget.category!.id,
            name: name,
            color: color,
            iconIndex: _selectedIconIndex,
          ),
        ),
      );
    } else {
      context.read<CategoryBloc>().add(
        AddCategory(
          CategoryModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: name,
            color: color,
            iconIndex: _selectedIconIndex,
          ),
        ),
      );
    }

    Navigator.pop(context);
  }

  Future<void> _pickCustomColor() async {
    final chosen = await DColorPickerModal.show(
      context: context,
      initialColor: _selectedColor,
    );
    if (chosen != null) {
      setState(() => _selectedColor = chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final preview = CategoryModel(
      id: widget.category?.id ?? 'preview',
      name:
          _nameController.text.trim().isEmpty
              ? 'Category preview'
              : _nameController.text.trim(),
      color: _selectedColor.toARGB32(),
      iconIndex: _selectedIconIndex,
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            0,
            DSizes.defaultSpace,
            MediaQuery.of(context).viewInsets.bottom + DSizes.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    _isEditing ? 'Edit Category' : 'New Category',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: DSizes.md),
                Text(
                  'Preview',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: DSizes.formLabelSize,
                  ),
                ),
                const SizedBox(height: DSizes.xs),
                DCategoryTile(
                  category: preview,
                  showChevron: false,
                  showSubtitle: false,
                  margin: EdgeInsets.zero,
                ),
                const SizedBox(height: DSizes.md),
                DTextFormField(
                  title: 'Category',
                  hintText: 'e.g. Work, Health, Reading',
                  prefixIcon: Icons.label_outline_rounded,
                  controller: _nameController,
                  isRequired: true,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Category is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: DSizes.sm),
                DColorSwatchPicker(
                  selectedColor: _selectedColor,
                  onColorSelected: (color) {
                    setState(() => _selectedColor = color);
                  },
                  onCustomTap: _pickCustomColor,
                ),
                const SizedBox(height: DSizes.md),
                Text(
                  'Icon',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: DSizes.formLabelSize,
                  ),
                ),
                const SizedBox(height: DSizes.sm),
                SizedBox(
                  height: 172,
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          crossAxisSpacing: DSizes.sm,
                          mainAxisSpacing: DSizes.sm,
                        ),
                    itemCount: categoryIcons.length,
                    itemBuilder: (context, index) {
                      final icon = categoryIcons[index];
                      final isSelected = _selectedIconIndex == index;

                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedIconIndex = index);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? _selectedColor.withValues(alpha: 0.16)
                                    : (isDark
                                        ? DColors.darkSurfaceSubtle
                                        : DColors.lightSurfaceSubtle),
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusMd,
                            ),
                            border: Border.all(
                              color:
                                  isSelected
                                      ? _selectedColor
                                      : (isDark
                                          ? DColors.darkBorder
                                          : DColors.lightBorder),
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Icon(
                            icon,
                            size: 18,
                            color:
                                isSelected
                                    ? _selectedColor
                                    : (isDark
                                        ? DColors.darkInkPrimary
                                        : DColors.lightInkPrimary),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: DSizes.md),
                DButton(
                  btnTitle: _isEditing ? 'Save Changes' : 'Create Category',
                  width: double.infinity,
                  onTap: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
