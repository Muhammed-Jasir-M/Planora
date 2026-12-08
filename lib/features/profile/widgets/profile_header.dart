import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/settings_section_card.dart';
import 'package:planora/shared/widgets/text_form_field.dart';
import 'package:material_ui/material_ui.dart';

/// Profile section card with the current user name and an inline name editor.
class DProfileHeader extends StatefulWidget {
  const DProfileHeader({super.key});

  @override
  State<DProfileHeader> createState() => _DProfileHeaderState();
}

class _DProfileHeaderState extends State<DProfileHeader> {
  static const int _maxNameLength = 30;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  late String _savedName;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _savedName = UserService.username;
    _controller = TextEditingController(text: _savedName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSave {
    final name = _controller.text.trim();
    return name.isNotEmpty && name != _savedName;
  }

  void _startEditing() {
    _controller.text = _savedName;
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    _controller.text = _savedName;
    setState(() => _isEditing = false);
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Please enter your name';
    if (name.length < 2) return 'Name too short (min 2 characters)';
    if (name.length > _maxNameLength) {
      return 'Name too long (max $_maxNameLength characters)';
    }
    return null;
  }

  void _saveName() {
    if (!_formKey.currentState!.validate()) return;

    final name = _controller.text.trim();
    UserService.username = name;
    _controller.text = name;
    setState(() {
      _savedName = name;
      _isEditing = false;
    });
    FocusScope.of(context).unfocus();
    DHelperFunctions.showSnackBar(
      title: 'Saved',
      message: 'Your name was updated',
      icon: Icons.check_circle_outline,
      context: context,
      bgColor: DColors.forestSage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return DSettingsSectionCard(
      title: 'Profile',
      children: [
        if (_isEditing)
          _buildEditor(context, isDark)
        else
          _buildDisplay(context, isDark),
      ],
    );
  }

  Widget _buildDisplay(BuildContext context, bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _startEditing,
        borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DSizes.xs,
            vertical: DSizes.xs,
          ),
          child: Row(
            children: [
              Container(
                width: DSizes.buttonHeight,
                height: DSizes.buttonHeight,
                decoration: BoxDecoration(
                  color: DColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: DColors.darkGrey,
                  size: DSizes.iconMd,
                ),
              ),
              const SizedBox(width: DSizes.sm + DSizes.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Name',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary,
                      ),
                    ),
                    const SizedBox(height: DSizes.xs),
                    Text(
                      _savedName.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _startEditing,
                tooltip: 'Edit name',
                icon: Icon(
                  Icons.edit_outlined,
                  size: DSizes.iconMd,
                  color: isDark
                      ? DColors.darkInkSecondary
                      : DColors.lightInkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditor(BuildContext context, bool isDark) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DTextFormField(
            controller: _controller,
            autofocus: true,
            title: 'Name',
            hintText: 'Enter your name',
            prefixIcon: Icons.person_outline,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: _maxNameLength,
            validator: _validateName,
            onChanged: (_) => setState(() {}),
            onFieldSubmitted: (_) {
              if (_canSave) _saveName();
            },
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DSizes.md,
              vertical: DSizes.sm,
            ),
          ),
          const SizedBox(height: DSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: _cancelEditing,
                icon: const Icon(Icons.close_rounded, size: DSizes.iconSm),
                label: const Text('Cancel'),
                style: TextButton.styleFrom(
                  foregroundColor: isDark
                      ? DColors.darkInkSecondary
                      : DColors.lightInkSecondary,
                ),
              ),
              const SizedBox(width: DSizes.sm),
              DButton(
                onTap: _canSave ? _saveName : null,
                enabled: _canSave,
                btnTitle: 'Save',
                icon: Icons.check_rounded,
                width: DSizes.buttonWidth,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
