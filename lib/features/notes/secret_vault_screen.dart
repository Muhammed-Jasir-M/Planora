import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/category_colors.dart';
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
import 'package:planora/features/notes/utils/note_rich_text.dart';
import 'package:planora/features/profile/widgets/pin_entry_sheet.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/color_picker_modal.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// PIN-and-biometric-gated screen for encrypted secret notes.
class SecretVaultScreen extends StatefulWidget {
  const SecretVaultScreen({super.key});

  @override
  State<SecretVaultScreen> createState() => _SecretVaultScreenState();
}

class _SecretVaultScreenState extends State<SecretVaultScreen>
    with WidgetsBindingObserver {
  final SecretVaultService _vaultService = SecretVaultService();
  final LockService _lockService = LockService();
  final TextEditingController _searchController = TextEditingController();

  bool _isUnlocked = false;
  bool _isLoading = true;
  bool _isAuthenticating = false;
  bool _canUseBiometrics = false;
  bool _isSearchVisible = false;
  String _query = '';
  String? _selectedCategoryId;
  List<SecretNote> _notes = const [];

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
      });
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
        verifySubtitle: 'Enter your PIN to view encrypted notes',
      );
      if (!mounted) return;
      if (verified == true) {
        await _unlockAndLoad();
      } else if (!_isUnlocked) {
        Navigator.pop(context);
      }
    } finally {
      _isAuthenticating = false;
    }
  }

  Future<void> _unlockAndLoad() async {
    setState(() {
      _isUnlocked = true;
      _isLoading = true;
    });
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

  CategoryModel? _categoryFor(
    List<CategoryModel> categories,
    String? categoryId,
  ) {
    if (categoryId == null) return null;
    for (final cat in categories) {
      if (cat.id == categoryId) return cat;
    }
    return null;
  }

  List<SecretNote> _filteredNotes(List<CategoryModel> categories) {
    final q = _query.trim().toLowerCase();
    return _notes.where((note) {
      if (_selectedCategoryId != null &&
          note.categoryId != _selectedCategoryId) {
        return false;
      }
      if (q.isEmpty) return true;
      final catName =
          _categoryFor(categories, note.categoryId)?.name.toLowerCase() ?? '';
      return note.title.toLowerCase().contains(q) || catName.contains(q);
    }).toList();
  }

  Future<void> _openEditor({
    required List<CategoryModel> categories,
    SecretNote? existing,
  }) async {
    final result = await Navigator.push<_SecretEditorResult>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _SecretNoteEditorScreen(categories: categories, existing: existing),
      ),
    );
    if (!mounted || result == null) return;

    if (result.lockedByBackground) {
      setState(() {
        _isUnlocked = false;
      });
      return;
    }

    if (result.deleted && existing != null) {
      await _vaultService.deleteNote(existing.id);
      final updated = await _vaultService.getNotes();
      if (mounted) setState(() => _notes = updated);
      return;
    }

    if (result.saved != null) {
      await _vaultService.saveNote(result.saved!);
      final updated = await _vaultService.getNotes();
      if (mounted) setState(() => _notes = updated);
    }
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

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final categories = _categoriesFromState(
      context.watch<CategoryBloc>().state,
    );
    final filtered = _filteredNotes(categories);

    return Scaffold(
      appBar: DAppBar(
        showBackArrow: true,
        title: const Text('Secret Vault'),
        actions: [
          if (_isUnlocked)
            IconButton(
              tooltip: _isSearchVisible ? 'Hide search' : 'Search notes',
              icon: Icon(
                _isSearchVisible ? Icons.close_rounded : Icons.search_rounded,
              ),
              onPressed: () {
                setState(() {
                  _isSearchVisible = !_isSearchVisible;
                  if (!_isSearchVisible) {
                    _searchController.clear();
                    _query = '';
                  }
                });
              },
            ),
        ],
      ),
      body: !_isUnlocked
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(DSizes.defaultSpace),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DEmptyState(
                      icon: Icons.lock_outline_rounded,
                      title: 'Vault locked',
                      subtitle: 'Authenticate to view your private notes.',
                      actionLabel: 'Unlock with PIN',
                      onAction: _authenticate,
                    ),
                    if (_canUseBiometrics) ...[
                      const SizedBox(height: DSizes.sm),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.fingerprint_rounded),
                        label: const Text('Unlock with Fingerprint'),
                        onPressed: _authenticateWithFingerprint,
                      ),
                    ],
                  ],
                ),
              ),
            )
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_isSearchVisible)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DSizes.defaultSpace,
                      DSizes.xs,
                      DSizes.defaultSpace,
                      0,
                    ),
                    child: DTextFormField(
                      controller: _searchController,
                      title: 'Search',
                      hintText: 'Search title or category...',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                if (categories.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DSizes.defaultSpace,
                      DSizes.xs,
                      DSizes.defaultSpace,
                      DSizes.sm,
                    ),
                    child: Builder(
                      builder: (context) {
                        final selectedCat = _categoryFor(
                          categories,
                          _selectedCategoryId,
                        );
                        return Row(
                          children: [
                            DOptionChip(
                              compact: true,
                              label: 'All',
                              selected: _selectedCategoryId == null,
                              onTap: () =>
                                  setState(() => _selectedCategoryId = null),
                            ),
                            const SizedBox(width: DSizes.xs),
                            DOptionChip(
                              compact: true,
                              icon: Icons.folder_outlined,
                              label: selectedCat?.name ?? 'Category',
                              selected: selectedCat != null,
                              accentColor: selectedCat == null
                                  ? null
                                  : Color(selectedCat.color),
                              onTap: () async {
                                final result = await showCategoryPickerSheet(
                                  context,
                                  categories: categories,
                                  selectedCategory: selectedCat,
                                  allowAllOption: true,
                                  title: 'Filter by category',
                                );
                                if (!mounted) return;
                                if (result is CategoryModel) {
                                  setState(
                                    () => _selectedCategoryId = result.id,
                                  );
                                } else if (result == CategoryPickerAction.all) {
                                  setState(() => _selectedCategoryId = null);
                                }
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                Expanded(
                  child: filtered.isEmpty
                      ? DEmptyState(
                          icon: Icons.enhanced_encryption_outlined,
                          title: _notes.isEmpty
                              ? 'No notes yet'
                              : 'No matching notes',
                          subtitle: _notes.isEmpty
                              ? 'Notes added here are encrypted on this device and excluded from plain backups.'
                              : 'Try clearing your search or category filter.',
                        )
                      : RefreshIndicator(
                          onRefresh: _unlockAndLoad,
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              DSizes.defaultSpace,
                              DSizes.xs,
                              DSizes.defaultSpace,
                              DSizes.lg,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: DSizes.sm),
                            itemBuilder: (context, index) {
                              final note = filtered[index];
                              final plainBody = NoteRichText.plainPreview(
                                note.body,
                              );
                              final category = _categoryFor(
                                categories,
                                note.categoryId,
                              );
                              final catColor = category == null
                                  ? DColors.primary
                                  : Color(category.color);
                              final editedAt = DateTime.tryParse(
                                note.updatedAt,
                              );
                              final editedLabel = editedAt == null
                                  ? 'Just now'
                                  : DateFormat('d MMM')
                                        .format(editedAt.toLocal());

                              final noteAccent = Color(note.color);
                              return Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? DColors.cardDark
                                      : DColors.cardLight,
                                  borderRadius: BorderRadius.circular(
                                    DSizes.cardRadius,
                                  ),
                                  border: Border.all(
                                    color: noteAccent.withValues(
                                      alpha: isDark ? 0.35 : 0.25,
                                    ),
                                    width: DSizes.hairlineBorder,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => _openEditor(
                                      categories: categories,
                                      existing: note,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(DSizes.md),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  note.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              _VaultIconAction(
                                                icon: Icons.lock_open_rounded,
                                                tooltip: 'Move to Notes',
                                                color: DColors.primary,
                                                onPressed: () =>
                                                    _moveNoteToRegularNotes(
                                                      note,
                                                    ),
                                              ),
                                              _VaultIconAction(
                                                icon: Icons.copy_rounded,
                                                tooltip: 'Copy',
                                                color: secondaryInk,
                                                onPressed: () {
                                                  final formatted =
                                                      NoteRichText.formattedPlainText(
                                                        NoteRichText.decodeToDocument(
                                                          note.body,
                                                        ),
                                                      );
                                                  Clipboard.setData(
                                                    ClipboardData(
                                                      text: formatted.isEmpty
                                                          ? plainBody
                                                          : formatted,
                                                    ),
                                                  );
                                                  DHelperFunctions.showSnackBar(
                                                    title: 'Copied',
                                                    message: 'Note copied to clipboard',
                                                    icon: Icons.copy_rounded,
                                                    context: context,
                                                    bgColor: DColors.primary,
                                                  );
                                                },
                                              ),
                                              _VaultIconAction(
                                                icon: note.isPinned
                                                    ? Icons.push_pin_rounded
                                                    : Icons.push_pin_outlined,
                                                tooltip: note.isPinned
                                                    ? 'Unpin'
                                                    : 'Pin',
                                                color: note.isPinned
                                                    ? DColors.warmAmber
                                                    : secondaryInk,
                                                onPressed: () =>
                                                    _togglePin(note),
                                              ),
                                              _VaultIconAction(
                                                icon: Icons
                                                    .delete_outline_rounded,
                                                tooltip: 'Delete',
                                                color: DColors.terracotta,
                                                onPressed: () =>
                                                    _deleteNote(note),
                                              ),
                                            ],
                                          ),
                                          if (plainBody.isNotEmpty) ...[
                                            const SizedBox(height: DSizes.xs),
                                            Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: DSizes.sm + 2,
                                                    vertical: DSizes.xs + 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? DColors.darkSurfaceSubtle
                                                    : DColors
                                                          .lightSurfaceSubtle,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      DSizes.borderRadiusMd,
                                                    ),
                                              ),
                                              child: Text(
                                                plainBody,
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall,
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: DSizes.sm),
                                          Row(
                                            children: [
                                              if (category != null) ...[
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: catColor.withValues(
                                                      alpha: 0.12,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          DSizes.borderRadiusSm +
                                                              2,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    category.name,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                          color: catColor,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                const Spacer(),
                                              ] else
                                                const Spacer(),
                                              Text(
                                                'Edited $editedLabel',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: secondaryInk,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      bottomNavigationBar: _isUnlocked
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  DSizes.defaultSpace,
                  DSizes.xs,
                  DSizes.defaultSpace,
                  DSizes.md,
                ),
                child: DButton(
                  btnTitle: 'New note',
                  icon: Icons.add_rounded,
                  width: double.infinity,
                  btnColor: DColors.primary,
                  textColor: DColors.black,
                  iconColor: DColors.black,
                  onTap: () => _openEditor(categories: categories),
                ),
              ),
            )
          : null,
    );
  }
}

class _VaultIconAction extends StatelessWidget {
  const _VaultIconAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 17, color: color),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      splashRadius: 15,
      onPressed: onPressed,
    );
  }
}

class _SecretEditorResult {
  const _SecretEditorResult({
    this.saved,
    this.deleted = false,
    this.lockedByBackground = false,
  });

  final SecretNote? saved;
  final bool deleted;
  final bool lockedByBackground;
}

/// Full-screen distraction-free editor for Secret Vault notes.
class _SecretNoteEditorScreen extends StatefulWidget {
  const _SecretNoteEditorScreen({required this.categories, this.existing});

  final List<CategoryModel> categories;
  final SecretNote? existing;

  @override
  State<_SecretNoteEditorScreen> createState() =>
      _SecretNoteEditorScreenState();
}

class _SecretNoteEditorScreenState extends State<_SecretNoteEditorScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _titleController;
  late final QuillController _bodyController;
  final FocusNode _bodyFocusNode = FocusNode();
  final ScrollController _bodyScrollController = ScrollController();

  late final String _initialTitle;
  late final String _initialEncodedBody;
  late final int _initialColor;
  late final String? _initialCategoryId;
  late final bool _initialIsPinned;

  late Color _selectedColor;
  CategoryModel? _selectedCategory;
  late bool _isPinned;
  bool _showFormattingBar = true;
  bool _showColorBar = false;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
    _bodyController = QuillController(
      document: NoteRichText.decodeToDocument(widget.existing?.body ?? ''),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _selectedColor = Color(widget.existing?.color ?? SecretNote.defaultColor);
    final matches = widget.categories
        .where((c) => c.id == widget.existing?.categoryId)
        .toList();
    _selectedCategory = matches.isEmpty ? null : matches.first;
    _isPinned = widget.existing?.isPinned ?? false;

    _initialTitle = _titleController.text.trim();
    _initialEncodedBody = NoteRichText.encodeDocument(_bodyController.document);
    _initialColor = _selectedColor.toARGB32();
    _initialCategoryId = _selectedCategory?.id;
    _initialIsPinned = _isPinned;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocusNode.dispose();
    _bodyScrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden) &&
        !_isClosing) {
      _isClosing = true;
      Navigator.pop(
        context,
        const _SecretEditorResult(lockedByBackground: true),
      );
    }
  }

  SecretNote? _buildIfValid() {
    var title = _titleController.text.trim();
    final plain = _bodyController.document.toPlainText().trim();
    if (title.isEmpty && plain.isEmpty) return null;
    if (title.isEmpty) {
      title = plain.split('\n').first.trim();
      if (title.length > 48) {
        title = '${title.substring(0, 48)}…';
      }
    }
    final encodedBody = NoteRichText.encodeDocument(_bodyController.document);
    return SecretNote(
      id:
          widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      body: encodedBody,
      updatedAt: DateTime.now().toIso8601String(),
      color: _selectedColor.toARGB32(),
      categoryId: _selectedCategory?.id,
      isPinned: _isPinned,
    );
  }

  bool _hasUnsavedChanges() {
    final currentTitle = _titleController.text.trim();
    final currentBody = NoteRichText.encodeDocument(_bodyController.document);
    return currentTitle != _initialTitle ||
        currentBody != _initialEncodedBody ||
        _selectedColor.toARGB32() != _initialColor ||
        _selectedCategory?.id != _initialCategoryId ||
        _isPinned != _initialIsPinned;
  }

  Future<void> _handleExit() async {
    if (_isClosing) return;
    if (!_hasUnsavedChanges()) {
      _isClosing = true;
      Navigator.pop(context);
      return;
    }

    final action = await DConfirmDialog.showUnsavedChanges(context: context);
    if (!mounted || _isClosing) return;
    switch (action) {
      case UnsavedChangesAction.save:
        _saveAndClose(requireContent: true);
      case UnsavedChangesAction.discard:
        _isClosing = true;
        Navigator.pop(context);
      case UnsavedChangesAction.cancel:
        break;
    }
  }

  void _saveAndClose({bool requireContent = true}) {
    if (_isClosing) return;
    final built = _buildIfValid();
    if (built == null) {
      if (requireContent) {
        DHelperFunctions.showSnackBar(
          title: 'Empty note',
          message: 'Write a title or note before saving.',
          icon: Icons.info_outline_rounded,
          context: context,
          bgColor: DColors.warmAmber,
        );
        return;
      }
      _isClosing = true;
      Navigator.pop(context);
      return;
    }
    _isClosing = true;
    Navigator.pop(context, _SecretEditorResult(saved: built));
  }

  Future<void> _pickCategory() async {
    final result = await showCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedCategory: _selectedCategory,
      allowAllOption: true,
      title: 'Select category',
    );
    if (!mounted) return;
    if (result is CategoryModel) {
      setState(() => _selectedCategory = result);
    } else if (result == CategoryPickerAction.all) {
      setState(() => _selectedCategory = null);
    }
  }

  Future<void> _openCustomColorPicker() async {
    final picked = await DColorPickerModal.show(
      context: context,
      initialColor: _selectedColor,
    );
    if (picked != null && mounted) {
      setState(() => _selectedColor = picked);
    }
  }

  Future<void> _confirmDelete() async {
    if (widget.existing == null) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete note?',
      message: '"${widget.existing!.title}" will be permanently erased.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed && mounted && !_isClosing) {
      _isClosing = true;
      Navigator.pop(context, const _SecretEditorResult(deleted: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final baseBg = isDark ? DColors.bgDark : DColors.bgLight;
    final tintedBg = Color.alphaBlend(
      _selectedColor.withValues(alpha: isDark ? 0.06 : 0.04),
      baseBg,
    );
    final categoryColor = _selectedCategory == null
        ? secondaryInk
        : Color(_selectedCategory!.color);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleExit();
        }
      },
      child: Scaffold(
        backgroundColor: tintedBg,
        appBar: DAppBar(
          showBackArrow: true,
          leadingOnPressed: _handleExit,
          actions: [
            ListenableBuilder(
              listenable: _bodyController,
              builder: (_, _) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Undo',
                      icon: const Icon(Icons.undo_rounded),
                      onPressed: _bodyController.hasUndo
                          ? _bodyController.undo
                          : null,
                    ),
                    IconButton(
                      tooltip: 'Redo',
                      icon: const Icon(Icons.redo_rounded),
                      onPressed: _bodyController.hasRedo
                          ? _bodyController.redo
                          : null,
                    ),
                  ],
                );
              },
            ),
            IconButton(
              tooltip: _isPinned ? 'Unpin' : 'Pin',
              icon: Icon(
                _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: _isPinned ? DColors.warmAmber : null,
              ),
              onPressed: () => setState(() => _isPinned = !_isPinned),
            ),
            IconButton(
              tooltip: 'Save',
              icon: const Icon(Icons.check_rounded, color: DColors.primary),
              onPressed: () => _saveAndClose(requireContent: true),
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DSizes.defaultSpace,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLines: null,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    filled: false,
                    fillColor: Colors.transparent,
                    hintText: 'Title',
                    hintStyle: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: secondaryInk.withValues(alpha: 0.55),
                        ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: DSizes.xs),
                InkWell(
                  borderRadius: BorderRadius.circular(
                    DSizes.borderRadiusSm + 2,
                  ),
                  onTap: _pickCategory,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusSm + 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.folder_outlined,
                          size: 13,
                          color: categoryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _selectedCategory?.name ?? 'No category',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: categoryColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 15,
                          color: categoryColor,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: DSizes.sm),
                Expanded(
                  child: QuillEditor.basic(
                    controller: _bodyController,
                    focusNode: _bodyFocusNode,
                    scrollController: _bodyScrollController,
                    config: QuillEditorConfig(
                      placeholder: 'Start writing...',
                      expands: true,
                      padding: const EdgeInsets.only(bottom: DSizes.lg),
                      contextMenuBuilder: (context, rawEditorState) {
                        return AdaptiveTextSelectionToolbar.buttonItems(
                          anchors: rawEditorState.contextMenuAnchors,
                          buttonItems: rawEditorState.contextMenuButtonItems,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_showColorBar)
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: isDark
                        ? DColors.darkSurfaceSubtle
                        : DColors.lightSurfaceSubtle,
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? DColors.darkBorder
                            : DColors.lightBorder,
                        width: DSizes.hairlineBorder,
                      ),
                    ),
                  ),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: DSizes.defaultSpace,
                      vertical: 8,
                    ),
                    children: [
                      GestureDetector(
                        onTap: _openCustomColorPicker,
                        child: Container(
                          width: 32,
                          height: 32,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? DColors.darkBorder
                                  : DColors.lightBorder,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.colorize_rounded,
                            size: 16,
                            color: DColors.primary,
                          ),
                        ),
                      ),
                      for (final swatch in categoryColorSwatches) ...[
                        GestureDetector(
                          onTap: () => setState(() => _selectedColor = swatch),
                          child: Container(
                            width: 32,
                            height: 32,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: swatch,
                              shape: BoxShape.circle,
                              border:
                                  _selectedColor.toARGB32() == swatch.toARGB32()
                                  ? Border.all(
                                      color: isDark
                                          ? DColors.white
                                          : DColors.black,
                                      width: 2.2,
                                    )
                                  : null,
                            ),
                            child:
                                _selectedColor.toARGB32() == swatch.toARGB32()
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: swatch.computeLuminance() > 0.55
                                        ? Colors.black
                                        : Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (_showFormattingBar && !_showColorBar)
                Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? DColors.darkSurfaceSubtle
                        : DColors.lightSurfaceSubtle,
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? DColors.darkBorder
                            : DColors.lightBorder,
                        width: DSizes.hairlineBorder,
                      ),
                    ),
                  ),
                  child: QuillSimpleToolbar(
                    controller: _bodyController,
                    config: QuillSimpleToolbarConfig(
                      multiRowsDisplay: false,
                      color: Colors.transparent,
                      sectionDividerColor: isDark
                          ? DColors.darkBorder
                          : DColors.lightBorder,
                      buttonOptions: QuillSimpleToolbarButtonOptions(
                        fontSize: QuillToolbarFontSizeButtonOptions(
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: isDark
                                    ? DColors.darkInkPrimary
                                    : DColors.lightInkPrimary,
                              ),
                        ),
                        selectHeaderStyleDropdownButton:
                            QuillToolbarSelectHeaderStyleDropdownButtonOptions(
                              textStyle: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? DColors.darkInkPrimary
                                        : DColors.lightInkPrimary,
                                  ),
                            ),
                      ),
                      iconTheme: QuillIconTheme(
                        iconButtonSelectedData: IconButtonData(
                          color: DColors.white,
                        ),
                        iconButtonUnselectedData: IconButtonData(
                          color: isDark
                              ? DColors.darkInkPrimary
                              : DColors.lightInkPrimary,
                        ),
                      ),
                      showFontFamily: false,
                      showSearchButton: false,
                      showSubscript: false,
                      showSuperscript: false,
                      showInlineCode: false,
                      showCodeBlock: false,
                      showLink: false,
                      showUndo: false,
                      showRedo: false,
                      showAlignmentButtons: true,
                      showColorButton: true,
                      showBackgroundColorButton: true,
                      showHeaderStyle: true,
                      showListCheck: true,
                      showClearFormat: true,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DSizes.sm,
                  vertical: DSizes.xs,
                ),
                decoration: BoxDecoration(
                  color: isDark ? DColors.cardDark : DColors.cardLight,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? DColors.darkBorder : DColors.lightBorder,
                      width: DSizes.hairlineBorder,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Text formatting',
                      icon: Icon(
                        Icons.text_fields_rounded,
                        color: (_showFormattingBar && !_showColorBar)
                            ? DColors.primary
                            : null,
                      ),
                      onPressed: () => setState(() {
                        _showColorBar = false;
                        _showFormattingBar = !_showFormattingBar;
                      }),
                    ),
                    IconButton(
                      tooltip: 'Note color',
                      icon: Icon(
                        Icons.palette_outlined,
                        color: _showColorBar ? DColors.primary : _selectedColor,
                      ),
                      onPressed: () => setState(() {
                        _showColorBar = !_showColorBar;
                        if (_showColorBar) _showFormattingBar = false;
                      }),
                    ),
                    IconButton(
                      tooltip: 'Copy text',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () {
                        final plain = NoteRichText.formattedPlainText(
                          _bodyController.document,
                        );
                        if (plain.isEmpty) return;
                        Clipboard.setData(ClipboardData(text: plain));
                        DHelperFunctions.showSnackBar(
                          title: 'Copied',
                          message: 'Note copied to clipboard',
                          icon: Icons.copy_rounded,
                          context: context,
                          bgColor: DColors.primary,
                        );
                      },
                    ),
                    const Spacer(),
                    if (widget.existing != null)
                      IconButton(
                        tooltip: 'Delete note',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: DColors.terracotta,
                        ),
                        onPressed: _confirmDelete,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
