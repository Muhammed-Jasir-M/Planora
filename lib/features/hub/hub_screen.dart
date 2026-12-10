import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/section_heading.dart';

/// Hub tab screen presenting Planora's productivity tools in grouped editorial sections.
class HubScreen extends StatelessWidget {
  const HubScreen({
    super.key,
    required this.onOpenCalendar,
    required this.onOpenNotes,
    required this.onOpenVault,
    required this.onOpenChecklists,
    required this.onOpenCategories,
    required this.onOpenFocusTimer,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenCalendar;
  final VoidCallback onOpenNotes;
  final VoidCallback onOpenVault;
  final VoidCallback onOpenChecklists;
  final VoidCallback onOpenCategories;
  final VoidCallback onOpenFocusTimer;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final workspaceItems = <_HubToolItem>[
      _HubToolItem(
        title: 'Calendar',
        subtitle: 'Schedule & timeline',
        icon: Icons.calendar_today_outlined,
        color: DColors.primary,
        onTap: onOpenCalendar,
      ),
      _HubToolItem(
        title: 'Notes',
        subtitle: 'Rich text & ideas',
        icon: Icons.notes_rounded,
        color: DColors.indigoAccent,
        onTap: onOpenNotes,
      ),
      _HubToolItem(
        title: 'Quick Lists',
        subtitle: 'Checklists & items',
        icon: Icons.checklist_rounded,
        color: DColors.forestSage,
        onTap: onOpenChecklists,
      ),
      _HubToolItem(
        title: 'Categories',
        subtitle: 'Organize task groups',
        icon: Icons.category_outlined,
        color: DColors.warmAmber,
        onTap: onOpenCategories,
      ),
    ];

    final focusAndSecurityItems = <_HubToolItem>[
      _HubToolItem(
        title: 'Focus Timer',
        subtitle: 'Deep work sessions',
        icon: Icons.timer_outlined,
        color: DColors.primary,
        onTap: onOpenFocusTimer,
      ),
      _HubToolItem(
        title: 'Secret Vault',
        subtitle: 'PIN-locked notes',
        icon: Icons.lock_outline_rounded,
        color: DColors.indigoAccent,
        onTap: onOpenVault,
      ),
    ];

    final systemItem = _HubToolItem(
      title: 'Settings',
      subtitle: 'Theme, app & vault lock, backup & restore',
      icon: Icons.settings_outlined,
      color: DColors.indigoAccent,
      onTap: onOpenSettings,
    );

    return Scaffold(
      appBar: tabScreenAppBar(context, title: 'Hub'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            DSizes.sm,
            DSizes.defaultSpace,
            DSizes.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DSectionHeading(
                title: 'Workspace',
                showActionbutton: false,
              ),
              const SizedBox(height: DSizes.sm),
              _HubTwoColumnGrid(items: workspaceItems),
              const SizedBox(height: DSizes.md),
              const DSectionHeading(
                title: 'Focus & Security',
                showActionbutton: false,
              ),
              const SizedBox(height: DSizes.sm),
              _HubTwoColumnGrid(items: focusAndSecurityItems),
              const SizedBox(height: DSizes.md),
              const DSectionHeading(
                title: 'System',
                showActionbutton: false,
              ),
              const SizedBox(height: DSizes.sm),
              _HubToolCard(item: systemItem, isWide: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubToolItem {
  const _HubToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _HubTwoColumnGrid extends StatelessWidget {
  const _HubTwoColumnGrid({required this.items});

  final List<_HubToolItem> items;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _HubToolCard(item: left)),
            const SizedBox(width: DSizes.sm),
            Expanded(
              child: right != null
                  ? _HubToolCard(item: right)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
      if (i + 2 < items.length) {
        rows.add(const SizedBox(height: DSizes.sm));
      }
    }
    return Column(children: rows);
  }
}

class _HubToolCard extends StatelessWidget {
  const _HubToolCard({required this.item, this.isWide = false});

  final _HubToolItem item;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final tertiaryInk = isDark
        ? DColors.darkInkTertiary
        : DColors.lightInkTertiary;

    final iconBadge = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: item.color.withValues(alpha: isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
        border: Border.all(
          color: item.color.withValues(alpha: isDark ? 0.28 : 0.2),
          width: DSizes.hairlineBorder,
        ),
      ),
      child: Icon(item.icon, color: item.color, size: DSizes.iconMd),
    );

    return Container(
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(DSizes.sm + 4),
            child: isWide
                ? Row(
                    children: [
                      iconBadge,
                      const SizedBox(width: DSizes.sm + 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: DSizes.xs),
                            Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: secondaryInk),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: DSizes.iconMd,
                        color: tertiaryInk,
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          iconBadge,
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: tertiaryInk,
                          ),
                        ],
                      ),
                      const SizedBox(height: DSizes.sm + 2),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: DSizes.xs),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: secondaryInk,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
