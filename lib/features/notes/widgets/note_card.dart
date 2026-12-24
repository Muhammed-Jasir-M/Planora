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

/// Editorial note tile styled after [DTaskTile].
///
/// Both list and grid modes share full accent tinting and clean surfaces
/// without inline action clutter.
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
        color: accent.withValues(alpha: isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isSelected
              ? DColors.primary
              : accent.withValues(alpha: isDark ? 0.28 : 0.22),
          width: isSelected ? 2.0 : DSizes.hairlineBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: isGrid ? _buildGrid(context) : _buildList(context),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        if (note.attachments.isNotEmpty) ...[
          const SizedBox(height: 6),
          _attachmentSummary(context, secondaryInk),
        ],
      ],
    );
  }

  Widget _buildGrid(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final secondaryInk = _secondaryInk(context);
    final categoryColor = category == null
        ? DColors.primary
        : Color(category!.color);

    return Column(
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
