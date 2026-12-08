import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/checklist_item_model.dart';
import 'package:planora/data/models/checklist_model.dart';
import 'package:planora/features/checklists/bloc/checklists_bloc.dart';
import 'package:planora/features/checklists/widgets/checklist_form_sheet.dart';
import 'package:planora/features/checklists/widgets/checklist_item_form_sheet.dart';
import 'package:planora/features/checklists/widgets/checklist_item_tile.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';

/// Detail screen for one reusable quick list.
///
/// Items can be checked off instantly; checked items sink to the bottom because
/// the repository orders them after unchecked items.
class ChecklistDetailScreen extends StatefulWidget {
  const ChecklistDetailScreen({
    super.key,
    required this.checklistId,
    required this.categories,
  });

  final int checklistId;
  final List<CategoryModel> categories;

  @override
  State<ChecklistDetailScreen> createState() => _ChecklistDetailScreenState();
}

class _ChecklistDetailScreenState extends State<ChecklistDetailScreen> {
  bool _isHeaderExpanded = true;

  @override
  void initState() {
    super.initState();
    context.read<ChecklistsBloc>().add(const LoadChecklists());
  }

  CategoryModel? _categoryFor(String? id) {
    final matches = widget.categories.where((c) => c.id == id).toList();
    return matches.isEmpty ? null : matches.first;
  }

  ChecklistModel? _find(ChecklistsState state) {
    final lists = state is ChecklistsLoaded
        ? state.checklists
        : state is ChecklistsSuccess
        ? state.checklists
        : const <ChecklistModel>[];
    for (final checklist in lists) {
      if (checklist.id == widget.checklistId) return checklist;
    }
    return null;
  }

  List<String> _existingGroups(ChecklistModel checklist) {
    final seen = <String>{};
    final groups = <String>[];
    for (final item in checklist.items) {
      final group = item.groupName.trim();
      if (group.isNotEmpty && seen.add(group)) {
        groups.add(group);
      }
    }
    return groups;
  }

  Future<void> _addItem(ChecklistModel checklist) async {
    final id = checklist.id;
    if (id == null) return;
    final bloc = context.read<ChecklistsBloc>();
    final item = await showChecklistItemFormSheet(
      context,
      checklistId: id,
      categories: widget.categories,
      existingGroups: _existingGroups(checklist),
      onAddAnother: (newItem) => bloc.add(AddChecklistItem(newItem)),
    );
    if (item == null || !mounted) return;
    bloc.add(AddChecklistItem(item));
  }

  Future<void> _editItem(
    ChecklistModel checklist,
    ChecklistItemModel item,
  ) async {
    final checklistId = item.checklistId;
    if (checklistId == null) return;
    final updated = await showChecklistItemFormSheet(
      context,
      checklistId: checklistId,
      categories: widget.categories,
      existingGroups: _existingGroups(checklist),
      item: item,
    );
    if (updated == null || !mounted) return;
    context.read<ChecklistsBloc>().add(UpdateChecklistItem(updated));
  }

  Future<void> _deleteItem(ChecklistItemModel item) async {
    final id = item.id;
    if (id == null) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Remove this item?',
      message: '"${item.title}" will be removed from this list.',
      confirmLabel: 'Remove',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && mounted) {
      context.read<ChecklistsBloc>().add(DeleteChecklistItem(id));
    }
  }

  Future<void> _editList(ChecklistModel checklist) async {
    final updated = await showChecklistFormSheet(
      context,
      categories: widget.categories,
      checklist: checklist,
    );
    if (updated == null || !mounted) return;
    context.read<ChecklistsBloc>().add(UpdateChecklist(updated));
  }

  Future<void> _clearChecked(ChecklistModel checklist) async {
    final id = checklist.id;
    if (id == null || checklist.checkedCount == 0) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Clear checked items?',
      message: '${checklist.checkedCount} checked item(s) will be removed.',
      confirmLabel: 'Clear',
      isDestructive: true,
      icon: Icons.delete_sweep_outlined,
    );
    if (confirmed && mounted) {
      context.read<ChecklistsBloc>().add(ClearCheckedItems(id));
    }
  }

  Future<void> _deleteList(ChecklistModel checklist) async {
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
      Navigator.pop(context);
    }
  }

  Widget _buildBody(ChecklistModel checklist) {
    final hasGroups = checklist.items.any((i) => i.groupName.trim().isNotEmpty);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                DSizes.sm,
                DSizes.defaultSpace,
                DSizes.sm,
              ),
              child: _ProgressHeader(
                checklist: checklist,
                category: _categoryFor(checklist.categoryId),
                isExpanded: _isHeaderExpanded,
                onToggleExpand: () =>
                    setState(() => _isHeaderExpanded = !_isHeaderExpanded),
                onClearChecked: checklist.checkedCount == 0
                    ? null
                    : () => _clearChecked(checklist),
                onUncheckAll: checklist.checkedCount == 0
                    ? null
                    : () => context.read<ChecklistsBloc>().add(
                        UncheckAllItems(checklist.id!),
                      ),
              ),
            ),
          ),
          if (checklist.items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: DEmptyState(
                compact: true,
                icon: Icons.playlist_add_check_rounded,
                title: 'No items yet',
                subtitle: 'Tap Add item below to get started.',
              ),
            )
          else if (hasGroups)
            ..._buildGroupedSlivers(checklist)
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                0,
                DSizes.defaultSpace,
                DSizes.md,
              ),
              sliver: SliverReorderableList(
                itemCount: checklist.items.length,
                onReorderItem: (oldIndex, newIndex) {
                  final listId = checklist.id;
                  if (listId == null) return;
                  context.read<ChecklistsBloc>().add(
                    ReorderChecklistItems(
                      checklistId: listId,
                      oldIndex: oldIndex,
                      newIndex: newIndex,
                    ),
                  );
                },
                itemBuilder: (context, index) {
                  final item = checklist.items[index];
                  return KeyedSubtree(
                    key: ValueKey(item.id ?? 'item_$index'),
                    child: DChecklistItemTile(
                      item: item,
                      reorderIndex: index,
                      category: _categoryFor(item.categoryId),
                      onToggle: () {
                        final id = item.id;
                        if (id != null) {
                          context.read<ChecklistsBloc>().add(
                            ToggleChecklistItem(id),
                          );
                        }
                      },
                      onEdit: () => _editItem(checklist, item),
                      onDelete: () => _deleteItem(item),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedSlivers(ChecklistModel checklist) {
    final grouped = <String, List<ChecklistItemModel>>{};
    final ungrouped = <ChecklistItemModel>[];
    for (final item in checklist.items) {
      final group = item.groupName.trim();
      if (group.isEmpty) {
        ungrouped.add(item);
      } else {
        grouped.putIfAbsent(group, () => []).add(item);
      }
    }
    final sections = <MapEntry<String, List<ChecklistItemModel>>>[
      ...grouped.entries,
      if (ungrouped.isNotEmpty) MapEntry('Other', ungrouped),
    ];

    final isDark = DHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context).textTheme;
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final accent = Color(checklist.color);

    return [
      for (final section in sections) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DSizes.defaultSpace,
              DSizes.sm,
              DSizes.defaultSpace,
              DSizes.xs,
            ),
            child: Row(
              children: [
                Text(
                  section.key,
                  style: theme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(width: DSizes.xs),
                Text(
                  '(${section.value.length})',
                  style: theme.labelMedium?.copyWith(color: secondaryInk),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            0,
            DSizes.defaultSpace,
            DSizes.xs,
          ),
          sliver: SliverList.builder(
            itemCount: section.value.length,
            itemBuilder: (context, index) {
              final item = section.value[index];
              return DChecklistItemTile(
                key: ValueKey(item.id ?? '${section.key}_$index'),
                item: item,
                itemNumber: index + 1,
                category: _categoryFor(item.categoryId),
                onToggle: () {
                  final id = item.id;
                  if (id != null) {
                    context.read<ChecklistsBloc>().add(ToggleChecklistItem(id));
                  }
                },
                onEdit: () => _editItem(checklist, item),
                onDelete: () => _deleteItem(item),
              );
            },
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: DSizes.md)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChecklistsBloc, ChecklistsState>(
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
      child: BlocBuilder<ChecklistsBloc, ChecklistsState>(
        buildWhen: (previous, current) => previous != current,
        builder: (context, state) {
          if (state is ChecklistsInitial || state is ChecklistsLoading) {
            return Scaffold(
              appBar: tabScreenAppBar(
                context,
                title: 'Quick list',
                showBackArrow: true,
              ),
              body: const _DetailSkeleton(),
            );
          }

          if (state is ChecklistsError) {
            return Scaffold(
              appBar: tabScreenAppBar(
                context,
                title: 'Quick list',
                showBackArrow: true,
              ),
              body: DEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load this list',
                subtitle: state.message,
                actionLabel: 'Try again',
                onAction: () =>
                    context.read<ChecklistsBloc>().add(const LoadChecklists()),
              ),
            );
          }

          final checklist = _find(state);
          if (checklist == null) {
            return Scaffold(
              appBar: tabScreenAppBar(
                context,
                title: 'Quick list',
                showBackArrow: true,
              ),
              body: DEmptyState(
                icon: Icons.playlist_remove_rounded,
                title: 'List not found',
                subtitle: 'It may have been deleted or cleared.',
                actionLabel: 'Back to lists',
                onAction: () => Navigator.pop(context),
              ),
            );
          }

          return Scaffold(
            appBar: tabScreenAppBar(
              context,
              title: checklist.title,
              showBackArrow: true,
              actions: [
                IconButton(
                  tooltip: 'Duplicate list',
                  icon: const Icon(Icons.copy_all_rounded),
                  onPressed: () {
                    context.read<ChecklistsBloc>().add(
                      DuplicateChecklist(checklist),
                    );
                  },
                ),
                IconButton(
                  tooltip: checklist.isPinned ? 'Unpin list' : 'Pin list',
                  icon: Icon(
                    checklist.isPinned
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                    color: checklist.isPinned ? DColors.warmAmber : null,
                  ),
                  onPressed: () {
                    final id = checklist.id;
                    if (id != null) {
                      context.read<ChecklistsBloc>().add(
                        ToggleChecklistPin(id),
                      );
                    }
                  },
                ),
              ],
            ),
            body: _buildBody(checklist),
            bottomNavigationBar: SafeArea(
              minimum: const EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                DSizes.xs,
                DSizes.defaultSpace,
                DSizes.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DButton(
                    btnTitle: 'Add item',
                    icon: Icons.add_rounded,
                    width: double.infinity,
                    onTap: () => _addItem(checklist),
                  ),
                  const SizedBox(height: DSizes.xs),
                  Builder(
                    builder: (context) {
                      final isDark = DHelperFunctions.isDarkMode(context);
                      return Row(
                        children: [
                          Expanded(
                            child: DButton(
                              btnTitle: 'Edit',
                              icon: Icons.edit_outlined,
                              width: double.infinity,
                              btnColor: isDark
                                  ? DColors.darkSurfaceSubtle
                                  : DColors.lightSurfaceSubtle,
                              textColor: isDark
                                  ? DColors.darkInkPrimary
                                  : DColors.lightInkPrimary,
                              iconColor: isDark
                                  ? DColors.darkInkPrimary
                                  : DColors.lightInkPrimary,
                              showBorder: true,
                              onTap: () => _editList(checklist),
                            ),
                          ),
                          const SizedBox(width: DSizes.sm),
                          Expanded(
                            child: DButton(
                              btnTitle: 'Delete',
                              icon: Icons.delete_outline_rounded,
                              width: double.infinity,
                              btnColor: DColors.terracotta.withValues(
                                alpha: 0.12,
                              ),
                              textColor: DColors.terracotta,
                              iconColor: DColors.terracotta,
                              onTap: () => _deleteList(checklist),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.checklist,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onClearChecked,
    required this.onUncheckAll,
    this.category,
  });

  final ChecklistModel checklist;
  final CategoryModel? category;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback? onClearChecked;
  final VoidCallback? onUncheckAll;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context).textTheme;
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: DSizes.md,
        vertical: isExpanded ? DSizes.md : DSizes.sm + 2,
      ),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onToggleExpand,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${checklist.checkedCount} of ${checklist.totalCount} done',
                      style: theme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (checklist.isComplete) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DSizes.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: DColors.forestSage.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(
                          DSizes.borderRadiusSm + 2,
                        ),
                      ),
                      child: Text(
                        'Complete',
                        style: theme.labelSmall?.copyWith(
                          color: DColors.forestSage,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: DSizes.xs),
                  ],
                  if (category != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DSizes.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Color(category!.color).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(
                          DSizes.borderRadiusSm,
                        ),
                      ),
                      child: Text(
                        category!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.labelSmall?.copyWith(
                          color: Color(category!.color),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: DSizes.xs),
                  ],
                  Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: secondaryInk,
                  ),
                ],
              ),
            ),
            if (isExpanded) ...[
              if (checklist.note.trim().isNotEmpty) ...[
                const SizedBox(height: DSizes.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DSizes.sm + 2,
                    vertical: DSizes.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? DColors.darkSurfaceSubtle
                        : DColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                    border: Border.all(
                      color: isDark ? DColors.darkBorder : DColors.lightBorder,
                      width: DSizes.hairlineBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notes_rounded,
                        size: 15,
                        color: DColors.primary,
                      ),
                      const SizedBox(width: DSizes.xs),
                      Expanded(
                        child: Text(
                          checklist.note.trim(),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.bodySmall?.copyWith(
                            color: isDark
                                ? DColors.darkInkPrimary
                                : DColors.lightInkPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (checklist.checkedCount > 0) ...[
                const SizedBox(height: DSizes.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onClearChecked,
                        icon: const Icon(Icons.delete_sweep_outlined, size: 15),
                        label: const Text('Clear checked'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DColors.terracotta,
                          backgroundColor: DColors.terracotta.withValues(
                            alpha: 0.08,
                          ),
                          side: BorderSide(
                            color: DColors.terracotta.withValues(alpha: 0.4),
                          ),
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusMd,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: DSizes.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onUncheckAll,
                        icon: const Icon(Icons.restart_alt_rounded, size: 15),
                        label: const Text('Uncheck all'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: secondaryInk,
                          side: BorderSide(
                            color: isDark
                                ? DColors.darkBorder
                                : DColors.lightBorder,
                          ),
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusMd,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    return DShimmer(
      child: ListView(
        padding: const EdgeInsets.all(DSizes.defaultSpace),
        children: [
          Container(
            height: 96,
            decoration: BoxDecoration(
              color: isDark ? DColors.cardDark : DColors.cardLight,
              borderRadius: BorderRadius.circular(DSizes.cardRadius),
              border: Border.all(
                color: isDark ? DColors.darkBorder : DColors.lightBorder,
                width: DSizes.hairlineBorder,
              ),
            ),
          ),
          const SizedBox(height: DSizes.md),
          for (var i = 0; i < 5; i++)
            Container(
              margin: const EdgeInsets.only(bottom: DSizes.sm),
              height: 56,
              decoration: BoxDecoration(
                color: isDark ? DColors.cardDark : DColors.cardLight,
                borderRadius: BorderRadius.circular(DSizes.cardRadius),
                border: Border.all(
                  color: isDark ? DColors.darkBorder : DColors.lightBorder,
                  width: DSizes.hairlineBorder,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
