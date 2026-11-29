import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:planora/app.dart';

/// Screen to collect and set the username before entering the main app.
/// Uses a form to validate user input and updates shared user state.
class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  // Controller to manage the input field for username
  final TextEditingController _controller = TextEditingController();

  // Key to access and validate the form state
  final _formKey = GlobalKey<FormState>();

  /// Validates the entered username according to length constraints.
  /// Ensures the name is not empty, not too short, and not too long.
  /// Returns an error string if invalid, else null.
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    if (value.trim().length < 2) {
      return 'Name too short (min 2 characters)';
    }
    if (value.trim().length > 30) {
      return 'Name too long (max 30 characters)';
    }
    return null;
  }

  /// Handles form submission:
  /// - Validates input using the form key
  /// - If valid, updates the global username in UserService
  /// - Navigates to the main app screen, replacing current screen
  void _submitName() {
    if (_formKey.currentState!.validate()) {
      UserService.username = _controller.text.trim();

      // Using pushReplacement to prevent going back to username screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MyApp()),
      );
    }
  }

  @override
  void dispose() {
    // Dispose the controller to free up resources
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      // Dismiss keyboard when tapping outside input
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Display app logo or visual icon to reinforce branding
                  Icon(
                    Icons.task_alt_rounded,
                    size: 96,
                    color: DColors.primary,
                  ),
                  const SizedBox(height: 24),

                  // Welcoming headline
                  Text(
                    "Welcome to Planora",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Slogan
                  Text(
                    "Simplicity is the ultimate sophistication.",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.white60 : DColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Beautiful Raised Form Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark ? DColors.darkContainer : Colors.white,
                      borderRadius: BorderRadius.circular(24),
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
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "What should we call you?",
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),

                        // Input field for username with validation and styling
                        DTextFormField(
                          controller: _controller,
                          autofocus: true,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submitName(),
                          maxLength: 30,
                          validator: _validateName,
                          hintText: "Enter your name",
                          fillColor: isDark ? DColors.dark : DColors.light,
                          prefixIcon: Icons.person_outline,
                          title: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: DSizes.md,
                            vertical: DSizes.md,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Submit button spans full width, with elevated styling
                        DButton(
                          onTap: _submitName,
                          btnTitle: "Get Started",
                          width: double.infinity,
                          height: 50,
                          btnColor: DColors.primary,
                          textColor: Colors.white,
                          borderRadius: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
