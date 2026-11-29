import 'package:dedo/features/profile/widgets/username_dialog.dart';
import 'package:dedo/core/services/user_services.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:flutter/material.dart';

class DProfileHeader extends StatefulWidget {
  const DProfileHeader({super.key});

  @override
  State<DProfileHeader> createState() => _DProfileHeaderState();
}

class _DProfileHeaderState extends State<DProfileHeader> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? const Color(0xFF939EFF) : DColors.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? DColors.darkContainer : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow:
            isDark
                ? null
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Name",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark ? Colors.white54 : Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  UserService.username,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : DColors.dark,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_outlined, size: 20, color: iconColor),
            onPressed: () async {
              final changed = await showDialog<bool>(
                context: context,
                builder: (_) => const UsernameDialog(),
              );

              if (changed == true) {
                setState(() {});
              }
            },
            tooltip: 'Edit Username',
          ),
        ],
      ),
    );
  }
}
