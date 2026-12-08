import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/appbar.dart';

/// Hub tab screen presenting Planora's productivity tools in a 4-column app drawer.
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
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;

    final apps = <_HubAppItem>[
      _HubAppItem(
        label: 'Calendar',
        icon: Icons.calendar_today_outlined,
        color: DColors.primary,
        onTap: onOpenCalendar,
      ),
      _HubAppItem(
        label: 'Notes',
        icon: Icons.notes_rounded,
        color: DColors.indigoAccent,
        onTap: onOpenNotes,
      ),
      _HubAppItem(
        label: 'Vault',
        icon: Icons.lock_outline_rounded,
        color: DColors.primary,
        onTap: onOpenVault,
      ),
      _HubAppItem(
        label: 'Quick Lists',
        icon: Icons.checklist_rounded,
        color: DColors.forestSage,
        onTap: onOpenChecklists,
      ),
      _HubAppItem(
        label: 'Categories',
        icon: Icons.category_outlined,
        color: DColors.warmAmber,
        onTap: onOpenCategories,
      ),
      _HubAppItem(
        label: 'Focus',
        icon: Icons.timer_outlined,
        color: DColors.primary,
        onTap: onOpenFocusTimer,
      ),
      _HubAppItem(
        label: 'Settings',
        icon: Icons.settings_outlined,
        color: DColors.indigoAccent,
        onTap: onOpenSettings,
      ),
    ];

    return Scaffold(
      appBar: tabScreenAppBar(context, title: 'Hub'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.sm,
          DSizes.defaultSpace,
          DSizes.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apps & Tools',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: DSizes.xs),
            Text(
              'Quick access to your workspace tools and settings.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: secondaryInk),
            ),
            const SizedBox(height: DSizes.md),
            Container(
              padding: const EdgeInsets.all(DSizes.md),
              decoration: BoxDecoration(
                color: isDark ? DColors.cardDark : DColors.cardLight,
                borderRadius: BorderRadius.circular(DSizes.cardRadius),
                border: Border.all(
                  color: isDark ? DColors.darkBorder : DColors.lightBorder,
                  width: DSizes.hairlineBorder,
                ),
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: apps.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: DSizes.md,
                  crossAxisSpacing: DSizes.sm,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (context, index) => _HubAppTile(item: apps[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubAppItem {
  const _HubAppItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _HubAppTile extends StatelessWidget {
  const _HubAppTile({required this.item});

  final _HubAppItem item;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DSizes.xs,
            vertical: DSizes.xs,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: isDark ? 0.16 : 0.12),
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  border: Border.all(
                    color: item.color.withValues(alpha: isDark ? 0.28 : 0.2),
                    width: DSizes.hairlineBorder,
                  ),
                ),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              const SizedBox(height: DSizes.xs),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
