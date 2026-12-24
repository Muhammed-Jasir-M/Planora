import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/checklist_model.dart';

/// Redesigned editorial card for a reusable quick list.
///
/// Supports both list mode (with individual Pin & Delete buttons) and uniform
/// 2-column grid mode (with colored pin icon and compact item previews).
class DChecklistCard extends StatelessWidget {
  const DChecklistCard({
    super.key,
    required this.checklist,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
    this.onLongPress,
    this.onEdit,
    this.category,
    this.isGrid = false,
    this.isSelected = false,
  });

  final ChecklistModel checklist;
  final CategoryModel? category;
  final bool isGrid;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context).textTheme;
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final accent = Color(checklist.color);
    final categoryColor = category == null
        ? DColors.primary
        : Color(category!.color);

    final unchecked = checklist.items.where((item) => !item.isChecked).toList();
    final previewItems = unchecked.take(isGrid ? 2 : 3).toList();

    return Container(
      margin: isGrid
          ? EdgeInsets.zero
          : const EdgeInsets.only(bottom: DSizes.sm),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isSelected
              ? DColors.primary
              : accent.withValues(alpha: isDark ? 0.25 : 0.20),
          width: isSelected ? 2.0 : DSizes.hairlineBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: isGrid ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        checklist.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (checklist.isPinned) ...[
                      const SizedBox(width: DSizes.xs),
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.push_pin_rounded,
                          size: 15,
                          color: DColors.warmAmber,
                        ),
                      ),
                    ],
                  ],
                ),
                if (checklist.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    checklist.note.trim(),
                    maxLines: isGrid ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodySmall?.copyWith(
                      color: secondaryInk,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (previewItems.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  for (final item in previewItems)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        children: [
                          Icon(
                            Icons.radio_button_unchecked_rounded,
                            size: 12,
                            color: accent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.formattedQuantity.isNotEmpty
                                  ? '${item.title} (${item.formattedQuantity})'
                                  : item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (unchecked.length > previewItems.length)
                    Text(
                      '+${unchecked.length - previewItems.length} more',
                      style: theme.labelSmall?.copyWith(color: secondaryInk),
                    ),
                ] else if (checklist.items.isEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'No items yet',
                    style: theme.bodySmall?.copyWith(color: secondaryInk),
                  ),
                ] else ...[
                  const SizedBox(height: 6),
                  Text(
                    'All items checked',
                    style: theme.bodySmall?.copyWith(
                      color: DColors.forestSage,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (isGrid) const SizedBox(height: 2),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (category != null)
                      _MetaPill(
                        icon:
                            categoryIcons[category!.iconIndex.clamp(
                                  0,
                                  categoryIcons.length - 1,
                                )]
                                .data,
                        iconSize: 9,
                        label: category!.name,
                        color: categoryColor,
                        background: categoryColor.withValues(alpha: 0.12),
                      ),
                    _MetaPill(
                      icon: Icons.checklist_rounded,
                      label:
                          '${checklist.checkedCount}/${checklist.totalCount}',
                      color: checklist.isComplete ? DColors.forestSage : accent,
                      background:
                          (checklist.isComplete ? DColors.forestSage : accent)
                              .withValues(alpha: 0.12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    this.iconSize = 12,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(DSizes.borderRadiusSm + 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
