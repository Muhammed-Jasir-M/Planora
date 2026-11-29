import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/features/category/category.dart';
import 'package:flutter/material.dart';

/// Tactile category tile adhering to Finora's Hybrid Modern Editorial design system.
class CategoryItem extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final int taskCount;

  const CategoryItem({
    super.key,
    required this.category,
    required this.onDelete,
    required this.onEdit,
    this.taskCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final categoryColor = Color(category.color);
    final iconIndex = category.iconIndex.clamp(
      0,
      CategoryScreen.categoryIcons.length - 1,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: DSizes.sm),
      padding: const EdgeInsets.all(DSizes.sm),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
        boxShadow:
            isDark
                ? null
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: DSizes.xs),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: categoryColor.withValues(alpha: isDark ? 0.22 : 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: categoryColor.withValues(alpha: 0.4),
              width: 1.0,
            ),
          ),
          child: Icon(
            CategoryScreen.categoryIcons[iconIndex],
            color: categoryColor,
            size: 19,
          ),
        ),
        title: Text(
          category.name,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '$taskCount ${taskCount == 1 ? 'task' : 'tasks'}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color:
                isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                Icons.edit_outlined,
                size: 20,
                color:
                    isDark
                        ? DColors.darkInkSecondary
                        : DColors.lightInkSecondary,
              ),
              tooltip: 'Edit Category',
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: DColors.terracotta,
              ),
              tooltip: 'Delete Category',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
