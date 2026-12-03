import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/section_heading.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';

enum _ChecklistsViewMode { list, grid }

/// Dedicated overview for reusable shopping / quick checklist lists.
class ChecklistsScreen extends StatefulWidget {
  const ChecklistsScreen({super.key, required this.categories});

  final List<CategoryModel> categories;

  @override
  State<ChecklistsScreen> createState() => _ChecklistsScreenState();
}

class _ChecklistsScreenState extends State<ChecklistsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _isSearchVisible = false;
  _ChecklistsViewMode _viewMode = _ChecklistsViewMode.list;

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

  List<ChecklistModel> _matchingLists(List<ChecklistModel> lists) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return lists;
    return lists.where((l) {
      if (l.title.toLowerCase().contains(q)) return true;
      if (l.note.toLowerCase().contains(q)) return true;
      if (l.items.any((i) => i.title.toLowerCase().contains(q))) return true;
      final cat = _categoryFor(l.categoryId);
      return cat != null && cat.name.toLowerCase().contains(q);
    }).toList();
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
          size: DSizes.iconSm,
          color: isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
        ),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: Icon(
                  Icons.clear_rounded,
                  size: DSizes.iconSm,
                  color: isDark
                      ? DColors.darkInkSecondary
                      : DColors.lightInkSecondary,
                ),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
        filled: true,
        fillColor: isDark ? DColors.cardDark : DColors.cardLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DSizes.md,
          vertical: DSizes.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSizes.inputFieldRadius),
          borderSide: BorderSide(
            color: isDark ? DColors.darkBorder : DColors.lightBorder,
            width: DSizes.hairlineBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSizes.inputFieldRadius),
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
    return [
      if (isGrid)
        SliverToBoxAdapter(
          child: _ChecklistsUniformGrid(
            lists: lists,
            cardBuilder: (list) => _card(list, isGrid: true),
          ),
        )
      else
        SliverList.builder(
          itemCount: lists.length,
          itemBuilder: (context, index) => _card(lists[index], isGrid: false),
        ),
    ];
  }

  Widget _content(List<ChecklistModel> lists) {
    final isSearching = _query.trim().isNotEmpty;
    if (lists.isEmpty) {
      return DEmptyState(
        icon: isSearching ? Icons.search_off_rounded : Icons.checklist_rounded,
        title: isSearching ? 'No matching lists' : 'No quick lists yet',
        subtitle: isSearching
            ? 'Try a different list name, note, item, or category.'
            : 'Create a reusable list for groceries, packing, or anything you check off again and again.',
        actionLabel: isSearching ? 'Clear search' : 'Create list',
        onAction: isSearching
            ? () {
                _searchController.clear();
                setState(() => _query = '');
              }
            : () => _openForm(),
      );
    }

    final pinned = lists.where((list) => list.isPinned).toList();
    final others = lists.where((list) => !list.isPinned).toList();
    final isGrid = _viewMode == _ChecklistsViewMode.grid;

    return Padding(
      padding: const EdgeInsets.only(top: DSizes.xs),
      child: CustomScrollView(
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
    );
  }

  Widget _card(ChecklistModel checklist, {required bool isGrid}) {
    return DChecklistCard(
      checklist: checklist,
      category: _categoryFor(checklist.categoryId),
      isGrid: isGrid,
      onTap: () => _openDetail(checklist),
      onEdit: () => _openForm(checklist: checklist),
      onTogglePin: () {
        final id = checklist.id;
        if (id != null) {
          context.read<ChecklistsBloc>().add(ToggleChecklistPin(id));
        }
      },
      onDelete: () => _confirmDelete(checklist),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(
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
      ),
      body: BlocListener<ChecklistsBloc, ChecklistsState>(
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
              return const _ChecklistsSkeleton();
            }
            if (state is ChecklistsError) {
              return DEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load quick lists',
                subtitle: state.message,
                actionLabel: 'Try again',
                onAction: () =>
                    context.read<ChecklistsBloc>().add(const LoadChecklists()),
              );
            }

            final lists = state is ChecklistsLoaded
                ? state.checklists
                : state is ChecklistsSuccess
                ? state.checklists
                : const <ChecklistModel>[];

            return SafeArea(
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
                      child: _content(_matchingLists(lists)),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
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
    );
  }
}

class _ChecklistsUniformGrid extends StatelessWidget {
  const _ChecklistsUniformGrid({
    required this.lists,
    required this.cardBuilder,
  });

  final List<ChecklistModel> lists;
  final Widget Function(ChecklistModel list) cardBuilder;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < lists.length; i += 2) {
      final first = lists[i];
      final second = i + 1 < lists.length ? lists[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: DSizes.sm),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cardBuilder(first)),
                const SizedBox(width: DSizes.sm),
                Expanded(
                  child: second == null
                      ? const SizedBox.shrink()
                      : cardBuilder(second),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(mainAxisSize: MainAxisSize.min, children: rows);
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
