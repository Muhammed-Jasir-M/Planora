import 'package:dedo/screens/username/username.dart';
import 'package:dedo/services/user_services.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:flutter/material.dart';

class DProfileHeader extends StatelessWidget {
  const DProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Stack containing profile picture (CircleAvatar)
        Stack(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage("assets/images/dp1.png"),
            ),
          ],
        ),

        const SizedBox(height: DSizes.sm),

        // Display username from UserService
        Text(
          UserService.username,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

        // Button to navigate to UsernameScreen for editing username
        TextButton.icon(
          onPressed: () {
            DHelperFunctions.navigateToScreen(context, const UsernameScreen());
          },
          icon: const Icon(Icons.edit, size: 16),
          label: const Text('Edit Profile'),
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
        ),
      ],
    );
  }
}
