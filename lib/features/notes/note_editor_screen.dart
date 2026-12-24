import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as m;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/category_colors.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/note_media_service.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/services/permission_handler.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/notes/note_drawing_screen.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';
import 'package:planora/features/notes/widgets/note_attachments_strip.dart';
import 'package:planora/features/task/add_task.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/color_picker_modal.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/sheet_option_card.dart';
import 'package:share_plus/share_plus.dart';

/// Result returned from [NoteEditorScreen] to [NotesScreen].
class NoteEditorResult {
  const NoteEditorResult({this.saved, this.deleted = false});

  final NoteModel? saved;
  final bool deleted;
}

/// Full-screen symbol-free WYSIWYG note editor powered by `flutter_quill`.
/// Supports both regular [NoteModel] notes and encrypted [SecretNote] vault notes.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({
    super.key,
    required this.categories,
    this.note,
    this.dailyDate,
    this.initialTitle,
    this.vaultNote,
    this.onSaveVaultNote,
    this.onDeleteVaultNote,
    this.onMoveVaultNoteToNotes,
  });

  final List<CategoryModel> categories;
  final NoteModel? note;
  final String? dailyDate;
  final String? initialTitle;
  final SecretNote? vaultNote;
  final Future<void> Function(SecretNote saved)? onSaveVaultNote;
  final Future<void> Function(String id)? onDeleteVaultNote;
  final Future<void> Function(SecretNote note)? onMoveVaultNoteToNotes;

  bool get isVaultMode => vaultNote != null || onSaveVaultNote != null;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final QuillController _bodyController;
  final TextEditingController _inNoteSearchController = TextEditingController();
  final FocusNode _bodyFocusNode = FocusNode();
  final ScrollController _bodyScrollController = ScrollController();

  Timer? _autoSaveTimer;
  int? _noteId;
  String? _vaultNoteId;
  late String _createdAt;
  late String _updatedAt;
  late String _lastSavedTitle;
  late String _lastSavedBody;
  late int _lastSavedColor;
  String? _lastSavedCategoryId;
  late bool _lastSavedIsPinned;
  late List<NoteAttachment> _lastSavedAttachments;

  late Color _selectedColor;
  CategoryModel? _selectedCategory;
  late bool _isPinned;
  late List<NoteAttachment> _attachments;
  bool _showFormattingBar = true;
  bool _showColorBar = false;
  bool _showInNoteSearch = false;
  bool _isSaving = false;
  bool _isClosing = false;
  List<int> _matchOffsets = const <int>[];
  int _activeMatchIndex = 0;

  @override
  void initState() {
    super.initState();
    _noteId = widget.note?.id;
    _vaultNoteId = widget.vaultNote?.id;
    final nowIso = DateTime.now().toIso8601String();
    _createdAt = widget.note?.createdAt ?? nowIso;
    _updatedAt =
        widget.note?.updatedAt ?? widget.vaultNote?.updatedAt ?? nowIso;

    final initialTitleText =
        widget.note?.title ??
        widget.vaultNote?.title ??
        widget.initialTitle ??
        '';
    final initialBodyRaw = widget.note?.body ?? widget.vaultNote?.body ?? '';
    final initialColorValue =
        widget.note?.color ?? widget.vaultNote?.color ?? NoteModel.defaultColor;
    final initialCatId =
        widget.note?.categoryId ?? widget.vaultNote?.categoryId;
    final initialPinned =
        widget.note?.isPinned ?? widget.vaultNote?.isPinned ?? false;

    _titleController = TextEditingController(text: initialTitleText);
    _bodyController = QuillController(
      document: NoteRichText.decodeToDocument(initialBodyRaw),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _selectedColor = Color(initialColorValue);
    final matches = widget.categories
        .where((c) => c.id == initialCatId)
        .toList();
    _selectedCategory = matches.isEmpty ? null : matches.first;
    _isPinned = initialPinned;
    _attachments = List<NoteAttachment>.from(
      widget.note?.attachments ?? const [],
    );

    _lastSavedTitle = _titleController.text.trim();
    _lastSavedBody = NoteRichText.encodeDocument(_bodyController.document);
    _lastSavedColor = _selectedColor.toARGB32();
    _lastSavedCategoryId = _selectedCategory?.id;
    _lastSavedIsPinned = _isPinned;
    _lastSavedAttachments = List<NoteAttachment>.from(_attachments);

    _titleController.addListener(_scheduleAutoSave);
    _bodyController.addListener(_scheduleAutoSave);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _titleController.removeListener(_scheduleAutoSave);
    _bodyController.removeListener(_scheduleAutoSave);
    _titleController.dispose();
    _inNoteSearchController.dispose();
    _bodyController.dispose();
    _bodyFocusNode.dispose();
    _bodyScrollController.dispose();
    super.dispose();
  }

  void _scheduleAutoSave() {
    if (_isClosing) return;
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer(
      const Duration(milliseconds: 1200),
      () => _persistNote(showFeedback: false),
    );
  }

  String _timestampLabel() {
    final parsed = DateTime.tryParse(_updatedAt)?.toLocal() ?? DateTime.now();
    final now = DateTime.now();
    final isToday =
        parsed.year == now.year &&
        parsed.month == now.month &&
        parsed.day == now.day;
    final timeStr = DateFormat('h:mm a').format(parsed).toLowerCase();
    return isToday
        ? 'Today $timeStr'
        : '${DateFormat('d MMM').format(parsed)}, $timeStr';
  }

  NoteModel? _buildNoteIfValid() {
    var title = _titleController.text.trim();
    final plain = _bodyController.document.toPlainText().trim();
    if (title.isEmpty && plain.isEmpty && _attachments.isEmpty) return null;
    if (title.isEmpty) {
      title = plain.isNotEmpty ? plain.split('\n').first.trim() : 'Media Note';
      if (title.length > 48) {
        title = '${title.substring(0, 48)}…';
      }
    }
    final encodedBody = NoteRichText.encodeDocument(_bodyController.document);
    final now = DateTime.now().toIso8601String();
    return NoteModel(
      id: _noteId,
      title: title,
      body: encodedBody,
      color: _selectedColor.toARGB32(),
      categoryId: _selectedCategory?.id,
      isPinned: _isPinned,
      attachments: List<NoteAttachment>.unmodifiable(_attachments),
      dailyDate: widget.note?.dailyDate ?? widget.dailyDate,
      createdAt: _createdAt,
      updatedAt: now,
    );
  }

  bool _hasUnsavedChanges() {
    final currentTitle = _titleController.text.trim();
    final currentBody = NoteRichText.encodeDocument(_bodyController.document);
    return currentTitle != _lastSavedTitle ||
        currentBody != _lastSavedBody ||
        _selectedColor.toARGB32() != _lastSavedColor ||
        _selectedCategory?.id != _lastSavedCategoryId ||
        _isPinned != _lastSavedIsPinned ||
        !listEquals(_attachments, _lastSavedAttachments);
  }

  Future<void> _persistNote({required bool showFeedback}) async {
    if (_isClosing || _isSaving) return;
    final built = _buildNoteIfValid();
    if (built == null) {
      if (showFeedback && mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Empty note',
          message: 'Write a title or note before saving.',
          icon: Icons.info_outline_rounded,
          context: context,
          bgColor: DColors.warmAmber,
        );
      }
      return;
    }
    if (!_hasUnsavedChanges()) {
      if (showFeedback && mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Saved',
          message: 'All changes are saved.',
          icon: Icons.check_circle_outline_rounded,
          context: context,
          bgColor: DColors.forestSage,
        );
      }
      return;
    }

    _isSaving = true;
    try {
      if (widget.isVaultMode) {
        final vId =
            _vaultNoteId ?? DateTime.now().microsecondsSinceEpoch.toString();
        _vaultNoteId = vId;
        final secret = SecretNote(
          id: vId,
          title: built.title,
          body: built.body,
          updatedAt: built.updatedAt,
          color: built.color,
          categoryId: built.categoryId,
          isPinned: built.isPinned,
        );
        if (widget.onSaveVaultNote != null) {
          await widget.onSaveVaultNote!(secret);
        } else {
          await SecretVaultService().saveNote(secret);
        }
      } else {
        final repo = context.read<NotesBloc>().notesRepo;
        if (_noteId == null) {
          final newId = await repo.insertNote(built);
          _noteId = newId;
        } else {
          await repo.updateNote(built.copyWith(id: _noteId));
        }
      }
      if (!mounted) return;
      setState(() {
        _updatedAt = built.updatedAt;
        _lastSavedTitle = _titleController.text.trim();
        _lastSavedBody = built.body;
        _lastSavedColor = built.color;
        _lastSavedCategoryId = built.categoryId;
        _lastSavedIsPinned = built.isPinned;
        _lastSavedAttachments = List<NoteAttachment>.from(built.attachments);
      });
      if (showFeedback) {
        DHelperFunctions.showSnackBar(
          title: 'Saved',
          message: 'Note saved in place.',
          icon: Icons.check_circle_outline_rounded,
          context: context,
          bgColor: DColors.forestSage,
        );
      }
    } finally {
      _isSaving = false;
    }
  }

  Future<void> _handleExit() async {
    if (_isClosing) return;
    _autoSaveTimer?.cancel();
    if (_hasUnsavedChanges()) {
      await _persistNote(showFeedback: false);
    }
    if (!mounted) return;
    _isClosing = true;
    Navigator.pop(context);
  }

  Future<void> _openMediaSheet() async {
    await showAppSheet<void>(
      context: context,
      builder: (ctx) => DSheetBody(
        title: 'Add to Note',
        subtitle: 'Attach an image, drawing, or voice recording',
        scrollable: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSheetOptionCard(
              icon: Icons.photo_library_outlined,
              iconColor: DColors.primary,
              title: 'Image from gallery',
              subtitle: 'Pick a photo stored on your device',
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.photo_camera_outlined,
              iconColor: DColors.indigoAccent,
              title: 'Take a photo',
              subtitle: 'Capture a new photo with the camera',
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.brush_outlined,
              iconColor: DColors.warmAmber,
              title: 'Drawing',
              subtitle: 'Sketch freely on a blank canvas',
              onTap: () {
                Navigator.pop(ctx);
                _openDrawingCanvas();
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.mic_none_rounded,
              iconColor: DColors.forestSage,
              title: 'Voice recording',
              subtitle: 'Record an offline audio memo',
              onTap: () {
                Navigator.pop(ctx);
                _recordVoiceClip();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 85);
      if (picked == null || !mounted) return;
      final savedPath = await NoteMediaService().saveImageFile(picked.path);
      if (!mounted) return;
      setState(() {
        _attachments = [
          ..._attachments,
          NoteAttachment(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            type: NoteAttachmentType.image,
            path: savedPath,
            createdAt: DateTime.now().toIso8601String(),
          ),
        ];
      });
      _scheduleAutoSave();
    } catch (_) {
      if (!mounted) return;
      DHelperFunctions.showSnackBar(
        title: 'Image',
        message: 'Could not attach image.',
        icon: Icons.error_outline_rounded,
        context: context,
        bgColor: DColors.terracotta,
      );
    }
  }

  Future<void> _openDrawingCanvas() async {
    final path = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const NoteDrawingScreen()),
    );
    if (path == null || !mounted) return;
    setState(() {
      _attachments = [
        ..._attachments,
        NoteAttachment(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          type: NoteAttachmentType.drawing,
          path: path,
          createdAt: DateTime.now().toIso8601String(),
        ),
      ];
    });
    _scheduleAutoSave();
  }

  Future<void> _recordVoiceClip() async {
    final clip = await showVoiceRecorderSheet(context);
    if (clip == null || !mounted) return;
    setState(() => _attachments = [..._attachments, clip]);
    _scheduleAutoSave();
  }

  void _removeAttachment(NoteAttachment item) {
    setState(() {
      _attachments = _attachments.where((a) => a.id != item.id).toList();
    });
    NoteMediaService().deleteFileIfExists(item.path);
    _scheduleAutoSave();
  }

  void _toggleChecklistLine() {
    final currentAttrs = _bodyController.getSelectionStyle().attributes;
    final hasCheck =
        currentAttrs.containsKey(Attribute.list.key) &&
        (currentAttrs[Attribute.list.key]?.value == 'unchecked' ||
            currentAttrs[Attribute.list.key]?.value == 'checked');
    _bodyController.formatSelection(
      hasCheck
          ? Attribute.clone(Attribute.unchecked, null)
          : Attribute.unchecked,
    );
  }

  void _updateInNoteMatches(String query, {bool jump = true}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _matchOffsets = const <int>[];
        _activeMatchIndex = 0;
      });
      return;
    }
    final plain = _bodyController.document.toPlainText().toLowerCase();
    final found = <int>[];
    var start = 0;
    while (true) {
      final idx = plain.indexOf(q, start);
      if (idx == -1) break;
      found.add(idx);
      start = idx + q.length;
    }
    setState(() {
      _matchOffsets = found;
      _activeMatchIndex = 0;
    });
    if (jump && found.isNotEmpty) {
      _jumpToMatch(0, q.length);
    }
  }

  void _jumpToMatch(int index, int length) {
    if (_matchOffsets.isEmpty) return;
    final safeIdx = index % _matchOffsets.length;
    final offset = _matchOffsets[safeIdx];
    setState(() => _activeMatchIndex = safeIdx);
    _bodyController.updateSelection(
      TextSelection(baseOffset: offset, extentOffset: offset + length),
      ChangeSource.local,
    );
  }

  Future<void> _openReminderOrTaskSheet() async {
    await showAppSheet<void>(
      context: context,
      builder: (ctx) => DSheetBody(
        title: 'Remind or Convert',
        subtitle: 'Set a local alert or turn this note into a task',
        scrollable: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSheetOptionCard(
              icon: Icons.notifications_active_outlined,
              iconColor: DColors.primary,
              title: 'Schedule quick reminder',
              subtitle: 'Pick date & time for a local notification',
              onTap: () {
                Navigator.pop(ctx);
                _scheduleQuickReminder();
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.add_task_rounded,
              iconColor: DColors.forestSage,
              title: 'Convert to task',
              subtitle: 'Open New Task pre-filled with this note',
              onTap: () {
                Navigator.pop(ctx);
                _convertToTask();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickQuillTextOrBgColor(
    QuillController controller,
    bool isBackground,
  ) async {
    final isDark = DHelperFunctions.isDarkMode(context);
    final swatches = <Color>[
      if (isDark) DColors.white else DColors.black,
      DColors.primary,
      DColors.terracotta,
      DColors.forestSage,
      DColors.warmAmber,
      DColors.indigoAccent,
      DColors.info,
      DColors.tertiary,
    ];

    void applyColor(Color? color) {
      if (color == null) {
        controller.formatSelection(
          isBackground
              ? const BackgroundAttribute(null)
              : const ColorAttribute(null),
        );
        return;
      }
      final hex =
          '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
      controller.formatSelection(
        isBackground ? BackgroundAttribute(hex) : ColorAttribute(hex),
      );
    }

    await showAppSheet<void>(
      context: context,
      builder: (ctx) => DSheetBody(
        title: isBackground ? 'Highlight color' : 'Text color',
        subtitle: 'Choose a swatch or pick a custom color',
        scrollable: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: DSizes.sm,
              runSpacing: DSizes.sm,
              children: [
                for (final swatch in swatches)
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      applyColor(swatch);
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: swatch,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? DColors.darkBorder
                              : DColors.lightBorder,
                          width: DSizes.hairlineBorder,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: DSizes.md),
            DSheetOptionCard(
              icon: Icons.color_lens_outlined,
              iconColor: DColors.primary,
              title: 'Custom color',
              subtitle: 'Open full spectrum color picker',
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await DColorPickerModal.show(
                  context: context,
                  initialColor: DColors.primary,
                );
                if (picked != null && mounted) {
                  applyColor(picked);
                }
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.format_color_reset_rounded,
              iconColor: DColors.terracotta,
              title: 'Reset to default',
              subtitle: isBackground
                  ? 'Remove text highlight color'
                  : 'Use default theme text color',
              onTap: () {
                Navigator.pop(ctx);
                applyColor(null);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMoreSheet() async {
    final hasId = widget.isVaultMode ? _vaultNoteId != null : _noteId != null;
    await showAppSheet<void>(
      context: context,
      builder: (ctx) => DSheetBody(
        title: 'Note Options',
        subtitle: 'Organize, export, or manage this note',
        scrollable: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSheetOptionCard(
              icon: _isPinned
                  ? Icons.push_pin_rounded
                  : Icons.push_pin_outlined,
              iconColor: DColors.warmAmber,
              title: _isPinned ? 'Unpin note' : 'Pin note',
              subtitle: _isPinned
                  ? 'Remove from the pinned section'
                  : 'Keep this note at the top',
              onTap: () {
                Navigator.pop(ctx);
                setState(() => _isPinned = !_isPinned);
                _scheduleAutoSave();
              },
            ),
            const SizedBox(height: DSizes.sm),
            if (widget.isVaultMode)
              DSheetOptionCard(
                icon: Icons.lock_open_rounded,
                iconColor: DColors.primary,
                title: 'Remove lock (Move to Notes)',
                subtitle: 'Return this note to regular Notes',
                onTap: () async {
                  Navigator.pop(ctx);
                  final built = _buildNoteIfValid();
                  if (built == null || _vaultNoteId == null) return;
                  final secret = SecretNote(
                    id: _vaultNoteId!,
                    title: built.title,
                    body: built.body,
                    updatedAt: built.updatedAt,
                    color: built.color,
                    categoryId: built.categoryId,
                    isPinned: built.isPinned,
                  );
                  if (widget.onMoveVaultNoteToNotes != null) {
                    _autoSaveTimer?.cancel();
                    _isClosing = true;
                    await widget.onMoveVaultNoteToNotes!(secret);
                    if (mounted) Navigator.pop(context);
                  }
                },
              )
            else
              DSheetOptionCard(
                icon: Icons.lock_outline_rounded,
                iconColor: DColors.primary,
                title: 'Move to Secret Vault',
                subtitle: 'Protect this note inside your PIN-locked Vault',
                onTap: () {
                  Navigator.pop(ctx);
                  _moveToSecretVault();
                },
              ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.copy_rounded,
              iconColor: DColors.indigoAccent,
              title: 'Copy note',
              subtitle: 'Copy title and text to clipboard',
              onTap: () {
                Navigator.pop(ctx);
                _copyNote();
              },
            ),
            const SizedBox(height: DSizes.sm),
            DSheetOptionCard(
              icon: Icons.share_outlined,
              iconColor: DColors.forestSage,
              title: 'Share note',
              subtitle: 'Send plain text to another app',
              onTap: () {
                Navigator.pop(ctx);
                _shareNote();
              },
            ),
            if (hasId) ...[
              const SizedBox(height: DSizes.sm),
              DSheetOptionCard(
                icon: Icons.delete_outline_rounded,
                iconColor: DColors.terracotta,
                title: 'Delete note',
                subtitle: 'Permanently remove this note',
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmDelete();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _scheduleQuickReminder() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365 * 3)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
    );
    if (time == null || !mounted) return;

    final scheduled = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!scheduled.isAfter(DateTime.now())) {
      DHelperFunctions.showSnackBar(
        title: 'Invalid time',
        message: 'Choose a time in the future.',
        icon: Icons.schedule_rounded,
        context: context,
        bgColor: DColors.warmAmber,
      );
      return;
    }
    final granted = await AppPermissions.requestNotificationPermissions();
    if (!mounted) return;
    if (!granted) {
      DHelperFunctions.showSnackBar(
        title: 'Notifications disabled',
        message: 'Enable notification permission in Settings to get reminders.',
        icon: Icons.notifications_off_outlined,
        context: context,
        bgColor: DColors.warmAmber,
      );
      return;
    }

    final title = _titleController.text.trim().isEmpty
        ? 'Note Reminder'
        : _titleController.text.trim();
    final body = _bodyController.document.toPlainText().trim();
    final notifId =
        (_noteId ?? DateTime.now().millisecondsSinceEpoch % 100000) + 500000;
    await NotificationService().scheduleNotification(
      id: notifId,
      title: '📝 $title',
      body: body.isEmpty ? 'Scheduled note reminder' : body,
      scheduledTime: scheduled,
    );
    if (!mounted) return;
    DHelperFunctions.showSnackBar(
      title: 'Reminder Scheduled',
      message: DateFormat('d MMM, h:mm a').format(scheduled),
      icon: Icons.notifications_active_outlined,
      context: context,
      bgColor: DColors.forestSage,
    );
  }

  void _convertToTask() {
    final title = _titleController.text.trim();
    final body = _bodyController.document.toPlainText().trim();
    DHelperFunctions.navigateToScreen(
      context,
      AddTaskScreen(
        initialTitle: title.isEmpty ? null : title,
        initialNote: body.isEmpty ? null : body,
        initialCategoryId: _selectedCategory?.id,
      ),
    );
  }

  Future<void> _moveToSecretVault() async {
    final built = _buildNoteIfValid();
    if (built == null) {
      DHelperFunctions.showSnackBar(
        title: 'Empty note',
        message: 'Write something before moving to Secret Vault.',
        icon: Icons.info_outline_rounded,
        context: context,
        bgColor: DColors.warmAmber,
      );
      return;
    }
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Move to Secret Vault?',
      message: 'This note will be moved into your PIN-locked Secret Vault and removed from regular Notes.',
      confirmLabel: 'Move',
      icon: Icons.lock_outline_rounded,
    );
    if (!confirmed || !mounted) return;

    _autoSaveTimer?.cancel();
    final vault = SecretVaultService();
    final moved = SecretNote(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: built.title,
      body: built.body,
      updatedAt: built.updatedAt,
      color: built.color,
      categoryId: built.categoryId,
      isPinned: built.isPinned,
    );
    await vault.saveNote(moved);

    if (_noteId != null && mounted) {
      await context.read<NotesBloc>().notesRepo.deleteNote(_noteId!);
    }
    if (!mounted) return;
    _isClosing = true;
    DHelperFunctions.showSnackBar(
      title: 'Moved to Vault',
      message: '"${built.title}" is now in Secret Vault.',
      icon: Icons.lock_outline_rounded,
      context: context,
      bgColor: DColors.primary,
    );
    Navigator.pop(context);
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
      _scheduleAutoSave();
    } else if (result == CategoryPickerAction.all) {
      setState(() => _selectedCategory = null);
      _scheduleAutoSave();
    }
  }

  Future<void> _openCustomColorPicker() async {
    final picked = await DColorPickerModal.show(
      context: context,
      initialColor: _selectedColor,
    );
    if (picked != null && mounted) {
      setState(() => _selectedColor = picked);
      _scheduleAutoSave();
    }
  }

  Future<void> _shareNote() async {
    final combined = _combinedPlainText();
    if (combined.isEmpty) return;
    await SharePlus.instance.share(ShareParams(text: combined));
  }

  String _combinedPlainText() {
    final title = _titleController.text.trim();
    final body = NoteRichText.formattedPlainText(_bodyController.document);
    return [
      if (title.isNotEmpty) title,
      if (body.isNotEmpty) body,
    ].join('\n\n');
  }

  Future<void> _copyNote() async {
    final combined = _combinedPlainText();
    if (combined.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: combined));
    if (!mounted) return;
    DHelperFunctions.showSnackBar(
      title: 'Copied',
      message: 'Note copied to clipboard',
      icon: Icons.copy_rounded,
      context: context,
      bgColor: DColors.primary,
    );
  }

  Future<void> _confirmDelete() async {
    final targetId = widget.isVaultMode ? _vaultNoteId : _noteId;
    if (targetId == null) return;
    final title = _titleController.text.trim().isEmpty
        ? 'this note'
        : '"${_titleController.text.trim()}"';
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete this note?',
      message: '$title will be permanently removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      _autoSaveTimer?.cancel();
      _isClosing = true;
      if (widget.isVaultMode && _vaultNoteId != null) {
        if (widget.onDeleteVaultNote != null) {
          await widget.onDeleteVaultNote!(_vaultNoteId!);
        } else {
          await SecretVaultService().deleteNote(_vaultNoteId!);
        }
        if (mounted) {
          Navigator.pop(context, const NoteEditorResult(deleted: true));
        }
        return;
      }
      Navigator.pop(context, const NoteEditorResult(deleted: true));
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
              tooltip: _showInNoteSearch ? 'Close find' : 'Find in note',
              icon: Icon(
                Icons.search_rounded,
                color: _showInNoteSearch ? DColors.primary : null,
              ),
              onPressed: () {
                setState(() {
                  _showInNoteSearch = !_showInNoteSearch;
                  if (!_showInNoteSearch) {
                    _inNoteSearchController.clear();
                    _matchOffsets = const <int>[];
                  }
                });
              },
            ),
            IconButton(
              tooltip: 'Save & close',
              icon: const Icon(Icons.check_rounded, color: DColors.primary),
              onPressed: _handleExit,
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
                if (_showInNoteSearch)
                  Padding(
                    padding: const EdgeInsets.only(bottom: DSizes.sm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DSizes.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? DColors.cardDark : DColors.cardLight,
                        borderRadius: BorderRadius.circular(
                          DSizes.borderRadiusMd,
                        ),
                        border: Border.all(
                          color: isDark
                              ? DColors.darkBorder
                              : DColors.lightBorder,
                          width: DSizes.hairlineBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, size: 18),
                          const SizedBox(width: DSizes.xs),
                          Expanded(
                            child: TextField(
                              controller: _inNoteSearchController,
                              autofocus: true,
                              onChanged: (v) => _updateInNoteMatches(v),
                              decoration: const InputDecoration(
                                hintText: 'Find in note...',
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          if (_matchOffsets.isNotEmpty) ...[
                            Text(
                              '${_activeMatchIndex + 1}/${_matchOffsets.length}',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Previous match',
                              icon: const Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 20,
                              ),
                              onPressed: () => _jumpToMatch(
                                _activeMatchIndex - 1 + _matchOffsets.length,
                                _inNoteSearchController.text.trim().length,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Next match',
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20,
                              ),
                              onPressed: () => _jumpToMatch(
                                _activeMatchIndex + 1,
                                _inNoteSearchController.text.trim().length,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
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
                Wrap(
                  spacing: DSizes.sm,
                  runSpacing: DSizes.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ListenableBuilder(
                      listenable: _bodyController,
                      builder: (_, _) {
                        final words = NoteRichText.wordCountFromPlain(
                          _bodyController.document.toPlainText(),
                        );
                        return Text(
                          '${_timestampLabel()}  •  $words ${words == 1 ? 'word' : 'words'}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: secondaryInk),
                        );
                      },
                    ),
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
                  ],
                ),
                const SizedBox(height: DSizes.sm),
                NoteAttachmentsStrip(
                  attachments: _attachments,
                  onRemove: _removeAttachment,
                ),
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
                Builder(
                  builder: (context) {
                    final isCustomColor = !categoryColorSwatches.any(
                      (c) => c.toARGB32() == _selectedColor.toARGB32(),
                    );
                    final swatches = isCustomColor
                        ? [_selectedColor, ...categoryColorSwatches]
                        : categoryColorSwatches;
                    return Container(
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
                          for (final swatch in swatches) ...[
                            GestureDetector(
                              onTap: () {
                                if (isCustomColor &&
                                    swatch.toARGB32() ==
                                        _selectedColor.toARGB32()) {
                                  _openCustomColorPicker();
                                } else {
                                  setState(() => _selectedColor = swatch);
                                  _scheduleAutoSave();
                                }
                              },
                              child: Container(
                                width: 32,
                                height: 32,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  color: swatch,
                                  shape: BoxShape.circle,
                                  border:
                                      _selectedColor.toARGB32() ==
                                          swatch.toARGB32()
                                      ? Border.all(
                                          color: isDark
                                              ? DColors.white
                                              : DColors.black,
                                          width: 2.2,
                                        )
                                      : null,
                                ),
                                child:
                                    _selectedColor.toARGB32() ==
                                        swatch.toARGB32()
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
                    );
                  },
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
                  child: m.Theme(
                    data: m.ThemeData(
                      useMaterial3: true,
                      brightness: isDark ? Brightness.dark : Brightness.light,
                      colorScheme:
                          m.ColorScheme.fromSeed(
                            seedColor: DColors.primary,
                            brightness: isDark
                                ? Brightness.dark
                                : Brightness.light,
                          ).copyWith(
                            primary: DColors.primary,
                            onPrimary: DColors.dark,
                            secondaryContainer: DColors.primary,
                            onSecondaryContainer: DColors.dark,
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
                          color: QuillToolbarColorButtonOptions(
                            customOnPressedCallback: _pickQuillTextOrBgColor,
                          ),
                          backgroundColor: QuillToolbarColorButtonOptions(
                            customOnPressedCallback: _pickQuillTextOrBgColor,
                          ),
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
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: isDark
                                          ? DColors.darkInkPrimary
                                          : DColors.lightInkPrimary,
                                    ),
                              ),
                        ),
                        iconTheme: QuillIconTheme(
                          iconButtonSelectedData: IconButtonData(
                            color: DColors.dark,
                            constraints: const BoxConstraints.tightFor(
                              width: 32,
                              height: 32,
                            ),
                            padding: EdgeInsets.zero,
                            style: const m.ButtonStyle(
                              backgroundColor: m.WidgetStatePropertyAll(
                                DColors.primary,
                              ),
                              foregroundColor: m.WidgetStatePropertyAll(
                                DColors.dark,
                              ),
                              minimumSize: m.WidgetStatePropertyAll(
                                Size(32, 32),
                              ),
                              maximumSize: m.WidgetStatePropertyAll(
                                Size(32, 32),
                              ),
                              padding: m.WidgetStatePropertyAll(
                                EdgeInsets.zero,
                              ),
                            ),
                          ),
                          iconButtonUnselectedData: IconButtonData(
                            color: isDark
                                ? DColors.darkInkPrimary
                                : DColors.lightInkPrimary,
                            constraints: const BoxConstraints.tightFor(
                              width: 32,
                              height: 32,
                            ),
                            padding: EdgeInsets.zero,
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
                    if (!widget.isVaultMode)
                      IconButton(
                        tooltip: 'Add image, drawing or audio',
                        icon: const Icon(Icons.add_box_outlined),
                        onPressed: _openMediaSheet,
                      ),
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
                      tooltip: 'Checklist',
                      icon: const Icon(Icons.check_box_outlined),
                      onPressed: _toggleChecklistLine,
                    ),
                    if (!widget.isVaultMode)
                      IconButton(
                        tooltip: 'Remind or convert to task',
                        icon: const Icon(Icons.notifications_active_outlined),
                        onPressed: _openReminderOrTaskSheet,
                      ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'More options',
                      icon: const Icon(Icons.more_vert_rounded),
                      onPressed: _openMoreSheet,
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
