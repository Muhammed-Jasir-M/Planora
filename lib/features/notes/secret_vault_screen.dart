import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/notes/note_editor_screen.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';
import 'package:planora/features/notes/widgets/note_card.dart';
import 'package:planora/features/profile/widgets/pin_entry_sheet.dart';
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

enum _VaultViewMode { list, grid }

/// PIN-and-biometric-gated screen for encrypted secret notes, sharing the
/// exact same Keep-style masonry/list, filter/sort, multi-select, and editor UI
/// as [NotesScreen].
class SecretVaultScreen extends StatefulWidget {
  const SecretVaultScreen({super.key});

  @override
  State<SecretVaultScreen> createState() => _SecretVaultScreenState();
}

class _SecretVaultScreenState extends State<SecretVaultScreen>
    with WidgetsBindingObserver {
  static const String _orderKey = 'vault_notes_order_ids';

  final SecretVaultService _vaultService = SecretVaultService();
  final LockService _lockService = LockService();
  final TextEditingController _searchController = TextEditingController();
  final _box = GetStorage();

  bool _isUnlocked = false;
  bool _isLoading = true;
  bool _isAuthenticating = false;
  bool _canUseBiometrics = false;
  bool _isSearchVisible = false;
  String _query = '';
  _VaultViewMode _viewMode = _VaultViewMode.grid;
  ItemFilterSortSelection _filterSort = const ItemFilterSortSelection();
  final Set<String> _selectedIds = <String>{};
  List<SecretNote> _notes = const [];

  bool get _isSelecting => _selectedIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final catBloc = context.read<CategoryBloc>();
    if (catBloc.state is! CategoryLoaded && catBloc.state is! CategorySuccess) {
      catBloc.add(LoadCategories());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden) &&
        _isUnlocked &&
        !_isAuthenticating) {
      setState(() {
        _isUnlocked = false;
        _selectedIds.clear();
      });
    }
  }

  Future<void> _authenticateWithFingerprint() async {
    if (_isAuthenticating) return;
    _isAuthenticating = true;
    try {
      final supported = await _lockService.canUseBiometrics();
      if (mounted) setState(() => _canUseBiometrics = supported);
      if (!supported) return;
      final ok = await _lockService.authenticateWithBiometrics(
        reason: 'Unlock Secret Vault',
      );
      if (ok && mounted) {
        await _unlockAndLoad();
      }
    } on LockException catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Biometric Failed',
          message: e.message,
          icon: Icons.fingerprint_rounded,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    } finally {
      _isAuthenticating = false;
    }
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    _isAuthenticating = true;
    try {
      final hasPin = await _lockService.hasPin();
      if (!mounted) return;

      if (!hasPin) {
        final created = await DPinEntrySheet.show(
          context,
          mode: DPinEntryMode.setup,
          onCompleted: (pin) async {
            await _lockService.setPin(pin);
            UserService.vaultLockEnabled = true;
          },
        );
        if (!mounted) return;
        if (created != true) {
          Navigator.pop(context);
          return;
        }
        await _unlockAndLoad();
        return;
      }

      if (!UserService.vaultLockEnabled && !UserService.lockEnabled) {
        await _unlockAndLoad();
        return;
      }

      final supported = await _lockService.canUseBiometrics();
      if (mounted) setState(() => _canUseBiometrics = supported);

      if (UserService.biometricEnabled && supported) {
        try {
          final ok = await _lockService.authenticateWithBiometrics(
            reason: 'Unlock Secret Vault',
          );
          if (ok && mounted) {
            await _unlockAndLoad();
            return;
          }
        } on LockException {
          // Fall back to PIN entry.
        }
      }

      if (!mounted) return;
      final verified = await DPinEntrySheet.show(
        context,
        mode: DPinEntryMode.verify,
        verifyPin: _lockService.verifyPin,
        verifyTitle: 'Unlock Secret Vault',
        verifySubtitle: 'Enter your 4-digit PIN to view secret notes',
      );
      if (!mounted) return;
      if (verified == true) {
        await _unlockAndLoad();
      } else {
        Navigator.pop(context);
      }
    } finally {
      _isAuthenticating = false;
    }
  }

  Future<void> _unlockAndLoad() async {
    if (mounted) {
      setState(() {
        _isUnlocked = true;
        _isLoading = true;
      });
    }
    final notes = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _isLoading = false;
    });
  }

  List<CategoryModel> _categoriesFromState(CategoryState state) {
    if (state is CategoryLoaded) return state.categories;
    if (state is CategorySuccess) return state.categories;
    return const [];
  }

  CategoryModel? _categoryFor(List<CategoryModel> categories, String? id) {
    if (id == null) return null;
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<String> _savedOrder() {
    final raw = _box.read<List<dynamic>>(_orderKey);
    if (raw == null) return const <String>[];
    return raw.map((e) => '$e').toList();
  }

  void _saveOrder(List<SecretNote> ordered) {
    _box.write(_orderKey, ordered.map((n) => n.id).toList());
  }

  List<SecretNote> _filteredNotes(List<CategoryModel> categories) {
    final q = _query.trim().toLowerCase();
    final filtered = _notes.where((note) {
      if (_filterSort.categoryId != null &&
          note.categoryId != _filterSort.categoryId) {
        return false;
      }
      if (q.isEmpty) return true;
      if (note.title.toLowerCase().contains(q)) return true;
      if (NoteRichText.plainPreview(note.body).toLowerCase().contains(q)) {
        return true;
      }
      final cat = _categoryFor(categories, note.categoryId);
      return cat != null && cat.name.toLowerCase().contains(q);
    }).toList();

    switch (_filterSort.sortOrder) {
      case ItemSortOrder.manual:
        final order = _savedOrder();
        if (order.isNotEmpty) {
          final rank = <String, int>{
            for (var i = 0; i < order.length; i++) order[i]: i,
          };
          filtered.sort((a, b) {
            final ra = rank[a.id] ?? 999999;
            final rb = rank[b.id] ?? 999999;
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

  NoteModel _toNoteModel(SecretNote note) {
    return NoteModel(
      title: note.title,
      body: note.body,
      color: note.color,
      categoryId: note.categoryId,
      isPinned: note.isPinned,
      createdAt: note.updatedAt,
      updatedAt: note.updatedAt,
    );
  }

  Future<void> _openEditor({
    required List<CategoryModel> categories,
    SecretNote? existing,
  }) async {
    await Navigator.of(context).push<NoteEditorResult>(
      MaterialPageRoute(
        builder: (_) => NoteEditorScreen(
          categories: categories,
          vaultNote: existing,
          onSaveVaultNote: (saved) async {
            await _vaultService.saveNote(saved);
            final updated = await _vaultService.getNotes();
            if (mounted) setState(() => _notes = updated);
          },
          onDeleteVaultNote: (id) async {
            await _vaultService.deleteNote(id);
            final updated = await _vaultService.getNotes();
            if (mounted) setState(() => _notes = updated);
          },
          onMoveVaultNoteToNotes: _moveNoteToRegularNotes,
        ),
      ),
    );
    if (!mounted) return;
    final updated = await _vaultService.getNotes();
    if (mounted) setState(() => _notes = updated);
  }

  Future<void> _togglePin(SecretNote note) async {
    await _vaultService.saveNote(
      note.copyWith(
        isPinned: !note.isPinned,
        updatedAt: DateTime.now().toIso8601String(),
      ),
    );
    final updated = await _vaultService.getNotes();
    if (mounted) setState(() => _notes = updated);
  }

  Future<void> _deleteNote(SecretNote note) async {
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Delete secret note?',
      message: '"${note.title}" will be permanently erased.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirm != true || !mounted) return;
    await _vaultService.deleteNote(note.id);
    final updated = await _vaultService.getNotes();
    if (mounted) setState(() => _notes = updated);
  }

  Future<void> _moveNoteToRegularNotes(SecretNote note) async {
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Move to Notes?',
      message:
          '"${note.title}" will be moved out of Secret Vault into regular Notes.',
      confirmLabel: 'Move',
      icon: Icons.lock_open_rounded,
    );
    if (confirm != true || !mounted) return;
    final nowIso = DateTime.now().toIso8601String();
    context.read<NotesBloc>().add(
      AddNote(
        NoteModel(
          title: note.title,
          body: note.body,
          color: note.color,
          categoryId: note.categoryId,
          isPinned: note.isPinned,
          createdAt: nowIso,
          updatedAt: nowIso,
        ),
      ),
    );
    await _vaultService.deleteNote(note.id);
    final updated = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() => _notes = updated);
    DHelperFunctions.showSnackBar(
      title: 'Moved to Notes',
      message: '"${note.title}" is now in regular Notes.',
      icon: Icons.lock_open_rounded,
      context: context,
      bgColor: DColors.primary,
    );
  }

  void _toggleSelection(SecretNote note) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(note.id)) {
        _selectedIds.remove(note.id);
      } else {
        _selectedIds.add(note.id);
      }
    });
  }

  List<SecretNote> _selectedNotes() =>
      _notes.where((n) => _selectedIds.contains(n.id)).toList();

  Future<void> _pinSelected(List<SecretNote> selected) async {
    final shouldPin = selected.any((n) => !n.isPinned);
    final nowIso = DateTime.now().toIso8601String();
    for (final n in selected) {
      if (n.isPinned != shouldPin) {
        await _vaultService.saveNote(
          n.copyWith(isPinned: shouldPin, updatedAt: nowIso),
        );
      }
    }
    final updated = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = updated;
      _selectedIds.clear();
    });
  }

  Future<void> _recolorSelected(List<SecretNote> selected) async {
    if (selected.isEmpty) return;
    final picked = await DColorPickerModal.show(
      context: context,
      initialColor: Color(selected.first.color),
    );
    if (picked == null || !mounted) return;
    final nowIso = DateTime.now().toIso8601String();
    for (final n in selected) {
      await _vaultService.saveNote(
        n.copyWith(color: picked.toARGB32(), updatedAt: nowIso),
      );
    }
    final updated = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = updated;
      _selectedIds.clear();
    });
  }

  Future<void> _categorizeSelected(
    List<SecretNote> selected,
    List<CategoryModel> categories,
  ) async {
    if (selected.isEmpty) return;
    final result = await showCategoryPickerSheet(
      context,
      categories: categories,
      selectedCategory: _categoryFor(categories, selected.first.categoryId),
      allowAllOption: true,
      title: 'Select category',
    );
    if (result == null || !mounted) return;
    final nowIso = DateTime.now().toIso8601String();
    for (final n in selected) {
      await _vaultService.saveNote(
        result == CategoryPickerAction.all
            ? n.copyWith(categoryId: null, updatedAt: nowIso)
            : n.copyWith(
                categoryId: (result as CategoryModel).id,
                updatedAt: nowIso,
              ),
      );
    }
    final updated = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = updated;
      _selectedIds.clear();
    });
  }

  Future<void> _duplicateSelected(List<SecretNote> selected) async {
    final nowIso = DateTime.now().toIso8601String();
    for (var i = 0; i < selected.length; i++) {
      final n = selected[i];
      await _vaultService.saveNote(
        SecretNote(
          id: '${DateTime.now().microsecondsSinceEpoch}_$i',
          title: n.title.trim().isEmpty ? 'Copy of note' : '${n.title} (Copy)',
          body: n.body,
          updatedAt: nowIso,
          color: n.color,
          categoryId: n.categoryId,
          isPinned: false,
        ),
      );
    }
    final updated = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = updated;
      _selectedIds.clear();
    });
  }

  Future<void> _moveSelectedToNotes(List<SecretNote> selected) async {
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Move to Notes?',
      message:
          '${selected.length} ${selected.length == 1 ? 'note' : 'notes'} will be moved out of Secret Vault into regular Notes.',
      confirmLabel: 'Move',
      icon: Icons.lock_open_rounded,
    );
    if (confirm != true || !mounted) return;
    final nowIso = DateTime.now().toIso8601String();
    final bloc = context.read<NotesBloc>();
    for (final n in selected) {
      bloc.add(
        AddNote(
          NoteModel(
            title: n.title,
            body: n.body,
            color: n.color,
            categoryId: n.categoryId,
            isPinned: n.isPinned,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        ),
      );
      await _vaultService.deleteNote(n.id);
    }
    final updated = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = updated;
      _selectedIds.clear();
    });
  }

  Future<void> _deleteSelected(List<SecretNote> selected) async {
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Delete ${selected.length} secret notes?',
      message: 'Selected notes will be permanently erased.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirm != true || !mounted) return;
    for (final n in selected) {
      await _vaultService.deleteNote(n.id);
    }
    final updated = await _vaultService.getNotes();
    if (!mounted) return;
    setState(() {
      _notes = updated;
      _selectedIds.clear();
    });
  }

  void _reorderVaultById(
    String draggedId,
    String targetId,
    List<CategoryModel> categories,
  ) {
    final current = _filteredNotes(categories);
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

  void _moveSelectedByStep(
    String noteId,
    int delta,
    List<CategoryModel> categories,
  ) {
    final current = _filteredNotes(categories);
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

  Future<void> _openSelectionMoreSheet(
    List<SecretNote> selected,
    List<CategoryModel> categories,
  ) async {
    final visibleNotes = _filteredNotes(categories);
    final singleId = selected.length == 1 ? selected.first.id : null;
    final singleIndex = singleId == null
        ? -1
        : visibleNotes.indexWhere((n) => n.id == singleId);
    final canMove = visibleNotes.length > 1 && singleIndex != -1;
    await showAppSheet<void>(
      context: context,
      builder: (ctx) => DSheetBody(
        title: '${selected.length} Selected',
        subtitle: 'Choose an action for selected secret notes',
        scrollable: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSheetOptionCard(
              icon: Icons.label_outline_rounded,
              iconColor: DColors.primary,
              title: 'Change category',
              subtitle: 'Assign a category to selected secret notes',
              onTap: () {
                Navigator.pop(ctx);
                _categorizeSelected(selected, categories);
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.copy_rounded,
              iconColor: DColors.indigoAccent,
              title: 'Duplicate',
              subtitle: 'Create a copy inside Secret Vault',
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
                subtitle: 'Shift this note one position earlier',
                onTap: () {
                  Navigator.pop(ctx);
                  _moveSelectedByStep(singleId!, -1, categories);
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
                  _moveSelectedByStep(singleId!, 1, categories);
                },
              ),
            ],
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.lock_open_rounded,
              iconColor: DColors.forestSage,
              title: 'Remove lock (Move to Notes)',
              subtitle: 'Return selected notes to regular Notes',
              onTap: () {
                Navigator.pop(ctx);
                _moveSelectedToNotes(selected);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _noteCard(
    SecretNote note,
    List<CategoryModel> categories, {
    required bool isGrid,
  }) {
    final selected = _selectedIds.contains(note.id);
    final canDragSelected = _selectedIds.length == 1 && selected;
    final baseCard = DNoteCard(
      note: _toNoteModel(note),
      category: _categoryFor(categories, note.categoryId),
      isGrid: isGrid,
      isSelected: selected,
      onTap: () {
        if (_isSelecting) {
          _toggleSelection(note);
        } else {
          _openEditor(categories: categories, existing: note);
        }
      },
      onLongPress: canDragSelected ? null : () => _toggleSelection(note),
      onTogglePin: () => _togglePin(note),
      onDelete: () => _deleteNote(note),
    );

    if (_isSelecting) {
      return DragTarget<String>(
        onWillAcceptWithDetails: (details) => details.data != note.id,
        onAcceptWithDetails: (details) =>
            _reorderVaultById(details.data, note.id, categories),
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
            return LongPressDraggable<String>(
              data: note.id,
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

    if (isGrid) return baseCard;

    return Dismissible(
      key: ValueKey('vault_swipe_${note.id}'),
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
          await _togglePin(note);
          return false;
        }
        await _deleteNote(note);
        return false;
      },
      child: baseCard,
    );
  }

  List<Widget> _noteSlivers(
    List<SecretNote> notes,
    List<CategoryModel> categories, {
    required bool isGrid,
  }) {
    if (isGrid) {
      return [
        SliverToBoxAdapter(
          child: DMasonryTwoColumn(
            children: [
              for (final note in notes)
                _noteCard(note, categories, isGrid: true),
            ],
          ),
        ),
      ];
    }
    return [
      SliverList.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) =>
            _noteCard(notes[index], categories, isGrid: false),
      ),
    ];
  }

  Widget _searchField() {
    final isDark = DHelperFunctions.isDarkMode(context);
    return TextField(
      controller: _searchController,
      autofocus: true,
      onChanged: (value) => setState(() => _query = value),
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Search secret notes...',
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

  PreferredSizeWidget _buildAppBar(List<CategoryModel> categories) {
    if (_isUnlocked && _isSelecting) {
      final selected = _selectedNotes();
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
            onPressed: () => _openSelectionMoreSheet(selected, categories),
          ),
        ],
      );
    }

    return tabScreenAppBar(
      context,
      title: 'Secret Vault',
      showBackArrow: true,
      actions: [
        if (_isUnlocked) ...[
          IconButton(
            tooltip: _isSearchVisible ? 'Hide search' : 'Search secret notes',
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
              categories: categories,
              onChanged: (next) => setState(() => _filterSort = next),
            ),
            icon: Badge(
              isLabelVisible: _filterSort.hasActiveFilters,
              smallSize: 8,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
          IconButton(
            tooltip: _viewMode == _VaultViewMode.grid
                ? 'Switch to list view'
                : 'Switch to grid view',
            onPressed: () {
              setState(() {
                _viewMode = _viewMode == _VaultViewMode.grid
                    ? _VaultViewMode.list
                    : _VaultViewMode.grid;
              });
            },
            icon: Icon(
              _viewMode == _VaultViewMode.grid
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final categories = _categoriesFromState(
      context.watch<CategoryBloc>().state,
    );
    final filtered = _filteredNotes(categories);
    final pinned = filtered.where((n) => n.isPinned).toList();
    final others = filtered.where((n) => !n.isPinned).toList();
    final isGrid = _viewMode == _VaultViewMode.grid;
    final isFiltered = _query.trim().isNotEmpty || _filterSort.hasActiveFilters;

    return PopScope(
      canPop: !_isSelecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isSelecting) {
          setState(_selectedIds.clear);
        }
      },
      child: Scaffold(
        appBar: _buildAppBar(categories),
        body: !_isUnlocked
            ? _lockedVaultView(isDark)
            : _isLoading
            ? const Center(child: CircularProgressIndicator())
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
                        child: filtered.isEmpty
                            ? DEmptyState(
                                icon: isFiltered
                                    ? Icons.search_off_rounded
                                    : Icons.enhanced_encryption_outlined,
                                title: isFiltered
                                    ? 'No matching notes'
                                    : 'No notes yet',
                                subtitle: isFiltered
                                    ? 'Try a different search, category, or sort option.'
                                    : 'Notes added here are encrypted on this device and excluded from plain backups.',
                                actionLabel: isFiltered
                                    ? 'Clear filters'
                                    : 'Create note',
                                onAction: isFiltered
                                    ? () {
                                        _searchController.clear();
                                        setState(() {
                                          _query = '';
                                          _filterSort =
                                              const ItemFilterSortSelection();
                                        });
                                      }
                                    : () => _openEditor(categories: categories),
                              )
                            : RefreshIndicator(
                                onRefresh: _unlockAndLoad,
                                child: CustomScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  slivers: [
                                    if (pinned.isNotEmpty) ...[
                                      SliverToBoxAdapter(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: DSizes.xs,
                                          ),
                                          child: DSectionHeading(
                                            title: 'Pinned',
                                            showActionbutton: false,
                                          ),
                                        ),
                                      ),
                                      ..._noteSlivers(
                                        pinned,
                                        categories,
                                        isGrid: isGrid,
                                      ),
                                      const SliverToBoxAdapter(
                                        child: SizedBox(height: DSizes.md),
                                      ),
                                    ],
                                    if (others.isNotEmpty) ...[
                                      if (pinned.isNotEmpty)
                                        SliverToBoxAdapter(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: DSizes.xs,
                                            ),
                                            child: DSectionHeading(
                                              title: 'All notes',
                                              showActionbutton: false,
                                            ),
                                          ),
                                        ),
                                      ..._noteSlivers(
                                        others,
                                        categories,
                                        isGrid: isGrid,
                                      ),
                                    ],
                                    const SliverToBoxAdapter(
                                      child: SizedBox(height: DSizes.md),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: _isUnlocked && !_isSelecting
            ? SafeArea(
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
                  onTap: () => _openEditor(categories: categories),
                ),
              )
            : null,
      ),
    );
  }

  Widget _lockedVaultView(bool isDark) {
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DSizes.defaultSpace),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(DSizes.lg),
          decoration: BoxDecoration(
            color: isDark ? DColors.cardDark : DColors.cardLight,
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color: isDark ? DColors.darkBorder : DColors.lightBorder,
              width: DSizes.hairlineBorder,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: DColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  size: 32,
                  color: DColors.primary,
                ),
              ),
              const SizedBox(height: DSizes.md),
              Text(
                'Vault locked',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: DSizes.xs),
              Text(
                'Authenticate to view your private notes.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: secondaryInk),
              ),
              const SizedBox(height: DSizes.lg),
              DButton(
                btnTitle: 'Unlock with PIN',
                icon: Icons.pin_outlined,
                width: double.infinity,
                onTap: _authenticate,
              ),
              if (_canUseBiometrics) ...[
                const SizedBox(height: DSizes.sm),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.fingerprint_rounded),
                    label: const Text('Unlock with Fingerprint'),
                    onPressed: _authenticateWithFingerprint,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
