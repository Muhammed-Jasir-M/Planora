import 'package:dedo/core/constants/category_icons.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/shared/widgets/button.dart';
import 'package:dedo/shared/widgets/category_tile.dart';
import 'package:flutter/material.dart';

/// Non-category results returned by [showCategoryPickerSheet].
enum CategoryPickerAction { all, manage }

/// Finora-style category picker sheet shared by task forms and filters.
///
/// Pops with a [CategoryModel], a [CategoryPickerAction] sentinel, or `null`
/// when dismissed without a selection.
Future<Object?> showCategoryPickerSheet(
  BuildContext context, {
  required List<CategoryModel> categories,
  CategoryModel? selectedCategory,
  bool allowAllOption = false,
  bool showManageAction = false,
  String title = 'Select category',
}) {
  final isDark = DHelperFunctions.isDarkMode(context);

  return showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              DSizes.defaultSpace,
              0,
              DSizes.defaultSpace,
              DSizes.lg,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: DSizes.sm),
              if (allowAllOption) ...[
                _AllCategoriesTile(
                  isSelected: selectedCategory == null,
                  onTap:
                      () =>
                          Navigator.pop(sheetContext, CategoryPickerAction.all),
                ),
                const SizedBox(height: DSizes.sm),
              ],
              if (categories.isEmpty && !allowAllOption)
                _EmptyCategories(isDark: isDark)
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: DSizes.sm,
                    crossAxisSpacing: DSizes.sm,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return DCategoryGridTile(
                      category: category,
                      isSelected: selectedCategory?.id == category.id,
                      onTap: () => Navigator.pop(sheetContext, category),
                    );
                  },
                ),
              if (showManageAction) ...[
                const SizedBox(height: DSizes.md),
                DButton(
                  btnTitle: 'Manage categories',
                  icon: Icons.category_outlined,
                  width: double.infinity,
                  btnColor:
                      isDark
                          ? DColors.darkSurfaceSubtle
                          : DColors.lightSurfaceSubtle,
                  textColor:
                      isDark ? DColors.darkInkPrimary : DColors.lightInkPrimary,
                  iconColor:
                      isDark ? DColors.darkInkPrimary : DColors.lightInkPrimary,
                  showBorder: true,
                  onTap:
                      () => Navigator.pop(
                        sheetContext,
                        CategoryPickerAction.manage,
                      ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _AllCategoriesTile extends StatelessWidget {
  const _AllCategoriesTile({required this.isSelected, required this.onTap});

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DSizes.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? DColors.primary.withValues(alpha: 0.12)
                    : (isDark
                        ? DColors.darkSurfaceSubtle
                        : DColors.lightSurfaceSubtle),
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color:
                  isSelected
                      ? DColors.primary
                      : (isDark ? DColors.darkBorder : DColors.lightBorder),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.category_outlined,
                size: 20,
                color: DColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'All categories',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: DColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCategories extends StatelessWidget {
  const _EmptyCategories({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DSizes.lg),
      child: Column(
        children: [
          Icon(
            categoryIcons.first,
            size: 26,
            color: isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
          ),
          const SizedBox(height: DSizes.sm),
          Text(
            'No categories yet',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            'Create a category first, then assign it to a task.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
