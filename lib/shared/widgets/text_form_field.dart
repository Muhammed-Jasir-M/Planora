import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:material_ui/material_ui.dart';

/// Standard editorial input field with a label above, hairline border,
/// and a primary focus ring — matching the app's form language.
class DTextFormField extends StatelessWidget {
  const DTextFormField({
    super.key,
    this.controller,
    this.focusNode,
    required this.hintText,
    required this.prefixIcon,
    required this.title,
    this.suffixIcon,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onIconPressed,
    this.fillColor,
    this.isDense = false,
    this.suffixWidget,
    this.onChanged,
    this.height = 52,
    this.maxlines = 1,
    this.validator,
    this.showShadow = false,
    this.autofocus = false,
    this.textCapitalization,
    this.textInputAction,
    this.onFieldSubmitted,
    this.maxLength,
    this.contentPadding,
    this.isRequired = false,
    this.textAlign = TextAlign.start,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final String title;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final Color? fillColor;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool isDense;
  final VoidCallback? onTap;
  final VoidCallback? onIconPressed;
  final ValueChanged<String>? onChanged;
  final Widget? suffixWidget;
  final double height;
  final int maxlines;
  final String? Function(String?)? validator;
  final bool showShadow;
  final bool autofocus;
  final TextCapitalization? textCapitalization;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final int? maxLength;
  final EdgeInsetsGeometry? contentPadding;
  final bool isRequired;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final radius = BorderRadius.circular(DSizes.inputFieldRadius);
    final displayLabel = isRequired ? '$title *' : title;

    final field = TextFormField(
      focusNode: focusNode,
      onTap: onTap,
      readOnly: readOnly,
      autofocus: autofocus,
      controller: controller,
      maxLines: maxlines,
      keyboardType: keyboardType,
      cursorColor: DColors.primary,
      textAlign: textAlign,
      textAlignVertical: TextAlignVertical.center,
      onChanged: onChanged,
      validator: validator,
      textCapitalization: textCapitalization ?? TextCapitalization.none,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      maxLength: maxLength,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: isDark ? DColors.darkInkPrimary : DColors.lightInkPrimary,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: isDark ? DColors.darkInkSecondary : DColors.lightInkTertiary,
        ),
        counterText: '',
        isDense: isDense,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DSizes.sm),
          child: Icon(
            prefixIcon,
            size: DSizes.iconSm,
            color: isDark
                ? DColors.darkInkSecondary
                : DColors.lightInkSecondary,
          ),
        ),
        suffixIcon:
            suffixWidget ??
            (suffixIcon != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DSizes.sm),
                    child: IconButton(
                      onPressed: onIconPressed,
                      icon: Icon(
                        suffixIcon,
                        size: DSizes.iconSm,
                        color: isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary,
                      ),
                    ),
                  )
                : null),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: borderColor, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: borderColor, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: DColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: DColors.terracotta, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: DColors.terracotta, width: 1.5),
        ),
        contentPadding:
            contentPadding ??
            EdgeInsets.symmetric(
              horizontal: DSizes.md,
              vertical: maxlines > 1 ? DSizes.md : DSizes.sm,
            ),
        filled: true,
        fillColor: fillColor ?? (isDark ? DColors.cardDark : DColors.cardLight),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DSizes.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(
                left: DSizes.xs,
                bottom: DSizes.xs,
              ),
              child: Text(
                displayLabel,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: DSizes.formLabelSize,
                ),
              ),
            ),
          if (maxlines > 1) field else SizedBox(height: height, child: field),
        ],
      ),
    );
  }
}
