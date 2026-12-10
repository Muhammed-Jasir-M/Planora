import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/category_colors.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:planora/shared/widgets/color_picker_modal.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:share_plus/share_plus.dart';

/// Result returned from [NoteEditorScreen] to [NotesScreen].
class NoteEditorResult {
  const NoteEditorResult({this.saved, this.deleted = false});

  final NoteModel? saved;
  final bool deleted;
}

/// Full-screen symbol-free WYSIWYG note editor powered by `flutter_quill`.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, required this.categories, this.note});

  final List<CategoryModel> categories;
  final NoteModel? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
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
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = QuillController(
      document: NoteRichText.decodeToDocument(widget.note?.body ?? ''),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _selectedColor = Color(widget.note?.color ?? NoteModel.defaultColor);
    final matches = widget.categories
        .where((c) => c.id == widget.note?.categoryId)
        .toList();
    _selectedCategory = matches.isEmpty ? null : matches.first;
    _isPinned = widget.note?.isPinned ?? false;

    _initialTitle = _titleController.text.trim();
    _initialEncodedBody = NoteRichText.encodeDocument(_bodyController.document);
    _initialColor = _selectedColor.toARGB32();
    _initialCategoryId = _selectedCategory?.id;
    _initialIsPinned = _isPinned;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocusNode.dispose();
    _bodyScrollController.dispose();
    super.dispose();
  }

  String _timestampLabel() {
    final parsed = widget.note == null
        ? DateTime.now()
        : (DateTime.tryParse(widget.note!.updatedAt)?.toLocal() ??
              DateTime.now());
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
    if (title.isEmpty && plain.isEmpty) return null;
    if (title.isEmpty) {
      title = plain.split('\n').first.trim();
      if (title.length > 48) {
        title = '${title.substring(0, 48)}…';
      }
    }
    final encodedBody = NoteRichText.encodeDocument(_bodyController.document);
    final now = DateTime.now().toIso8601String();
    return NoteModel(
      id: widget.note?.id,
      title: title,
      body: encodedBody,
      color: _selectedColor.toARGB32(),
      categoryId: _selectedCategory?.id,
      isPinned: _isPinned,
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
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
    final built = _buildNoteIfValid();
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
    Navigator.pop(context, NoteEditorResult(saved: built));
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
    if (widget.note == null) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete this note?',
      message: '"${widget.note!.title}" will be permanently removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      _isClosing = true;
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
              tooltip: _isPinned ? 'Unpin note' : 'Pin note',
              icon: Icon(
                _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: _isPinned ? DColors.warmAmber : null,
              ),
              onPressed: () => setState(() => _isPinned = !_isPinned),
            ),
            IconButton(
              tooltip: 'Save note',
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
                    const Spacer(),
                    IconButton(
                      tooltip: 'Copy note',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: _copyNote,
                    ),
                    IconButton(
                      tooltip: 'Share note',
                      icon: const Icon(Icons.share_outlined),
                      onPressed: _shareNote,
                    ),
                    if (widget.note != null)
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
