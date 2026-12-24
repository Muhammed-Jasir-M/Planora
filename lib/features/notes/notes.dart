import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/notes/note_editor_screen.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';
import 'package:planora/features/notes/widgets/note_card.dart';
import 'package:planora/features/task/add_task.dart';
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

enum _NotesViewMode { list, grid }

/// Dedicated notes screen with Keep-style masonry grid, multi-select contextual
/// AppBar, swipe actions, reorder mode, category filter & sort, and vault move.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.categories});

  final List<CategoryModel> categories;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const String _orderKey = 'notes_order_ids';

  final _searchController = TextEditingController();
  final _box = GetStorage();

  String _query = '';
  bool _isSearchVisible = false;
  _NotesViewMode _viewMode = _NotesViewMode.grid;
  ItemFilterSortSelection _filterSort = const ItemFilterSortSelection();
  final Set<int> _selectedIds = <int>{};
  List<NoteModel> _latestNotes = const <NoteModel>[];

  bool get _isSelecting => _selectedIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    context.read<NotesBloc>().add(
      LoadNotes(includeDailyNotes: _filterSort.includeDailyNotes),
    );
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

  void _saveOrder(List<NoteModel> ordered) {
    final ids = ordered.map((n) => n.id).whereType<int>().toList();
    _box.write(_orderKey, ids);
  }

  List<NoteModel> _filteredAndSorted(List<NoteModel> notes) {
    final query = _query.trim().toLowerCase();
    final filtered = notes.where((note) {
      if (_filterSort.categoryId != null &&
          note.categoryId != _filterSort.categoryId) {
        return false;
      }
      if (query.isEmpty) return true;
      if (note.title.toLowerCase().contains(query)) return true;
      if (NoteRichText.plainPreview(note.body).toLowerCase().contains(query)) {
        return true;
      }
      final cat = _categoryFor(note.categoryId);
      return cat != null && cat.name.toLowerCase().contains(query);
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

  Future<void> _openForm({NoteModel? note}) async {
    final result = await Navigator.push<NoteEditorResult>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            NoteEditorScreen(categories: widget.categories, note: note),
      ),
    );
    if (!mounted) return;
    context.read<NotesBloc>().add(
      LoadNotes(includeDailyNotes: _filterSort.includeDailyNotes),
    );
    if (result == null) return;
    final bloc = context.read<NotesBloc>();
    if (result.deleted && note?.id != null) {
      bloc.add(DeleteNote(note!.id!));
    }
  }

  Future<void> _confirmDelete(NoteModel note) async {
    final id = note.id;
    if (id == null) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete this note?',
      message: '"${note.title}" will be permanently removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && mounted) {
      context.read<NotesBloc>().add(DeleteNote(id));
    }
  }

  void _toggleSelection(NoteModel note) {
    final id = note.id;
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

  List<NoteModel> _selectedNotesFrom(List<NoteModel> all) =>
      all.where((n) => n.id != null && _selectedIds.contains(n.id)).toList();

  Future<void> _pinSelected(List<NoteModel> selected) async {
    if (selected.isEmpty) return;
    final bloc = context.read<NotesBloc>();
    final shouldPin = selected.any((n) => !n.isPinned);
    for (final n in selected) {
      if (n.isPinned != shouldPin) {
        bloc.add(
          UpdateNote(
            n.copyWith(
              isPinned: shouldPin,
              updatedAt: DateTime.now().toIso8601String(),
            ),
          ),
        );
      }
    }
    setState(_selectedIds.clear);
  }

  Future<void> _recolorSelected(List<NoteModel> selected) async {
    if (selected.isEmpty) return;
    final picked = await DColorPickerModal.show(
      context: context,
      initialColor: Color(selected.first.color),
    );
    if (picked == null || !mounted) return;
    final bloc = context.read<NotesBloc>();
    final nowIso = DateTime.now().toIso8601String();
    for (final n in selected) {
      bloc.add(
        UpdateNote(n.copyWith(color: picked.toARGB32(), updatedAt: nowIso)),
      );
    }
    setState(_selectedIds.clear);
  }

  Future<void> _categorizeSelected(List<NoteModel> selected) async {
    if (selected.isEmpty) return;
    final result = await showCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedCategory: _categoryFor(selected.first.categoryId),
      allowAllOption: true,
      title: 'Select category',
    );
    if (result == null || !mounted) return;
    final bloc = context.read<NotesBloc>();
    final nowIso = DateTime.now().toIso8601String();
    for (final n in selected) {
      bloc.add(
        UpdateNote(
          result == CategoryPickerAction.all
              ? n.copyWith(categoryId: null, updatedAt: nowIso)
              : n.copyWith(
                  categoryId: (result as CategoryModel).id,
                  updatedAt: nowIso,
                ),
        ),
      );
    }
    setState(_selectedIds.clear);
  }

  void _duplicateSelected(List<NoteModel> selected) {
    final bloc = context.read<NotesBloc>();
    for (final n in selected) {
      if (n.id != null) bloc.add(DuplicateNote(n.id!));
    }
    setState(_selectedIds.clear);
  }

  void _convertSelectedToTask(List<NoteModel> selected) {
    if (selected.isEmpty) return;
    final note = selected.first;
    setState(_selectedIds.clear);
    DHelperFunctions.navigateToScreen(
      context,
      AddTaskScreen(
        initialTitle: note.title,
        initialNote: NoteRichText.plainPreview(note.body),
        initialCategoryId: note.categoryId,
      ),
    );
  }

  Future<void> _moveSelectedToVault(List<NoteModel> selected) async {
    if (selected.isEmpty) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Move to Secret Vault?',
      message:
          '${selected.length} ${selected.length == 1 ? 'note' : 'notes'} will be moved into your encrypted Secret Vault.',
      confirmLabel: 'Move',
      icon: Icons.lock_outline_rounded,
    );
    if (!confirmed || !mounted) return;

    final vault = SecretVaultService();
    final nowIso = DateTime.now().toIso8601String();
    for (var i = 0; i < selected.length; i++) {
      final n = selected[i];
      await vault.saveNote(
        SecretNote(
          id: '${DateTime.now().microsecondsSinceEpoch}_$i',
          title: n.title,
          body: n.body,
          updatedAt: nowIso,
          color: n.color,
          categoryId: n.categoryId,
          isPinned: n.isPinned,
        ),
      );
    }

    if (!mounted) return;
    final bloc = context.read<NotesBloc>();
    for (final n in selected) {
      if (n.id != null) bloc.add(DeleteNote(n.id!));
    }
    setState(_selectedIds.clear);
    DHelperFunctions.showSnackBar(
      title: 'Moved to Vault',
      message:
          '${selected.length} ${selected.length == 1 ? 'note' : 'notes'} moved.',
      icon: Icons.lock_outline_rounded,
      context: context,
      bgColor: DColors.primary,
    );
  }

  Future<void> _deleteSelected(List<NoteModel> selected) async {
    if (selected.isEmpty) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete ${selected.length} notes?',
      message: 'Selected notes will be permanently removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    final bloc = context.read<NotesBloc>();
    for (final n in selected) {
      if (n.id != null) bloc.add(DeleteNote(n.id!));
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
        hintText: 'Search notes...',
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

  Widget _noteCard(NoteModel note, {required bool isGrid}) {
    final id = note.id;
    final selected = id != null && _selectedIds.contains(id);
    final canDragSelected = _selectedIds.length == 1 && selected;

    final baseCard = DNoteCard(
      note: note,
      category: _categoryFor(note.categoryId),
      isGrid: isGrid,
      isSelected: selected,
      onTap: () {
        if (_isSelecting) {
          _toggleSelection(note);
        } else {
          _openForm(note: note);
        }
      },
      onLongPress: canDragSelected ? null : () => _toggleSelection(note),
      onTogglePin: () {
        if (id != null) context.read<NotesBloc>().add(ToggleNotePin(id));
      },
      onDelete: () => _confirmDelete(note),
    );

    if (_isSelecting && id != null) {
      return DragTarget<int>(
        onWillAcceptWithDetails: (details) => details.data != id,
        onAcceptWithDetails: (details) => _reorderNotesById(details.data, id),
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
      key: ValueKey('note_swipe_$id'),
      background: Container(
        margin: const EdgeInsets.only(bottom: DSizes.sm),
        padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
        decoration: BoxDecoration(
          color: DColors.primary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
        ),
        alignment: Alignment.centerLeft,
        child: Icon(
          note.isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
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
          context.read<NotesBloc>().add(ToggleNotePin(id));
          return false;
        }
        await _confirmDelete(note);
        return false;
      },
      child: baseCard,
    );
  }

  void _reorderNotesById(int draggedId, int targetId) {
    final current = _filteredAndSorted(_latestNotes);
    final oldIndex = current.indexWhere((n) => n.id == draggedId);
    final newIndex = current.indexWhere((n) => n.id == targetId);
    if (oldIndex == -1 || newIndex == -1) return;
    final moved = current.removeAt(oldIndex);
    current.insert(newIndex, moved);
    _saveOrder(current);
    setState(() {
      _filterSort = _filterSort.copyWith(sortOrder: ItemSortOrder.manual);
    });
  }

  void _moveSelectedByStep(int noteId, int delta) {
    final current = _filteredAndSorted(_latestNotes);
    final oldIndex = current.indexWhere((n) => n.id == noteId);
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

  List<Widget> _noteSlivers(List<NoteModel> notes, {required bool isGrid}) {
    if (isGrid) {
      return [
        SliverToBoxAdapter(
          child: DMasonryTwoColumn(
            children: [for (final note in notes) _noteCard(note, isGrid: true)],
          ),
        ),
      ];
    }
    return [
      SliverList.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) => _noteCard(notes[index], isGrid: false),
      ),
    ];
  }

  Widget _notesContent(List<NoteModel> notes) {
    final isFiltered = _query.trim().isNotEmpty || _filterSort.hasActiveFilters;
    if (notes.isEmpty) {
      return DEmptyState(
        icon: isFiltered ? Icons.search_off_rounded : Icons.notes_rounded,
        title: isFiltered ? 'No matching notes' : 'No notes yet',
        subtitle: isFiltered
            ? 'Try a different search, category, or sort option.'
            : 'Create your first note using the button below.',
        actionLabel: isFiltered ? 'Clear filters' : 'Create note',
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

    final pinned = notes.where((n) => n.isPinned).toList();
    final others = notes.where((n) => !n.isPinned).toList();
    final isGrid = _viewMode == _NotesViewMode.grid;

    return Padding(
      padding: const EdgeInsets.only(top: DSizes.xs),
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<NotesBloc>().add(
            LoadNotes(includeDailyNotes: _filterSort.includeDailyNotes),
          );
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
              ..._noteSlivers(pinned, isGrid: isGrid),
              const SliverToBoxAdapter(child: SizedBox(height: DSizes.md)),
            ],
            if (others.isNotEmpty) ...[
              if (pinned.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: DSizes.xs),
                    child: DSectionHeading(
                      title: 'All notes',
                      showActionbutton: false,
                    ),
                  ),
                ),
              ..._noteSlivers(others, isGrid: isGrid),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: DSizes.md)),
          ],
        ),
      ),
    );
  }

  Future<void> _openSelectionMoreSheet(List<NoteModel> selected) async {
    final visibleNotes = _filteredAndSorted(_latestNotes);
    final singleId = selected.length == 1 ? selected.first.id : null;
    final singleIndex = singleId == null
        ? -1
        : visibleNotes.indexWhere((n) => n.id == singleId);
    final canMove = visibleNotes.length > 1 && singleIndex != -1;
    await showAppSheet<void>(
      context: context,
      builder: (ctx) => DSheetBody(
        title: '${selected.length} Selected',
        subtitle: 'Choose an action for selected notes',
        scrollable: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSheetOptionCard(
              icon: Icons.label_outline_rounded,
              iconColor: DColors.primary,
              title: 'Change category',
              subtitle: 'Assign a category to selected notes',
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
              subtitle: 'Create a copy of selected notes',
              onTap: () {
                Navigator.pop(ctx);
                _duplicateSelected(selected);
              },
            ),
            if (selected.length == 1) ...[
              const SizedBox(height: DSizes.sm),
              DSheetOptionCard(
                icon: Icons.add_task_rounded,
                iconColor: DColors.forestSage,
                title: 'Convert to task',
                subtitle: 'Create a task prefilled from this note',
                onTap: () {
                  Navigator.pop(ctx);
                  _convertSelectedToTask(selected);
                },
              ),
              if (canMove && singleIndex > 0) ...[
                const SizedBox(height: DSizes.sm),
                DSheetOptionCard(
                  icon: Icons.arrow_upward_rounded,
                  iconColor: DColors.primary,
                  title: 'Move earlier',
                  subtitle: 'Shift this note one position earlier',
                  onTap: () {
                    Navigator.pop(ctx);
                    _moveSelectedByStep(singleId!, -1);
                  },
                ),
              ],
              if (canMove && singleIndex < visibleNotes.length - 1) ...[
                const SizedBox(height: DSizes.sm),
                DSheetOptionCard(
                  icon: Icons.arrow_downward_rounded,
                  iconColor: DColors.primary,
                  title: 'Move later',
                  subtitle: 'Shift this note one position later',
                  onTap: () {
                    Navigator.pop(ctx);
                    _moveSelectedByStep(singleId!, 1);
                  },
                ),
              ],
            ],
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.lock_outline_rounded,
              iconColor: DColors.warmAmber,
              title: 'Move to Secret Vault',
              subtitle: 'Protect selected notes behind your PIN',
              onTap: () {
                Navigator.pop(ctx);
                _moveSelectedToVault(selected);
              },
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(List<NoteModel> allNotes) {
    if (_isSelecting) {
      final selected = _selectedNotesFrom(allNotes);
      final anyUnpinned = selected.any((n) => !n.isPinned);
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
      title: 'Notes',
      showBackArrow: true,
      actions: [
        IconButton(
          tooltip: _isSearchVisible ? 'Hide search' : 'Search notes',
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
            showDailyNotesToggle: true,
            onChanged: (next) {
              final dailyChanged =
                  next.includeDailyNotes != _filterSort.includeDailyNotes;
              setState(() => _filterSort = next);
              if (dailyChanged) {
                context.read<NotesBloc>().add(
                  LoadNotes(includeDailyNotes: next.includeDailyNotes),
                );
              }
            },
          ),
          icon: Badge(
            isLabelVisible: _filterSort.hasActiveFilters,
            smallSize: 8,
            child: const Icon(Icons.tune_rounded),
          ),
        ),
        IconButton(
          tooltip: _viewMode == _NotesViewMode.grid
              ? 'Switch to list view'
              : 'Switch to grid view',
          onPressed: () {
            setState(() {
              _viewMode = _viewMode == _NotesViewMode.grid
                  ? _NotesViewMode.list
                  : _NotesViewMode.grid;
            });
          },
          icon: Icon(
            _viewMode == _NotesViewMode.grid
                ? Icons.view_list_rounded
                : Icons.grid_view_rounded,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotesBloc, NotesState>(
      listenWhen: (previous, current) =>
          current is NotesError || current is NotesSuccess,
      listener: (context, state) {
        if (state is NotesError) {
          DHelperFunctions.showSnackBar(
            title: 'Notes',
            message: state.message,
            icon: Icons.error_outline_rounded,
            context: context,
            bgColor: DColors.terracotta,
          );
        } else if (state is NotesSuccess) {
          DHelperFunctions.showSnackBar(
            title: 'Notes',
            message: state.message,
            icon: Icons.check_circle_outline_rounded,
            context: context,
            bgColor: DColors.forestSage,
          );
        }
      },
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final notes = state is NotesLoaded
            ? state.notes
            : state is NotesSuccess
            ? state.notes
            : const <NoteModel>[];
        _latestNotes = notes;

        return PopScope(
          canPop: !_isSelecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _isSelecting) {
              setState(_selectedIds.clear);
            }
          },
          child: Scaffold(
            appBar: _buildAppBar(notes),
            body: (state is NotesInitial || state is NotesLoading)
                ? const _NotesSkeleton()
                : state is NotesError
                ? DEmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load notes',
                    subtitle: state.message,
                    actionLabel: 'Try again',
                    onAction: () => context.read<NotesBloc>().add(
                      LoadNotes(
                        includeDailyNotes: _filterSort.includeDailyNotes,
                      ),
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
                            child: _notesContent(_filteredAndSorted(notes)),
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
                      btnTitle: 'New note',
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

class _NotesSkeleton extends StatelessWidget {
  const _NotesSkeleton();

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
        itemCount: 5,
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
