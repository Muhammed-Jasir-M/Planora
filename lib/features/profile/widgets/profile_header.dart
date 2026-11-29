import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/services/user_services.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/features/profile/widgets/username_dialog.dart';
import 'package:dedo/shared/widgets/settings_section_card.dart';
import 'package:flutter/material.dart';

/// Profile section card with the current user name and an edit action.
class DProfileHeader extends StatefulWidget {
  const DProfileHeader({super.key});

  @override
  State<DProfileHeader> createState() => _DProfileHeaderState();
}

class _DProfileHeaderState extends State<DProfileHeader> {
  Future<void> _editName() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => const UsernameDialog(),
    );

    if (changed == true) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return DSettingsSectionCard(
      title: 'Profile',
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _editName,
            borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: DColors.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusMd,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: DColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          UserService.username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tap to change your name',
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(
                            color:
                                isDark
                                    ? DColors.darkInkSecondary
                                    : DColors.lightInkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: isDark ? DColors.darkInkSecondary : DColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
