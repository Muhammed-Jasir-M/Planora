import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/checklist_model.dart';
import 'package:planora/features/checklists/bloc/checklists_bloc.dart';
import 'package:planora/features/checklists/checklist_detail.dart';
import 'package:planora/features/checklists/widgets/checklist_card.dart';
import 'package:planora/features/checklists/widgets/checklist_form_sheet.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/color_picker_modal.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/item_filter_sort_sheet.dart';
import 'package:planora/shared/widgets/sheet_option_card.dart';
import 'package:planora/shared/widgets/masonry_two_column.dart';
import 'package:planora/shared/widgets/section_heading.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';

enum _ChecklistsViewMode { list, grid }

/// Dedicated overview for reusable shopping / quick checklist lists with
/// Keep-style masonry grid, multi-select AppBar, swipe actions, reorder, and filter/sort.
class ChecklistsScreen extends StatefulWidget {
  const ChecklistsScreen({super.key, required this.categories});

  final List<CategoryModel> categories;

  @override
  State<ChecklistsScreen> createState() => _ChecklistsScreenState();
}

class _ChecklistsScreenState extends State<ChecklistsScreen> {
  static const String _orderKey = 'checklists_order_ids';

  final _searchController = TextEditingController();
  final _box = GetStorage();

  String _query = '';
  bool _isSearchVisible = false;
  _ChecklistsViewMode _viewMode = _ChecklistsViewMode.grid;
  ItemFilterSortSelection _filterSort = const ItemFilterSortSelection();
  final Set<int> _selectedIds = <int>{};
  List<ChecklistModel> _latestLists = const <ChecklistModel>[];

  bool get _isSelecting => _selectedIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    context.read<ChecklistsBloc>().add(const LoadChecklists());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<int> _savedOrder() {
    final raw = _box.read<List<dynamic>>(_orderKey);
    if (raw == null) return const <int>[];
    return raw.map((e) => int.tryParse('$e')).whereType<int>().toList();
  }

  void _saveOrder(List<ChecklistModel> ordered) {
    final ids = ordered.map((l) => l.id).whereType<int>().toList();
    _box.write(_orderKey, ids);
  }

  List<ChecklistModel> _filteredAndSorted(List<ChecklistModel> lists) {
    final q = _query.trim().toLowerCase();
    final filtered = lists.where((l) {
      if (_filterSort.categoryId != null &&
          l.categoryId != _filterSort.categoryId) {
        return false;
      }
      if (q.isEmpty) return true;
      if (l.title.toLowerCase().contains(q)) return true;
      if (l.note.toLowerCase().contains(q)) return true;
      if (l.items.any((i) => i.title.toLowerCase().contains(q))) return true;
      final cat = _categoryFor(l.categoryId);
      return cat != null && cat.name.toLowerCase().contains(q);
    }).toList();

    switch (_filterSort.sortOrder) {
      case ItemSortOrder.manual:
        final order = _savedOrder();
        if (order.isNotEmpty) {
          final rank = <int, int>{
            for (var i = 0; i < order.length; i++) order[i]: i,
          };
          filtered.sort((a, b) {
            final ra = a.id != null ? (rank[a.id!] ?? 999999) : 999999;
            final rb = b.id != null ? (rank[b.id!] ?? 999999) : 999999;
            if (ra != rb) return ra.compareTo(rb);
            return b.updatedAt.compareTo(a.updatedAt);
          });
        }
      case ItemSortOrder.newest:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case ItemSortOrder.oldest:
        filtered.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
      case ItemSortOrder.titleAsc:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }

    return filtered;
  }

  CategoryModel? _categoryFor(String? id) {
    final matches = widget.categories.where((c) => c.id == id).toList();
    return matches.isEmpty ? null : matches.first;
  }

  Future<void> _openForm({ChecklistModel? checklist}) async {
    final saved = await showChecklistFormSheet(
      context,
      categories: widget.categories,
      checklist: checklist,
    );
    if (saved == null || !mounted) return;

    final bloc = context.read<ChecklistsBloc>();
    if (saved.id == null) {
      bloc.add(AddChecklist(saved));
    } else {
      bloc.add(UpdateChecklist(saved));
    }
  }

  Future<void> _confirmDelete(ChecklistModel checklist) async {
    final id = checklist.id;
    if (id == null) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete this list?',
      message: '"${checklist.title}" and all of its items will be removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && mounted) {
      context.read<ChecklistsBloc>().add(DeleteChecklist(id));
    }
  }

  void _openDetail(ChecklistModel checklist) {
    final id = checklist.id;
    if (id == null) return;
    DHelperFunctions.navigateToScreen(
      context,
      ChecklistDetailScreen(checklistId: id, categories: widget.categories),
    );
  }

  void _toggleSelection(ChecklistModel checklist) {
    final id = checklist.id;
    if (id == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  List<ChecklistModel> _selectedListsFrom(List<ChecklistModel> all) =>
      all.where((l) => l.id != null && _selectedIds.contains(l.id)).toList();

  void _pinSelected(List<ChecklistModel> selected) {
    if (selected.isEmpty) return;
    final bloc = context.read<ChecklistsBloc>();
    final shouldPin = selected.any((l) => !l.isPinned);
    for (final l in selected) {
      if (l.isPinned != shouldPin) {
        bloc.add(
          UpdateChecklist(
            l.copyWith(
              isPinned: shouldPin,
              updatedAt: DateTime.now().toIso8601String(),
            ),
          ),
        );
      }
    }
    setState(_selectedIds.clear);
  }

  Future<void> _recolorSelected(List<ChecklistModel> selected) async {
    if (selected.isEmpty) return;
    final picked = await DColorPickerModal.show(
      context: context,
      initialColor: Color(selected.first.color),
    );
    if (picked == null || !mounted) return;
    final bloc = context.read<ChecklistsBloc>();
    final nowIso = DateTime.now().toIso8601String();
    for (final l in selected) {
      bloc.add(
        UpdateChecklist(
          l.copyWith(color: picked.toARGB32(), updatedAt: nowIso),
        ),
      );
    }
    setState(_selectedIds.clear);
  }

  Future<void> _categorizeSelected(List<ChecklistModel> selected) async {
    if (selected.isEmpty) return;
    final result = await showCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedCategory: _categoryFor(selected.first.categoryId),
      allowAllOption: true,
      title: 'Select category',
    );
    if (result == null || !mounted) return;
    final bloc = context.read<ChecklistsBloc>();
    final nowIso = DateTime.now().toIso8601String();
    for (final l in selected) {
      bloc.add(
        UpdateChecklist(
          result == CategoryPickerAction.all
              ? l.copyWith(categoryId: null, updatedAt: nowIso)
              : l.copyWith(
                  categoryId: (result as CategoryModel).id,
                  updatedAt: nowIso,
                ),
        ),
      );
    }
    setState(_selectedIds.clear);
  }

  void _duplicateSelected(List<ChecklistModel> selected) {
    final bloc = context.read<ChecklistsBloc>();
    for (final l in selected) {
      bloc.add(DuplicateChecklist(l));
    }
    setState(_selectedIds.clear);
  }

  Future<void> _deleteSelected(List<ChecklistModel> selected) async {
    if (selected.isEmpty) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete ${selected.length} lists?',
      message: 'Selected lists and their items will be permanently removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    final bloc = context.read<ChecklistsBloc>();
    for (final l in selected) {
      if (l.id != null) bloc.add(DeleteChecklist(l.id!));
    }
    setState(_selectedIds.clear);
  }

  Widget _searchField() {
    final isDark = DHelperFunctions.isDarkMode(context);
    return TextField(
      controller: _searchController,
      autofocus: true,
      onChanged: (value) => setState(() => _query = value),
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Search quick lists or items...',
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: DSizes.iconMd,
          color: isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
        ),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, size: DSizes.iconSm),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
        isDense: true,
        filled: true,
        fillColor: isDark ? DColors.cardDark : DColors.cardLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
          borderSide: BorderSide(
            color: isDark ? DColors.darkBorder : DColors.lightBorder,
            width: DSizes.hairlineBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
          borderSide: BorderSide(
            color: isDark ? DColors.darkBorder : DColors.lightBorder,
            width: DSizes.hairlineBorder,
          ),
        ),
      ),
    );
  }

  List<Widget> _listSlivers(
    List<ChecklistModel> lists, {
    required bool isGrid,
  }) {
    if (isGrid) {
      return [
        SliverToBoxAdapter(
          child: DMasonryTwoColumn(
            children: [for (final list in lists) _card(list, isGrid: true)],
          ),
        ),
      ];
    }
    return [
      SliverList.builder(
        itemCount: lists.length,
        itemBuilder: (context, index) => _card(lists[index], isGrid: false),
      ),
    ];
  }

  Widget _content(List<ChecklistModel> lists) {
    final isFiltered = _query.trim().isNotEmpty || _filterSort.hasActiveFilters;
    if (lists.isEmpty) {
      return DEmptyState(
        icon: isFiltered ? Icons.search_off_rounded : Icons.checklist_rounded,
        title: isFiltered ? 'No matching lists' : 'No quick lists yet',
        subtitle: isFiltered
            ? 'Try a different search, category, or sort option.'
            : 'Create a reusable list for groceries, packing, or anything you check off again and again.',
        actionLabel: isFiltered ? 'Clear filters' : 'Create list',
        onAction: isFiltered
            ? () {
                _searchController.clear();
                setState(() {
                  _query = '';
                  _filterSort = const ItemFilterSortSelection();
                });
              }
            : () => _openForm(),
      );
    }

    final pinned = lists.where((list) => list.isPinned).toList();
    final others = lists.where((list) => !list.isPinned).toList();
    final isGrid = _viewMode == _ChecklistsViewMode.grid;

    return Padding(
      padding: const EdgeInsets.only(top: DSizes.xs),
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<ChecklistsBloc>().add(const LoadChecklists());
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (pinned.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: DSizes.xs),
                  child: DSectionHeading(
                    title: 'Pinned',
                    showActionbutton: false,
                  ),
                ),
              ),
              ..._listSlivers(pinned, isGrid: isGrid),
              const SliverToBoxAdapter(child: SizedBox(height: DSizes.md)),
            ],
            if (others.isNotEmpty) ...[
              if (pinned.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: DSizes.xs),
                    child: DSectionHeading(
                      title: 'All lists',
                      showActionbutton: false,
                    ),
                  ),
                ),
              ..._listSlivers(others, isGrid: isGrid),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: DSizes.md)),
          ],
        ),
      ),
    );
  }

  Widget _card(ChecklistModel checklist, {required bool isGrid}) {
    final id = checklist.id;
    final selected = id != null && _selectedIds.contains(id);
    final canDragSelected = _selectedIds.length == 1 && selected;

    final baseCard = DChecklistCard(
      checklist: checklist,
      category: _categoryFor(checklist.categoryId),
      isGrid: isGrid,
      isSelected: selected,
      onTap: () {
        if (_isSelecting) {
          _toggleSelection(checklist);
        } else {
          _openDetail(checklist);
        }
      },
      onLongPress: canDragSelected ? null : () => _toggleSelection(checklist),
      onEdit: () => _openForm(checklist: checklist),
      onTogglePin: () {
        if (id != null) {
          context.read<ChecklistsBloc>().add(ToggleChecklistPin(id));
        }
      },
      onDelete: () => _confirmDelete(checklist),
    );

    if (_isSelecting && id != null) {
      return DragTarget<int>(
        onWillAcceptWithDetails: (details) => details.data != id,
        onAcceptWithDetails: (details) => _reorderListsById(details.data, id),
        builder: (context, candidateData, _) {
          final isDropTarget = candidateData.isNotEmpty;
          final targetCard = isDropTarget
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(DSizes.cardRadius),
                    border: Border.all(color: DColors.primary, width: 2),
                  ),
                  child: baseCard,
                )
              : baseCard;
          if (canDragSelected) {
            return LongPressDraggable<int>(
              data: id,
              delay: const Duration(milliseconds: 220),
              hapticFeedbackOnStart: true,
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: 220,
                  child: Opacity(opacity: 0.85, child: baseCard),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: baseCard),
              child: targetCard,
            );
          }
          return targetCard;
        },
      );
    }

    if (isGrid || id == null) return baseCard;

    return Dismissible(
      key: ValueKey('checklist_swipe_$id'),
      background: Container(
        margin: const EdgeInsets.only(bottom: DSizes.sm),
        padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
        decoration: BoxDecoration(
          color: DColors.primary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
        ),
        alignment: Alignment.centerLeft,
        child: Icon(
          checklist.isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
          color: DColors.primary,
        ),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: DSizes.sm),
        padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
        decoration: BoxDecoration(
          color: DColors.terracotta.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(
          Icons.delete_outline_rounded,
          color: DColors.terracotta,
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          context.read<ChecklistsBloc>().add(ToggleChecklistPin(id));
          return false;
        }
        await _confirmDelete(checklist);
        return false;
      },
      child: baseCard,
    );
  }

  void _reorderListsById(int draggedId, int targetId) {
    final current = _filteredAndSorted(_latestLists);
    final oldIndex = current.indexWhere((l) => l.id == draggedId);
    final newIndex = current.indexWhere((l) => l.id == targetId);
    if (oldIndex == -1 || newIndex == -1) return;
    final moved = current.removeAt(oldIndex);
    current.insert(newIndex, moved);
    _saveOrder(current);
    setState(() {
      _filterSort = _filterSort.copyWith(sortOrder: ItemSortOrder.manual);
    });
  }

  void _moveSelectedByStep(int listId, int delta) {
    final current = _filteredAndSorted(_latestLists);
    final oldIndex = current.indexWhere((l) => l.id == listId);
    if (oldIndex == -1) return;
    final newIndex = (oldIndex + delta).clamp(0, current.length - 1);
    if (newIndex == oldIndex) return;
    final moved = current.removeAt(oldIndex);
    current.insert(newIndex, moved);
    _saveOrder(current);
    setState(() {
      _filterSort = _filterSort.copyWith(sortOrder: ItemSortOrder.manual);
    });
  }

  Future<void> _openSelectionMoreSheet(List<ChecklistModel> selected) async {
    final visibleLists = _filteredAndSorted(_latestLists);
    final singleId = selected.length == 1 ? selected.first.id : null;
    final singleIndex = singleId == null
        ? -1
        : visibleLists.indexWhere((l) => l.id == singleId);
    final canMove = visibleLists.length > 1 && singleIndex != -1;
    await showAppSheet<void>(
      context: context,
      builder: (ctx) => DSheetBody(
        title: '${selected.length} Selected',
        subtitle: 'Choose an action for selected lists',
        scrollable: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSheetOptionCard(
              icon: Icons.label_outline_rounded,
              iconColor: DColors.primary,
              title: 'Change category',
              subtitle: 'Assign a category to selected lists',
              onTap: () {
                Navigator.pop(ctx);
                _categorizeSelected(selected);
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.copy_rounded,
              iconColor: DColors.indigoAccent,
              title: 'Duplicate',
              subtitle: 'Create a copy of selected lists',
              onTap: () {
                Navigator.pop(ctx);
                _duplicateSelected(selected);
              },
            ),
            if (canMove && singleIndex > 0) ...[
              const SizedBox(height: DSizes.sm),
              DSheetOptionCard(
                icon: Icons.arrow_upward_rounded,
                iconColor: DColors.primary,
                title: 'Move earlier',
                subtitle: 'Shift this list one position earlier',
                onTap: () {
                  Navigator.pop(ctx);
                  _moveSelectedByStep(singleId!, -1);
                },
              ),
            ],
            if (canMove && singleIndex < visibleLists.length - 1) ...[
              const SizedBox(height: DSizes.sm),
              DSheetOptionCard(
                icon: Icons.arrow_downward_rounded,
                iconColor: DColors.primary,
                title: 'Move later',
                subtitle: 'Shift this list one position later',
                onTap: () {
                  Navigator.pop(ctx);
                  _moveSelectedByStep(singleId!, 1);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(List<ChecklistModel> allLists) {
    if (_isSelecting) {
      final selected = _selectedListsFrom(allLists);
      final anyUnpinned = selected.any((l) => !l.isPinned);
      return DAppBar(
        leadingIcon: Icons.close_rounded,
        leadingOnPressed: () => setState(_selectedIds.clear),
        title: Text('${_selectedIds.length}'),
        actions: [
          IconButton(
            tooltip: anyUnpinned ? 'Pin' : 'Unpin',
            icon: Icon(
              anyUnpinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
            ),
            onPressed: () => _pinSelected(selected),
          ),
          IconButton(
            tooltip: 'Color',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _recolorSelected(selected),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: DColors.terracotta,
            ),
            onPressed: () => _deleteSelected(selected),
          ),
          IconButton(
            tooltip: 'More actions',
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => _openSelectionMoreSheet(selected),
          ),
        ],
      );
    }

    return tabScreenAppBar(
      context,
      title: 'Quick Lists',
      showBackArrow: true,
      actions: [
        IconButton(
          tooltip: _isSearchVisible ? 'Hide search' : 'Search quick lists',
          onPressed: () {
            setState(() {
              _isSearchVisible = !_isSearchVisible;
              if (!_isSearchVisible) {
                _searchController.clear();
                _query = '';
              }
            });
          },
          icon: Icon(
            _isSearchVisible ? Icons.search_rounded : Icons.search_outlined,
            color: _isSearchVisible ? DColors.primary : null,
          ),
        ),
        IconButton(
          tooltip: 'Filter & sort',
          onPressed: () => showItemFilterSortSheet(
            context,
            current: _filterSort,
            categories: widget.categories,
            onChanged: (next) => setState(() => _filterSort = next),
          ),
          icon: Badge(
            isLabelVisible: _filterSort.hasActiveFilters,
            smallSize: 8,
            child: const Icon(Icons.tune_rounded),
          ),
        ),
        IconButton(
          tooltip: _viewMode == _ChecklistsViewMode.grid
              ? 'Switch to list view'
              : 'Switch to grid view',
          onPressed: () {
            setState(() {
              _viewMode = _viewMode == _ChecklistsViewMode.grid
                  ? _ChecklistsViewMode.list
                  : _ChecklistsViewMode.grid;
            });
          },
          icon: Icon(
            _viewMode == _ChecklistsViewMode.grid
                ? Icons.view_list_rounded
                : Icons.grid_view_rounded,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChecklistsBloc, ChecklistsState>(
      listenWhen: (previous, current) =>
          current is ChecklistsError || current is ChecklistsSuccess,
      listener: (context, state) {
        if (state is ChecklistsError) {
          DHelperFunctions.showSnackBar(
            title: 'Quick Lists',
            message: state.message,
            icon: Icons.error_outline_rounded,
            context: context,
            bgColor: DColors.terracotta,
          );
        } else if (state is ChecklistsSuccess) {
          DHelperFunctions.showSnackBar(
            title: 'Quick Lists',
            message: state.message,
            icon: Icons.check_circle_outline_rounded,
            context: context,
            bgColor: DColors.forestSage,
          );
        }
      },
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final lists = state is ChecklistsLoaded
            ? state.checklists
            : state is ChecklistsSuccess
            ? state.checklists
            : const <ChecklistModel>[];
        _latestLists = lists;

        return PopScope(
          canPop: !_isSelecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _isSelecting) {
              setState(_selectedIds.clear);
            }
          },
          child: Scaffold(
            appBar: _buildAppBar(lists),
            body: (state is ChecklistsInitial || state is ChecklistsLoading)
                ? const _ChecklistsSkeleton()
                : state is ChecklistsError
                ? DEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load quick lists',
                    subtitle: state.message,
                    actionLabel: 'Try again',
                    onAction: () => context.read<ChecklistsBloc>().add(
                      const LoadChecklists(),
                    ),
                  )
                : SafeArea(
                    child: Column(
                      children: [
                        if (_isSearchVisible)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              DSizes.defaultSpace,
                              DSizes.sm,
                              DSizes.defaultSpace,
                              DSizes.xs,
                            ),
                            child: _searchField(),
                          ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: DSizes.defaultSpace,
                            ),
                            child: _content(_filteredAndSorted(lists)),
                          ),
                        ),
                      ],
                    ),
                  ),
            bottomNavigationBar: _isSelecting
                ? null
                : SafeArea(
                    minimum: const EdgeInsets.fromLTRB(
                      DSizes.defaultSpace,
                      DSizes.sm,
                      DSizes.defaultSpace,
                      DSizes.md,
                    ),
                    child: DButton(
                      btnTitle: 'New list',
                      icon: Icons.add_rounded,
                      width: double.infinity,
                      onTap: () => _openForm(),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _ChecklistsSkeleton extends StatelessWidget {
  const _ChecklistsSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    return DShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.sm,
          DSizes.defaultSpace,
          DSizes.defaultSpace,
        ),
        itemCount: 4,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(bottom: DSizes.sm),
          padding: const EdgeInsets.all(DSizes.md),
          decoration: BoxDecoration(
            color: isDark ? DColors.cardDark : DColors.cardLight,
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color: isDark ? DColors.darkBorder : DColors.lightBorder,
              width: DSizes.hairlineBorder,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DSkeletonBox(
                width: DSizes.buttonWidth + DSizes.sm,
                height: DSizes.iconXs,
              ),
              SizedBox(height: DSizes.sm),
              DSkeletonBox(height: DSizes.sm),
              SizedBox(height: DSizes.xs),
              DSkeletonBox(width: DSizes.buttonWidth * 1.5, height: DSizes.sm),
            ],
          ),
        ),
      ),
    );
  }
}
