import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';

/// Presents a modal bottom sheet with the app-wide surface, radius, drag
/// handle, and safe-area handling.
///
/// Every bottom sheet in Planora goes through this helper, and its content
/// uses [DSheetBody], so pickers, filters, and forms share one visual and
/// behavioral contract.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    builder: builder,
  );
}

/// Standard content container for [showAppSheet]: caps the height, respects the
/// keyboard and system bars, and lays out an optional header.
///
/// The header follows the shared editorial sheet pattern: an optional tinted
/// icon badge, a title, an optional subtitle, and an optional trailing action,
/// separated from the body by a hairline divider. Sheets with a bespoke
/// composition can pass [header] instead.
class DSheetBody extends StatelessWidget {
  const DSheetBody({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.accentColor,
    this.trailing,
    this.showDivider = true,
    this.header,
    this.scrollable = true,
    this.maxHeightFactor = DSizes.sheetMaxHeightFactor,
    this.padding,
  });

  final Widget child;
  final String? title;
  final String? subtitle;

  /// Icon shown in the tinted badge to the left of the title.
  final IconData? icon;

  /// Tint for the icon badge. Defaults to the app primary color.
  final Color? accentColor;

  /// Optional action shown on the trailing edge of the header row.
  final Widget? trailing;

  /// Whether a hairline divider is drawn between the header and the body.
  final bool showDivider;

  /// Replaces the default title row with a custom header.
  final Widget? header;

  /// Whether the body is wrapped in a vertical scroll view. Disable for a
  /// child that already scrolls (for example a `ListView`).
  final bool scrollable;
  final double maxHeightFactor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final heading = header ?? _titleBlock(context);
    final hasHeading = heading != null;
    final drawDivider = hasHeading && showDivider;

    final basePadding =
        padding ??
        const EdgeInsets.fromLTRB(DSizes.md, 0, DSizes.md, DSizes.lg);
    final resolvedPadding = basePadding.add(
      EdgeInsets.only(top: drawDivider ? DSizes.md : 0, bottom: bottomInset),
    );

    final content = scrollable
        ? SingleChildScrollView(padding: resolvedPadding, child: child)
        : Padding(padding: resolvedPadding, child: child);

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasHeading)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  DSizes.md,
                  DSizes.sm,
                  DSizes.md,
                  DSizes.sm,
                ),
                child: heading,
              ),
            if (drawDivider)
              Divider(
                height: DSizes.hairlineBorder,
                thickness: 0.8,
                color: isDark ? DColors.darkDivider : DColors.lightDivider,
              ),
            Flexible(child: content),
          ],
        ),
      ),
    );
  }

  Widget? _titleBlock(BuildContext context) {
    if (title == null && trailing == null) return null;
    final styles = Theme.of(context).textTheme;
    final isDark = DHelperFunctions.isDarkMode(context);
    final inkSecondary = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final accent = accentColor ?? DColors.primary;

    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: DSizes.sheetIconBadge,
            height: DSizes.sheetIconBadge,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(DSizes.sheetIconBadgeRadius),
            ),
            child: Icon(icon, color: accent, size: DSizes.iconSm + 4),
          ),
          const SizedBox(width: DSizes.sm + DSizes.xs),
        ],
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: styles.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: DSizes.xs),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: styles.labelMedium?.copyWith(
                          color: inkSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
        if (trailing != null) ...[const SizedBox(width: DSizes.sm), trailing!],
      ],
    );
  }
}
