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
        Stack(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage("assets/images/dp1.png"),
            ),
          ],
        ),

        const SizedBox(height: DSizes.sm),

        Text(
          UserService.username,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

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
