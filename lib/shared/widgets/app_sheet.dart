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
/// keyboard and system bars, and lays out an optional title/header.
class DSheetBody extends StatelessWidget {
  const DSheetBody({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.header,
    this.scrollable = true,
    this.maxHeightFactor = DSizes.sheetMaxHeightFactor,
    this.padding,
  });

  final Widget child;
  final String? title;
  final String? subtitle;

  /// Replaces the default title row with a custom header (for example a row
  /// with a trailing action).
  final Widget? header;

  /// Whether the body is wrapped in a vertical scroll view. Disable for a
  /// child that already scrolls (for example a `ListView`).
  final bool scrollable;
  final double maxHeightFactor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final basePadding =
        padding ??
        const EdgeInsets.fromLTRB(DSizes.md, 0, DSizes.md, DSizes.lg);
    final resolvedPadding = basePadding.add(
      EdgeInsets.only(bottom: bottomInset),
    );

    final content = scrollable
        ? SingleChildScrollView(padding: resolvedPadding, child: child)
        : Padding(padding: resolvedPadding, child: child);

    final heading = header ?? _titleBlock(context);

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
            if (heading != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  DSizes.md,
                  DSizes.xs,
                  DSizes.md,
                  DSizes.sm,
                ),
                child: heading,
              ),
            Flexible(child: content),
          ],
        ),
      ),
    );
  }

  Widget? _titleBlock(BuildContext context) {
    if (title == null) return null;
    final styles = Theme.of(context).textTheme;
    final isDark = DHelperFunctions.isDarkMode(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title!,
          style: styles.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: DSizes.xs),
          Text(
            subtitle!,
            style: styles.bodySmall?.copyWith(
              color: isDark
                  ? DColors.darkInkSecondary
                  : DColors.lightInkSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
