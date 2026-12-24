import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/note_model.dart';

/// Compact editorial card on Schedule Timeline for a date-scoped Daily Note.
class DailyNoteCard extends StatelessWidget {
  const DailyNoteCard({
    super.key,
    required this.selectedDate,
    required this.note,
    required this.previewText,
    required this.isLoading,
    required this.onTap,
  });

  final DateTime selectedDate;
  final NoteModel? note;
  final String previewText;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final dateLabel = DateFormat('d MMM yyyy').format(selectedDate);
    final hasNote = note != null;
    final accentColor = hasNote ? Color(note!.color) : DColors.primary;

    return Material(
      color: isDark ? DColors.cardDark : DColors.cardLight,
      borderRadius: BorderRadius.circular(DSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(DSizes.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color: isDark ? DColors.darkBorder : DColors.lightBorder,
              width: DSizes.hairlineBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(
                        alpha: isDark ? 0.18 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusMd,
                      ),
                    ),
                    child: Icon(
                      hasNote
                          ? Icons.edit_note_rounded
                          : Icons.note_add_outlined,
                      size: 18,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: DSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Note',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          dateLabel,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: secondaryInk),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DSizes.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: DColors.primary.withValues(
                        alpha: isDark ? 0.18 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusLg,
                      ),
                    ),
                    child: Text(
                      hasNote ? 'Open' : 'Write note',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: DColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DSizes.sm),
              if (isLoading)
                Text(
                  'Loading daily note...',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: secondaryInk),
                )
              else if (!hasNote)
                Text(
                  'Capture thoughts, meeting notes, or a quick log for this day.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: secondaryInk),
                )
              else ...[
                if (note!.title.trim().isNotEmpty)
                  Text(
                    note!.title.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                if (previewText.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    previewText.trim(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: secondaryInk),
                  ),
                ],
                if (note!.attachments.isNotEmpty) ...[
                  const SizedBox(height: DSizes.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.attach_file_rounded,
                        size: 14,
                        color: secondaryInk,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${note!.attachments.length} ${note!.attachments.length == 1 ? 'attachment' : 'attachments'}',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: secondaryInk),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
