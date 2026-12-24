import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/button.dart';

/// Shared sort order options for Notes and Quick Lists.
enum ItemSortOrder {
  manual('Manual'),
  newest('Newest'),
  oldest('Oldest'),
  titleAsc('Title A–Z');

  const ItemSortOrder(this.label);

  final String label;
}

/// Filter and sort selection for Notes and Quick Lists.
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

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DSizes.md,
        DSizes.xs,
        DSizes.md,
        DSizes.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Filter & Sort',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (_selection.hasActiveFilters)
                TextButton(
                  onPressed: () {
                    _update(const ItemFilterSortSelection());
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
            ],
          ),
          const SizedBox(height: DSizes.sm),
          Text(
            'Sort by',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: secondaryInk),
          ),
          const SizedBox(height: DSizes.xs),
          Wrap(
            spacing: DSizes.xs,
            runSpacing: DSizes.xs,
            children: ItemSortOrder.values.map((order) {
              final selected = _selection.sortOrder == order;
              return ChoiceChip(
                label: Text(order.label),
                selected: selected,
                onSelected: (_) =>
                    _update(_selection.copyWith(sortOrder: order)),
              );
            }).toList(),
          ),
          if (widget.categories.isNotEmpty) ...[
            const SizedBox(height: DSizes.md),
            Text(
              'Category',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: secondaryInk),
            ),
            const SizedBox(height: DSizes.xs),
            Wrap(
              spacing: DSizes.xs,
              runSpacing: DSizes.xs,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selection.categoryId == null,
                  onSelected: (_) =>
                      _update(_selection.copyWith(clearCategory: true)),
                ),
                ...widget.categories.map((cat) {
                  final selected = _selection.categoryId == cat.id;
                  return ChoiceChip(
                    avatar: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Color(cat.color),
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: Text(cat.name),
                    selected: selected,
                    onSelected: (_) =>
                        _update(_selection.copyWith(categoryId: cat.id)),
                  );
                }),
              ],
            ),
          ],
          const SizedBox(height: DSizes.lg),
          DButton(
            btnTitle: 'Done',
            width: double.infinity,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
