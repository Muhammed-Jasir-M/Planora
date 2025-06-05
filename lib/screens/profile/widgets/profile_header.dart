import 'package:dedo/screens/profile/widgets/username_dialog.dart';
import 'package:dedo/services/user_services.dart';
import 'package:dedo/utils/constants/sizes.dart';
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
    final iconColor = isDark ? const Color.fromARGB(255, 147, 158, 255) : Colors.black;

    return Column(
      children: [
        // Stack containing profile picture (CircleAvatar)
        Stack(
          children: const [
            CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage("assets/images/dp1.png"),
            ),
          ],
        ),

        const SizedBox(height: DSizes.sm),

        // Display username from UserService
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              UserService.username,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.edit, size: 16, color: iconColor),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () async {
                final changed = await showDialog<bool>(
                  context: context,
                  builder: (_) => const UsernameDialog(),
                );

                if (changed == true) {
                  setState(() {
                    // Refresh UI
                  });
                }
              },
              tooltip: 'Edit Profile',
            ),
          ],
        ),
      ],
    );
  }
}
