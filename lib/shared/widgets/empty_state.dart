import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/shared/widgets/button.dart';

/// A standard editorial empty state display with icon, title, subtitle, and optional CTA button.
class DEmptyState extends StatelessWidget {
  const DEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.arrow_forward_rounded,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData actionIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final useCompact = compact;
    final iconBox = useCompact ? 52.0 : 72.0;
    final iconSize = useCompact ? 26.0 : 36.0;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(useCompact ? DSizes.md : DSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: iconBox,
              height: iconBox,
              decoration: BoxDecoration(
                color: DColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: iconSize, color: DColors.primary),
            ),
            SizedBox(height: useCompact ? DSizes.sm : DSizes.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style:
                  (useCompact
                          ? Theme.of(context).textTheme.titleSmall
                          : Theme.of(context).textTheme.titleMedium)
                      ?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: useCompact ? DSizes.xs : DSizes.sm),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                maxLines: useCompact ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: 0.65),
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: useCompact ? DSizes.sm : DSizes.md),
              DButton(
                width: 140,
                height: 42,
                btnTitle: actionLabel!,
                icon: actionIcon,
                onTap: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
