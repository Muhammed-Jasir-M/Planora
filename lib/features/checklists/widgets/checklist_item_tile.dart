import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/checklist_item_model.dart';

/// Compact single-row item tile for Quick List details.
///
/// Tapping the row toggles completion; pencil button opens edit; drag handle
/// supports reordering.
class DChecklistItemTile extends StatelessWidget {
  const DChecklistItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.itemNumber,
    this.reorderIndex,
    this.category,
  });

  final ChecklistItemModel item;
  final CategoryModel? category;
  final int? itemNumber;
  final int? reorderIndex;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context).textTheme;
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final accent = category == null ? DColors.primary : Color(category!.color);
    final titleColor = item.isChecked
        ? secondaryInk
        : (isDark ? DColors.darkInkPrimary : DColors.lightInkPrimary);
    final qtyText = item.formattedQuantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onToggle();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
            child: Row(
              children: [
                if (reorderIndex != null) ...[
                  ReorderableDragStartListener(
                    index: reorderIndex!,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        size: 18,
                        color: secondaryInk,
                      ),
                    ),
                  ),
                ],
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.isChecked
                        ? DColors.forestSage
                        : Colors.transparent,
                    border: Border.all(
                      color: item.isChecked ? DColors.forestSage : accent,
                      width: 1.8,
                    ),
                  ),
                  child: item.isChecked
                      ? const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                if (itemNumber != null) ...[
                  Text(
                    '$itemNumber.',
                    style: theme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: secondaryInk,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                      decoration: item.isChecked
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
                if (qtyText.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusSm + 2,
                      ),
                    ),
                    child: Text(
                      qtyText,
                      style: theme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Edit item',
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 17,
                    color: secondaryInk,
                  ),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 28,
                  ),
                  splashRadius: 15,
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Remove item',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 17,
                    color: DColors.terracotta,
                  ),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(
                    width: 28,
                    height: 28,
                  ),
                  splashRadius: 15,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
