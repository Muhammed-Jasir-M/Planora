import 'package:dedo/features/category/category.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

class CategoryItem extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const CategoryItem({
    super.key,
    required this.category,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = Color(category.color);

    return Container(
      margin: const EdgeInsets.only(bottom: DSizes.sm),
      padding: const EdgeInsets.all(DSizes.sm),
      decoration: BoxDecoration(
        color: categoryColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: DSizes.sm),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            CategoryScreen.categoryIcons[category.iconIndex],
            color: Colors.white,
          ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionIconButton(
              icon: Icons.edit_rounded,
              tooltip: 'Edit Category',
              onPressed: onEdit,
            ),
            const SizedBox(width: DSizes.xs),
            _ActionIconButton(
              icon: Icons.delete_outline_rounded,
              tooltip: 'Delete Category',
              onPressed: () async {
                final confirm = await DHelperFunctions.showConfirmDialog(
                  context: context,
                  title: 'Confirm Delete',
                  message: 'Are you sure you want to delete this category?',
                  confirmText: 'Delete',
                  isDestructive: true,
                );
                if (confirm) {
                  onDelete();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}
