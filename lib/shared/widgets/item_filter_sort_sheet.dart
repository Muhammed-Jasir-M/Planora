import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// Shared sort order options for Notes, Secret Vault, and Quick Lists.
enum ItemSortOrder {
  manual('Manual'),
  newest('Newest'),
  oldest('Oldest'),
  titleAsc('Title A–Z');

  const ItemSortOrder(this.label);

  final String label;
}

/// Filter and sort selection for Notes, Secret Vault, and Quick Lists.
class ItemFilterSortSelection {
  const ItemFilterSortSelection({
    this.categoryId,
    this.sortOrder = ItemSortOrder.manual,
  });

  final String? categoryId;
  final ItemSortOrder sortOrder;

  bool get hasActiveFilters =>
      categoryId != null || sortOrder != ItemSortOrder.manual;

  ItemFilterSortSelection copyWith({
    String? categoryId,
    bool clearCategory = false,
    ItemSortOrder? sortOrder,
  }) {
    return ItemFilterSortSelection(
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

/// Opens a modal bottom sheet for filtering by category and sorting items.
Future<void> showItemFilterSortSheet(
  BuildContext context, {
  required ItemFilterSortSelection current,
  required List<CategoryModel> categories,
  required ValueChanged<ItemFilterSortSelection> onChanged,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (ctx) => _ItemFilterSortContent(
      initial: current,
      categories: categories,
      onChanged: onChanged,
    ),
  );
}

class _ItemFilterSortContent extends StatefulWidget {
  const _ItemFilterSortContent({
    required this.initial,
    required this.categories,
    required this.onChanged,
  });

  final ItemFilterSortSelection initial;
  final List<CategoryModel> categories;
  final ValueChanged<ItemFilterSortSelection> onChanged;

  @override
  State<_ItemFilterSortContent> createState() => _ItemFilterSortContentState();
}

class _ItemFilterSortContentState extends State<_ItemFilterSortContent> {
  late ItemFilterSortSelection _selection;

  @override
  void initState() {
    super.initState();
    _selection = widget.initial;
  }

  void _update(ItemFilterSortSelection next) {
    setState(() => _selection = next);
    widget.onChanged(next);
  }

  CategoryModel? get _selectedCategory {
    if (_selection.categoryId == null) return null;
    for (final cat in widget.categories) {
      if (cat.id == _selection.categoryId) return cat;
    }
    return null;
  }

  Future<void> _openCategoryPicker() async {
    final result = await showCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedCategory: _selectedCategory,
      allowAllOption: true,
      title: 'Filter by category',
    );
    if (!mounted) return;
    if (result == CategoryPickerAction.all) {
      _update(_selection.copyWith(clearCategory: true));
    } else if (result is CategoryModel) {
      _update(_selection.copyWith(categoryId: result.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final selectedCategory = _selectedCategory;
    final iconIndex = selectedCategory == null
        ? 0
        : selectedCategory.iconIndex.clamp(0, categoryIcons.length - 1);

    return DSheetBody(
      title: 'Filter & Sort',
      icon: _selection.hasActiveFilters ? null : Icons.tune_rounded,
      trailing: _selection.hasActiveFilters
          ? TextButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                _update(const ItemFilterSortSelection());
              },
              icon: const Icon(Icons.restart_alt_rounded, size: 16),
              label: const Text('Reset all'),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.categories.isNotEmpty) ...[
            DTextFormField(
              title: 'Category',
              hintText: 'All categories',
              prefixIcon: selectedCategory == null
                  ? Icons.category_outlined
                  : categoryIcons[iconIndex].data,
              readOnly: true,
              onTap: _openCategoryPicker,
              suffixWidget: selectedCategory == null
                  ? const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Icon(Icons.chevron_right_rounded, size: 20),
                    )
                  : IconButton(
                      tooltip: 'Clear category',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () =>
                          _update(_selection.copyWith(clearCategory: true)),
                    ),
            ),
            const SizedBox(height: DSizes.md),
          ],
          Text(
            'Sort by',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: secondaryInk,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: DSizes.sm),
          Wrap(
            spacing: DSizes.sm,
            runSpacing: DSizes.sm,
            children: ItemSortOrder.values.map((order) {
              return DOptionChip(
                label: order.label,
                selected: _selection.sortOrder == order,
                onTap: () {
                  HapticFeedback.selectionClick();
                  _update(_selection.copyWith(sortOrder: order));
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
