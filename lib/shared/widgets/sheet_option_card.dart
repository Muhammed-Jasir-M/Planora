import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';

/// Bordered editorial option card used inside modal action sheets.
class DSheetOptionCard extends StatelessWidget {
  const DSheetOptionCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;

    return Material(
      color: isDark ? DColors.cardDark : DColors.cardLight,
      borderRadius: BorderRadius.circular(DSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DSizes.md,
            vertical: DSizes.sm + 2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color: isDark ? DColors.darkBorder : DColors.lightBorder,
              width: DSizes.hairlineBorder,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: DSizes.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: secondaryInk),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: secondaryInk, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
