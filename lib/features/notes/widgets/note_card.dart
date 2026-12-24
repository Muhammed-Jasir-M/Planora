import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';

enum _NoteAction { togglePin, delete }

/// Editorial note tile styled after [DTaskTile].
///
/// List mode mirrors a task row: color strap, title, meta pills, preview and
/// individual pin/delete actions. Grid mode keeps the same anatomy but ends
/// with a compact actions menu so narrow cards never overflow.
class DNoteCard extends StatelessWidget {
  const DNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
    this.onLongPress,
    this.category,
    this.isGrid = false,
    this.isSelected = false,
  });

  final NoteModel note;
  final CategoryModel? category;
  final bool isGrid;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final accent = Color(note.color);

    final card = Container(
      margin: isGrid
          ? EdgeInsets.zero
          : const EdgeInsets.only(bottom: DSizes.sm),
      decoration: BoxDecoration(
        color: isGrid
            ? accent.withValues(alpha: isDark ? 0.12 : 0.08)
            : (isDark ? DColors.cardDark : DColors.cardLight),
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isSelected
              ? DColors.primary
              : (isGrid
                    ? accent.withValues(alpha: isDark ? 0.28 : 0.22)
                    : (isDark ? DColors.darkBorder : DColors.lightBorder)),
          width: isSelected ? 2.0 : DSizes.hairlineBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: isGrid
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: _buildGrid(context),
                )
              : Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 3.5,
                      child: ColoredBox(color: accent),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(15.5, 12, 10, 12),
                      child: _buildList(context),
                    ),
                  ],
                ),
        ),
      ),
    );

    return Semantics(
      container: true,
      button: true,
      label: note.title,
      child: card,
    );
  }

  Color _secondaryInk(BuildContext context) =>
      DHelperFunctions.isDarkMode(context)
      ? DColors.darkInkSecondary
      : DColors.lightInkSecondary;

  Color _primaryInk(BuildContext context) =>
      DHelperFunctions.isDarkMode(context)
      ? DColors.darkInkPrimary
      : DColors.lightInkPrimary;

  Widget _buildList(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final secondaryInk = _secondaryInk(context);
    final categoryColor = category == null
        ? DColors.primary
        : Color(category!.color);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(theme, _primaryInk(context)),
              const SizedBox(height: 6),
              _metaWrap(categoryColor, secondaryInk),
              if (NoteRichText.plainPreview(note.body).isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  NoteRichText.plainPreview(note.body),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.bodySmall?.copyWith(color: secondaryInk),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: DSizes.xs),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _NoteIconAction(
              icon: note.isPinned
                  ? Icons.push_pin_rounded
                  : Icons.push_pin_outlined,
              tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
              color: note.isPinned ? DColors.warmAmber : secondaryInk,
              onPressed: onTogglePin,
            ),
            _NoteIconAction(
              icon: Icons.delete_outline_rounded,
              tooltip: 'Delete note',
              color: DColors.terracotta,
              onPressed: onDelete,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGrid(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final secondaryInk = _secondaryInk(context);
    final categoryColor = category == null
        ? DColors.primary
        : Color(category!.color);
    final editedAt = DateTime.tryParse(note.updatedAt);
    final editedLabel = editedAt == null
        ? 'Edited just now'
        : 'Edited ${DateFormat('d MMM').format(editedAt.toLocal())}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _title(theme, _primaryInk(context))),
                if (note.isPinned) ...[
                  const SizedBox(width: DSizes.xs),
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.push_pin_rounded,
                      size: 15,
                      color: DColors.warmAmber,
                    ),
                  ),
                ],
              ],
            ),
            if (category != null) ...[
              const SizedBox(height: 6),
              _metaWrap(categoryColor, secondaryInk),
            ],
            if (NoteRichText.plainPreview(note.body).isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                NoteRichText.plainPreview(note.body),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: theme.bodySmall?.copyWith(color: secondaryInk),
              ),
            ],
            if (note.attachments.isNotEmpty) ...[
              const SizedBox(height: 6),
              _attachmentSummary(context, secondaryInk),
            ],
          ],
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: DSizes.xs),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: DSizes.iconXs,
                  color: secondaryInk,
                ),
                const SizedBox(width: DSizes.xs),
                Expanded(
                  child: Text(
                    editedLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.labelSmall?.copyWith(color: secondaryInk),
                  ),
                ),
                _gridActionsMenu(secondaryInk),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _attachmentSummary(BuildContext context, Color secondaryInk) {
    final firstVisual = note.attachments
        .where((a) => a.type != NoteAttachmentType.audio)
        .firstOrNull;
    final audioCount = note.attachments
        .where((a) => a.type == NoteAttachmentType.audio)
        .length;
    final visualCount = note.attachments.length - audioCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (firstVisual != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
            child: Image.file(
              File(firstVisual.path),
              height: 76,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        if (visualCount > 1 || audioCount > 0) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: [
              if (visualCount > 1)
                Text(
                  '+${visualCount - 1} media',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: secondaryInk),
                ),
              if (audioCount > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mic_rounded, size: 13, color: secondaryInk),
                    const SizedBox(width: 2),
                    Text(
                      '$audioCount',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: secondaryInk),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _title(TextTheme theme, Color color) {
    return Text(
      note.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  Widget _metaWrap(Color categoryColor, Color secondaryInk) {
    final editedAt = DateTime.tryParse(note.updatedAt);
    final editedLabel = editedAt == null
        ? 'Edited just now'
        : 'Edited ${DateFormat('d MMM').format(editedAt.toLocal())}';

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        if (category != null)
          _NoteMetaPill(
            icon:
                categoryIcons[category!.iconIndex.clamp(
                      0,
                      categoryIcons.length - 1,
                    )]
                    .data,
            iconSize: 9,
            label: category!.name,
            color: categoryColor,
            background: categoryColor.withValues(alpha: 0.12),
          ),
        if (!isGrid)
          _NoteMetaPill(
            icon: Icons.schedule_rounded,
            label: editedLabel,
            color: secondaryInk,
          ),
      ],
    );
  }

  Widget _gridActionsMenu(Color secondaryInk) {
    return PopupMenuButton<_NoteAction>(
      tooltip: 'Note actions',
      iconSize: DSizes.iconSm,
      padding: const EdgeInsets.all(DSizes.xs),
      icon: Icon(Icons.more_horiz_rounded, color: secondaryInk),
      onSelected: (action) {
        switch (action) {
          case _NoteAction.togglePin:
            onTogglePin();
            break;
          case _NoteAction.delete:
            onDelete();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _NoteAction.togglePin,
          child: Row(
            children: [
              Icon(
                note.isPinned
                    ? Icons.push_pin_outlined
                    : Icons.push_pin_rounded,
                size: DSizes.iconSm,
                color: DColors.warmAmber,
              ),
              const SizedBox(width: DSizes.sm),
              Text(note.isPinned ? 'Unpin' : 'Pin'),
            ],
          ),
        ),
        PopupMenuItem(
          value: _NoteAction.delete,
          child: Row(
            children: [
              const Icon(
                Icons.delete_outline_rounded,
                size: DSizes.iconSm,
                color: DColors.terracotta,
              ),
              const SizedBox(width: DSizes.sm),
              Text('Delete', style: TextStyle(color: DColors.terracotta)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Small tinted metadata pill used inside note tiles.
class _NoteMetaPill extends StatelessWidget {
  const _NoteMetaPill({
    required this.icon,
    required this.label,
    this.color,
    this.background,
    this.iconSize = 12,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Color? background;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final effectiveColor =
        color ??
        (isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary);
    final effectiveBackground =
        background ??
        (isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: effectiveBackground,
        borderRadius: BorderRadius.circular(DSizes.borderRadiusSm + 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: effectiveColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: effectiveColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact individual action button used on list tiles.
class _NoteIconAction extends StatelessWidget {
  const _NoteIconAction({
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
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: DSizes.iconSm, color: color),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      splashRadius: 18,
    );
  }
}
