import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/profile/widgets/pin_entry_sheet.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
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
  final Set<String> _revealedIds = <String>{};

  bool _isUnlocked = false;
  bool _isLoading = true;
  bool _isAuthenticating = false;
  bool _isSearchVisible = false;
  String _query = '';
  String? _selectedTag;
  List<SecretNote> _notes = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
        _revealedIds.clear();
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
            UserService.lockEnabled = true;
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

      if (UserService.biometricEnabled &&
          await _lockService.canUseBiometrics()) {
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

  List<SecretNote> get _filteredNotes {
    final q = _query.trim().toLowerCase();
    return _notes.where((note) {
      if (_selectedTag != null && note.tag != _selectedTag) return false;
      if (q.isEmpty) return true;
      return note.title.toLowerCase().contains(q) ||
          note.tag.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openEditor({SecretNote? existing}) async {
    final saved = await showAppSheet<SecretNote>(
      context: context,
      builder: (_) => _SecretNoteFormSheet(existing: existing),
    );
    if (saved == null || !mounted) return;
    await _vaultService.saveNote(saved);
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
    _revealedIds.remove(note.id);
    final updated = await _vaultService.getNotes();
    if (mounted) setState(() => _notes = updated);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final filtered = _filteredNotes;

    return Scaffold(
      appBar: DAppBar(
        showBackArrow: true,
        title: const Text('Secret Vault'),
        actions: [
          if (_isUnlocked)
            IconButton(
              tooltip: _isSearchVisible ? 'Hide search' : 'Search secrets',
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
          ? DEmptyState(
              icon: Icons.lock_outline_rounded,
              title: 'Vault locked',
              subtitle: 'Authenticate to view your encrypted notes.',
              actionLabel: 'Unlock Vault',
              onAction: _authenticate,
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
                      hintText: 'Search title or tag...',
                      prefixIcon: Icons.search_rounded,
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(
                    DSizes.defaultSpace,
                    DSizes.xs,
                    DSizes.defaultSpace,
                    DSizes.sm,
                  ),
                  child: Row(
                    children: [
                      DOptionChip(
                        compact: true,
                        label: 'All',
                        selected: _selectedTag == null,
                        onTap: () => setState(() => _selectedTag = null),
                      ),
                      for (final tag in SecretNote.vaultTags) ...[
                        const SizedBox(width: DSizes.xs),
                        DOptionChip(
                          compact: true,
                          label: tag,
                          selected: _selectedTag == tag,
                          onTap: () => setState(
                            () =>
                                _selectedTag = _selectedTag == tag ? null : tag,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? DEmptyState(
                          icon: Icons.enhanced_encryption_outlined,
                          title: _notes.isEmpty
                              ? 'No secret notes yet'
                              : 'No matching secrets',
                          subtitle: _notes.isEmpty
                              ? 'Store sensitive notes encrypted on this device, excluded from plain backups.'
                              : 'Try clearing your search or tag filter.',
                          actionLabel: _notes.isEmpty
                              ? 'Add secret note'
                              : null,
                          onAction: _notes.isEmpty ? () => _openEditor() : null,
                        )
                      : ListView.separated(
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
                            final isRevealed = _revealedIds.contains(note.id);
                            final editedAt = DateTime.tryParse(note.updatedAt);
                            final editedLabel = editedAt == null
                                ? 'Just now'
                                : DateFormat('d MMM')
                                      .format(editedAt.toLocal());

                            return Container(
                              padding: const EdgeInsets.all(DSizes.md),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? DColors.cardDark
                                    : DColors.cardLight,
                                borderRadius: BorderRadius.circular(
                                  DSizes.cardRadius,
                                ),
                                border: Border.all(
                                  color: isDark
                                      ? DColors.darkBorder
                                      : DColors.lightBorder,
                                  width: DSizes.hairlineBorder,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          note.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      _VaultIconAction(
                                        icon: isRevealed
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        tooltip: isRevealed ? 'Hide' : 'Reveal',
                                        color: DColors.primary,
                                        onPressed: () {
                                          setState(() {
                                            if (isRevealed) {
                                              _revealedIds.remove(note.id);
                                            } else {
                                              _revealedIds.add(note.id);
                                            }
                                          });
                                        },
                                      ),
                                      _VaultIconAction(
                                        icon: Icons.copy_rounded,
                                        tooltip: 'Copy',
                                        color: secondaryInk,
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: note.body),
                                          );
                                          DHelperFunctions.showSnackBar(
                                            title: 'Copied',
                                            message: 'Secret note copied to clipboard',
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
                                        onPressed: () => _togglePin(note),
                                      ),
                                      _VaultIconAction(
                                        icon: Icons.edit_outlined,
                                        tooltip: 'Edit',
                                        color: secondaryInk,
                                        onPressed: () =>
                                            _openEditor(existing: note),
                                      ),
                                      _VaultIconAction(
                                        icon: Icons.delete_outline_rounded,
                                        tooltip: 'Delete',
                                        color: DColors.terracotta,
                                        onPressed: () => _deleteNote(note),
                                      ),
                                    ],
                                  ),
                                  if (note.body.isNotEmpty) ...[
                                    const SizedBox(height: DSizes.xs),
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
                                        borderRadius: BorderRadius.circular(
                                          DSizes.borderRadiusMd,
                                        ),
                                      ),
                                      child: Text(
                                        isRevealed ? note.body : '••••••••••••',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: isRevealed
                                                  ? null
                                                  : secondaryInk,
                                              letterSpacing: isRevealed
                                                  ? 0
                                                  : 2.0,
                                            ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: DSizes.sm),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: DColors.primary.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            DSizes.borderRadiusSm + 2,
                                          ),
                                        ),
                                        child: Text(
                                          note.tag,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: DColors.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'Edited $editedLabel',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(color: secondaryInk),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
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
                  btnTitle: 'New secret note',
                  icon: Icons.add_rounded,
                  width: double.infinity,
                  btnColor: DColors.primary,
                  textColor: DColors.black,
                  iconColor: DColors.black,
                  onTap: () => _openEditor(),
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

class _SecretNoteFormSheet extends StatefulWidget {
  const _SecretNoteFormSheet({this.existing});

  final SecretNote? existing;

  @override
  State<_SecretNoteFormSheet> createState() => _SecretNoteFormSheetState();
}

class _SecretNoteFormSheetState extends State<_SecretNoteFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late String _selectedTag;
  late bool _isPinned;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existing?.title ?? '',
    );
    _bodyController = TextEditingController(text: widget.existing?.body ?? '');
    _selectedTag = widget.existing?.tag ?? 'Personal';
    _isPinned = widget.existing?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now().toIso8601String();
    Navigator.pop(
      context,
      SecretNote(
        id:
            widget.existing?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        updatedAt: now,
        tag: _selectedTag,
        isPinned: _isPinned,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DSheetBody(
      title: widget.existing == null ? 'New secret note' : 'Edit secret note',
      subtitle: 'Encrypted on this device using Android Keystore',
      icon: Icons.enhanced_encryption_outlined,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DTextFormField(
              controller: _titleController,
              title: 'Title',
              hintText: 'e.g. Recovery codes or Wi-Fi',
              prefixIcon: Icons.title_rounded,
              isRequired: true,
              textCapitalization: TextCapitalization.sentences,
              validator: (val) =>
                  (val == null || val.trim().isEmpty) ? 'Enter a title' : null,
            ),
            DTextFormField(
              controller: _bodyController,
              title: 'Secret Note',
              hintText: 'Write sensitive details...',
              prefixIcon: Icons.notes_rounded,
              maxlines: 4,
              textCapitalization: TextCapitalization.sentences,
            ),
            Text(
              'Tag',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: DSizes.xs),
            Wrap(
              spacing: DSizes.xs,
              runSpacing: DSizes.xs,
              children: SecretNote.vaultTags.map((tag) {
                return DOptionChip(
                  compact: true,
                  label: tag,
                  selected: _selectedTag == tag,
                  onTap: () => setState(() => _selectedTag = tag),
                );
              }).toList(),
            ),
            const SizedBox(height: DSizes.md),
            Row(
              children: [
                const Icon(
                  Icons.push_pin_outlined,
                  size: 18,
                  color: DColors.warmAmber,
                ),
                const SizedBox(width: DSizes.sm),
                Expanded(
                  child: Text(
                    'Pin to top',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Switch(
                  value: _isPinned,
                  onChanged: (value) => setState(() => _isPinned = value),
                ),
              ],
            ),
            const SizedBox(height: DSizes.md),
            DButton(
              btnTitle: widget.existing == null
                  ? 'Save secret'
                  : 'Save changes',
              icon: Icons.check_rounded,
              width: double.infinity,
              btnColor: DColors.primary,
              textColor: DColors.black,
              iconColor: DColors.black,
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}
