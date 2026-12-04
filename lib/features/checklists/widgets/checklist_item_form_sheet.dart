import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/checklist_item_model.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// Opens the add/edit item sheet and returns the item to save, or null.
///
/// When [onAddAnother] is supplied for new items, tapping "Add another" saves
/// the current item immediately and resets the form for rapid entry.
Future<ChecklistItemModel?> showChecklistItemFormSheet(
  BuildContext context, {
  required int checklistId,
  List<CategoryModel> categories = const [],
  List<String> existingGroups = const [],
  ChecklistItemModel? item,
  ValueChanged<ChecklistItemModel>? onAddAnother,
}) async {
  final isDark = DHelperFunctions.isDarkMode(context);

  return showModalBottomSheet<ChecklistItemModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(DSizes.borderRadiusXl),
      ),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9,
          ),
          child: _ChecklistItemFormSheet(
            checklistId: checklistId,
            existingGroups: existingGroups,
            item: item,
            onAddAnother: onAddAnother,
          ),
        ),
      );
    },
  );
}

class _ChecklistItemFormSheet extends StatefulWidget {
  const _ChecklistItemFormSheet({
    required this.checklistId,
    this.existingGroups = const [],
    this.item,
    this.onAddAnother,
  });

  final int checklistId;
  final List<String> existingGroups;
  final ChecklistItemModel? item;
  final ValueChanged<ChecklistItemModel>? onAddAnother;

  @override
  State<_ChecklistItemFormSheet> createState() =>
      _ChecklistItemFormSheetState();
}

class _ChecklistItemFormSheetState extends State<_ChecklistItemFormSheet> {
  static const List<double> _qtyPresets = [0.5, 1, 2, 5];

  final _formKey = GlobalKey<FormState>();
  final _titleFocus = FocusNode();
  late final TextEditingController _titleController;
  late final TextEditingController _qtyController;
  late final TextEditingController _groupController;
  late String _selectedUnit;
  int _addedCount = 0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item?.title ?? '');
    final qty = widget.item?.quantity ?? 1.0;
    _qtyController = TextEditingController(text: _formatQty(qty));
    _groupController = TextEditingController(
      text: widget.item?.groupName ?? '',
    );
    _selectedUnit = widget.item?.unit ?? '';
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _titleController.dispose();
    _qtyController.dispose();
    _groupController.dispose();
    super.dispose();
  }

  String _formatQty(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _setQuantity(double value) {
    setState(() => _qtyController.text = _formatQty(value));
  }

  void _stepQuantity(double delta) {
    final current = double.tryParse(_qtyController.text.trim()) ?? 1.0;
    final next = (current + delta).clamp(0.25, 999.0);
    _setQuantity(next);
  }

  ChecklistItemModel? _buildItem() {
    if (!_formKey.currentState!.validate()) return null;
    final parsedQty = double.tryParse(_qtyController.text.trim()) ?? 1.0;
    final safeQty = parsedQty <= 0 ? 1.0 : parsedQty;
    final now = DateTime.now().toIso8601String();

    return ChecklistItemModel(
      id: widget.item?.id,
      checklistId: widget.item?.checklistId ?? widget.checklistId,
      title: _titleController.text.trim(),
      quantity: safeQty,
      unit: _selectedUnit,
      groupName: _groupController.text.trim(),
      categoryId: widget.item?.categoryId,
      isChecked: widget.item?.isChecked ?? false,
      position: widget.item?.position ?? 0,
      createdAt: widget.item?.createdAt ?? now,
      updatedAt: now,
    );
  }

  void _save() {
    final built = _buildItem();
    if (built == null) return;
    Navigator.pop(context, built);
  }

  void _saveAndContinue() {
    final built = _buildItem();
    if (built == null || widget.onAddAnother == null) return;
    widget.onAddAnother!(built);
    setState(() {
      _addedCount++;
      _titleController.clear();
      _qtyController.text = '1';
      _selectedUnit = '';
    });
    _titleFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final currentQty = double.tryParse(_qtyController.text.trim()) ?? 1.0;
    final showAddAnother = widget.item == null && widget.onAddAnother != null;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.xs,
          DSizes.defaultSpace,
          DSizes.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.item == null ? 'Add item' : 'Edit item',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (_addedCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: DColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$_addedCount added',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: DColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: DSizes.sm),
              DTextFormField(
                controller: _titleController,
                focusNode: _titleFocus,
                autofocus: widget.item == null,
                title: 'Item name',
                hintText: 'e.g. Milk, Rice, Passport',
                prefixIcon: Icons.shopping_bag_outlined,
                isRequired: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter an item name'
                    : null,
              ),
              Text(
                'Quantity',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: DSizes.xs),
              Wrap(
                spacing: DSizes.xs,
                runSpacing: DSizes.xs,
                children: _qtyPresets.map((preset) {
                  return DOptionChip(
                    compact: true,
                    label: _formatQty(preset),
                    selected: (currentQty - preset).abs() < 0.001,
                    onTap: () => _setQuantity(preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: DSizes.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DSizes.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isDark ? DColors.cardDark : DColors.cardLight,
                  borderRadius: BorderRadius.circular(DSizes.inputFieldRadius),
                  border: Border.all(
                    color: isDark ? DColors.darkBorder : DColors.lightBorder,
                    width: DSizes.hairlineBorder,
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => _stepQuantity(-0.5),
                      icon: const Icon(Icons.remove_rounded),
                      tooltip: 'Decrease',
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: _qtyController,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          hintText: '1',
                        ),
                        validator: (val) {
                          final parsed = double.tryParse((val ?? '').trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: () => _stepQuantity(0.5),
                      icon: const Icon(Icons.add_rounded),
                      tooltip: 'Increase',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DSizes.md),
              Text(
                'Unit',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: DSizes.xs),
              Wrap(
                spacing: DSizes.xs,
                runSpacing: DSizes.xs,
                children: ChecklistItemModel.commonUnits.map((u) {
                  final label = u.isEmpty ? 'None' : u;
                  return DOptionChip(
                    compact: true,
                    label: label,
                    selected: _selectedUnit == u,
                    onTap: () => setState(() => _selectedUnit = u),
                  );
                }).toList(),
              ),
              const SizedBox(height: DSizes.md),
              Text(
                'Group (optional)',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: DSizes.xs),
              Builder(
                builder: (context) {
                  final currentGroup = _groupController.text.trim();
                  final groupOptions = <String>{
                    ...widget.existingGroups.where((g) => g.trim().isNotEmpty),
                    ...ChecklistItemModel.commonGroups,
                  }.toList();
                  return Wrap(
                    spacing: DSizes.xs,
                    runSpacing: DSizes.xs,
                    children: [
                      DOptionChip(
                        compact: true,
                        label: 'None',
                        selected: currentGroup.isEmpty,
                        onTap: () => setState(() => _groupController.clear()),
                      ),
                      ...groupOptions.map((g) {
                        return DOptionChip(
                          compact: true,
                          label: g,
                          selected:
                              currentGroup.toLowerCase() == g.toLowerCase(),
                          onTap: () =>
                              setState(() => _groupController.text = g),
                        );
                      }),
                    ],
                  );
                },
              ),
              const SizedBox(height: DSizes.xs),
              DTextFormField(
                controller: _groupController,
                title: 'Custom group',
                hintText: 'e.g. Vegetables, Fruits, Dairy...',
                prefixIcon: Icons.folder_outlined,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: DSizes.lg),
              if (showAddAnother)
                Row(
                  children: [
                    Expanded(
                      child: DButton(
                        btnTitle: 'Add another',
                        icon: Icons.playlist_add_rounded,
                        width: double.infinity,
                        btnColor: isDark
                            ? DColors.darkSurfaceSubtle
                            : DColors.lightSurfaceSubtle,
                        textColor: isDark
                            ? DColors.darkInkPrimary
                            : DColors.lightInkPrimary,
                        iconColor: isDark
                            ? DColors.darkInkPrimary
                            : DColors.lightInkPrimary,
                        showBorder: true,
                        onTap: _saveAndContinue,
                      ),
                    ),
                    const SizedBox(width: DSizes.sm),
                    Expanded(
                      child: DButton(
                        btnTitle: 'Add item',
                        icon: Icons.add_rounded,
                        width: double.infinity,
                        onTap: _save,
                      ),
                    ),
                  ],
                )
              else
                DButton(
                  btnTitle: widget.item == null ? 'Add item' : 'Save changes',
                  icon: widget.item == null
                      ? Icons.add_rounded
                      : Icons.check_rounded,
                  width: double.infinity,
                  onTap: _save,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
