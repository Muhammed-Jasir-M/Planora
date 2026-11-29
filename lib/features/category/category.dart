import 'package:dedo/core/constants/category_colors.dart';
import 'package:dedo/core/constants/category_icons.dart' as app_icons;
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/widgets/all_category_list_section.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/button.dart';
import 'package:dedo/shared/widgets/color_picker_modal.dart';
import 'package:dedo/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  /// Backward-compatible accessor for all screens that reference CategoryScreen.categoryIcons
  static List<IconData> get categoryIcons => app_icons.categoryIcons;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _nameController = TextEditingController();
  Color _selectedColor = categoryColorSwatches.first;
  int _selectedIconIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showAddCategorySheet({CategoryModel? category}) {
    if (category != null) {
      _nameController.text = category.name;
      _selectedColor = Color(category.color);
      _selectedIconIndex = category.iconIndex.clamp(
        0,
        CategoryScreen.categoryIcons.length - 1,
      );
    } else {
      _nameController.clear();
      _selectedColor = categoryColorSwatches.first;
      _selectedIconIndex = 0;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = DHelperFunctions.isDarkMode(context);

            return Container(
              decoration: BoxDecoration(
                color: isDark ? DColors.cardDark : DColors.cardLight,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: Border(
                  top: BorderSide(
                    color: isDark ? DColors.darkBorder : DColors.lightBorder,
                    width: 1.0,
                  ),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                DSizes.md,
                DSizes.md,
                DSizes.md,
                MediaQuery.of(context).viewInsets.bottom + DSizes.md,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color:
                              isDark ? DColors.darkBorder : DColors.lightBorder,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: DSizes.sm),

                    // Header
                    Text(
                      category != null ? 'Edit Category' : 'New Category',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: DSizes.md),

                    // Live Preview Card
                    Container(
                      padding: const EdgeInsets.all(DSizes.md),
                      decoration: BoxDecoration(
                        color: _selectedColor.withValues(
                          alpha: isDark ? 0.14 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(DSizes.cardRadius),
                        border: Border.all(
                          color: _selectedColor.withValues(alpha: 0.4),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _selectedColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              CategoryScreen.categoryIcons[_selectedIconIndex],
                              color:
                                  _selectedColor.computeLuminance() > 0.5
                                      ? Colors.black
                                      : Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: DSizes.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _nameController.text.trim().isEmpty
                                      ? 'Category Preview'
                                      : _nameController.text.trim(),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '0 tasks scheduled',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color:
                                        isDark
                                            ? DColors.darkInkSecondary
                                            : DColors.lightInkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DSizes.md),

                    // Title Input Field
                    DTextFormField(
                      title: 'Title',
                      hintText: 'e.g. Work, Health, Reading',
                      prefixIcon: Icons.label_outline_rounded,
                      controller: _nameController,
                      onChanged: (_) => setModalState(() {}),
                    ),
                    const SizedBox(height: DSizes.md),

                    // Color Picker Row with Custom Trigger
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Color Palette',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final chosen = await DColorPickerModal.show(
                              context: context,
                              initialColor: _selectedColor,
                            );
                            if (chosen != null) {
                              setModalState(() => _selectedColor = chosen);
                            }
                          },
                          icon: const Icon(Icons.colorize_rounded, size: 16),
                          label: const Text('Custom'),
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
                            onTap:
                                () =>
                                    setModalState(() => _selectedColor = color),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? (isDark
                                              ? Colors.white
                                              : Colors.black)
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
                    const SizedBox(height: DSizes.md),

                    // Icon Picker Grid (36+ FontAwesome icons)
                    Text(
                      'Choose Icon',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: DSizes.sm),
                    SizedBox(
                      height: 180,
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 6,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                        itemCount: CategoryScreen.categoryIcons.length,
                        itemBuilder: (context, index) {
                          final icon = CategoryScreen.categoryIcons[index];
                          final isSelected = _selectedIconIndex == index;

                          return GestureDetector(
                            onTap:
                                () => setModalState(
                                  () => _selectedIconIndex = index,
                                ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? _selectedColor.withValues(alpha: 0.18)
                                        : (isDark
                                            ? DColors.darkSurfaceSubtle
                                            : DColors.lightSurfaceSubtle),
                                borderRadius: BorderRadius.circular(10),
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

                    // Save / Submit Button
                    DButton(
                      btnTitle:
                          category != null
                              ? 'Update Category'
                              : 'Create Category',
                      width: double.infinity,
                      height: 48,
                      onTap: () {
                        if (_nameController.text.trim().isEmpty) {
                          DHelperFunctions.showSnackBar(
                            title: 'Error',
                            message: 'Category name is required',
                            icon: Icons.error,
                            context: context,
                            bgColor: DColors.terracotta,
                          );
                          return;
                        }

                        if (category != null) {
                          final updated = CategoryModel(
                            id: category.id,
                            name: _nameController.text.trim(),
                            color: _selectedColor.toARGB32(),
                            iconIndex: _selectedIconIndex,
                          );
                          context.read<CategoryBloc>().add(
                            UpdateCategory(updated),
                          );
                        } else {
                          _addCategory();
                        }
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state is CategoryError) {
          DHelperFunctions.showSnackBar(
            title: 'Error',
            message: state.message,
            icon: Icons.error,
            context: context,
            bgColor: DColors.terracotta,
          );
        }
        if (state is CategorySuccess) {
          DHelperFunctions.showSnackBar(
            title: 'Success',
            message: state.message,
            icon: Icons.check_circle,
            context: context,
            bgColor: DColors.forestSage,
          );
        }
      },
      child: Scaffold(
        appBar: DAppBar(
          showBackArrow: true,
          title: Text(
            'Categories',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(
            DSizes.md,
            DSizes.sm,
            DSizes.md,
            DSizes.md,
          ),
          child: DButton(
            btnTitle: 'Add New Category',
            icon: Icons.add_rounded,
            width: double.infinity,
            height: 48,
            onTap: () => _showAddCategorySheet(),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(DSizes.md),
          child: DAllCategoryListSection(
            onEditCategory:
                (category) => _showAddCategorySheet(category: category),
          ),
        ),
      ),
    );
  }

  void _addCategory() {
    final category = CategoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      color: _selectedColor.toARGB32(),
      iconIndex: _selectedIconIndex,
    );

    context.read<CategoryBloc>().add(AddCategory(category));
    _nameController.clear();
  }
}
