import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/subtask_model.dart';

/// Focused checklist editor used inside [DTaskForm] for one-off tasks.
class SubtaskEditor extends StatefulWidget {
  const SubtaskEditor({
    super.key,
    required this.subtasks,
    required this.onChanged,
  });

  final List<SubtaskModel> subtasks;
  final ValueChanged<List<SubtaskModel>> onChanged;

  @override
  State<SubtaskEditor> createState() => _SubtaskEditorState();
}

class _SubtaskEditorState extends State<SubtaskEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.selectionClick();
    final next = [
      ...widget.subtasks,
      SubtaskModel(
        title: text,
        isCompleted: false,
        sortOrder: widget.subtasks.length,
      ),
    ];
    _controller.clear();
    widget.onChanged(next);
  }

  void _toggleItem(int index) {
    HapticFeedback.selectionClick();
    final next = List<SubtaskModel>.from(widget.subtasks);
    next[index] = next[index].copyWith(isCompleted: !next[index].isCompleted);
    widget.onChanged(next);
  }

  void _removeItem(int index) {
    HapticFeedback.selectionClick();
    final next = List<SubtaskModel>.from(widget.subtasks)..removeAt(index);
    widget.onChanged(next);
  }

  void _reorderItem(int oldIndex, int newIndex) {
    HapticFeedback.selectionClick();
    final next = List<SubtaskModel>.from(widget.subtasks);
    if (newIndex > oldIndex) newIndex -= 1;
    final item = next.removeAt(oldIndex);
    next.insert(newIndex, item);
    widget.onChanged([
      for (var i = 0; i < next.length; i++) next[i].copyWith(sortOrder: i),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final cardBg =
        isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Subtasks',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: DSizes.formLabelSize,
              ),
            ),
            if (widget.subtasks.isNotEmpty)
              Text(
                '${widget.subtasks.where((s) => s.isCompleted).length}/${widget.subtasks.length}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: DColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: DSizes.sm),
        Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Column(
            children: [
              if (widget.subtasks.isNotEmpty) ...[
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: widget.subtasks.length,
                  proxyDecorator: (child, index, animation) {
                    return Material(
                      color: Colors.transparent,
                      elevation: 2,
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusMd,
                      ),
                      child: child,
                    );
                  },
                  onReorder: _reorderItem,
                  itemBuilder: (context, i) {
                    final sub = widget.subtasks[i];
                    return Column(
                      key: ValueKey(sub.id ?? 'draft_${i}_${sub.title}'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (i > 0)
                          Divider(
                            height: 1,
                            thickness: 0.8,
                            color: borderColor.withValues(alpha: 0.6),
                          ),
                        _SubtaskDraftRow(
                          index: i,
                          subtask: sub,
                          isDark: isDark,
                          onToggle: () => _toggleItem(i),
                          onRemove: () => _removeItem(i),
                        ),
                      ],
                    );
                  },
                ),
                Divider(height: 1, thickness: 1, color: borderColor),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DSizes.sm + 4,
                  vertical: DSizes.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.add_task_rounded,
                      size: 18,
                      color:
                          isDark
                              ? DColors.darkInkSecondary
                              : DColors.lightInkSecondary,
                    ),
                    const SizedBox(width: DSizes.sm),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addItem(),
                        style: Theme.of(context).textTheme.bodyMedium,
                        decoration: InputDecoration(
                          filled: false,
                          fillColor: Colors.transparent,
                          hintText: 'Add a checklist item...',
                          hintStyle: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color:
                                isDark
                                    ? DColors.darkInkTertiary
                                    : DColors.lightInkTertiary,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: DSizes.sm,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Add subtask',
                      onPressed: _addItem,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: DColors.primary,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubtaskDraftRow extends StatelessWidget {
  const _SubtaskDraftRow({
    required this.index,
    required this.subtask,
    required this.isDark,
    required this.onToggle,
    required this.onRemove,
  });

  final int index;
  final SubtaskModel subtask;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DSizes.sm + 4,
        vertical: DSizes.xs + 2,
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(right: DSizes.xs),
              child: Icon(
                Icons.drag_indicator_rounded,
                size: 16,
                color:
                    isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
              ),
            ),
          ),
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                subtask.isCompleted
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 20,
                color:
                    subtask.isCompleted
                        ? DColors.forestSage
                        : (isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary),
              ),
            ),
          ),
          const SizedBox(width: DSizes.sm),
          Expanded(
            child: Text(
              subtask.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                decoration:
                    subtask.isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                color:
                    subtask.isCompleted
                        ? (isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary)
                        : null,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Remove subtask',
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color:
                  isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
