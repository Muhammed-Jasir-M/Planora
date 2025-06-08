import 'package:dedo/services/user_services.dart';
import 'package:flutter/material.dart';
import 'package:dedo/app.dart';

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Define a primary accent color used consistently for UI elements
    const primaryColor = Color.fromARGB(255, 0, 242, 255);

    return GestureDetector(
      // Dismiss keyboard when tapping outside input
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Color.fromARGB(255, 232, 239, 255),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            // Allows scrolling in case of small screen or keyboard open
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Display app logo to reinforce branding
                    Image.asset('assets/images/verified.png', height: 300),
                    const SizedBox(height: 24),

                    // Welcoming headline, styled with app theme and accent color
                    Text(
                      "Welcome to Dedo!",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                        color: primaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Prompt to guide user to enter their name
                    Text(
                      "What should we call you?",
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Input field for username with validation and styling
                    TextFormField(
                      controller: _controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submitName(),
                      maxLength: 30,
                      validator: _validateName,
                      decoration: InputDecoration(
                        hintText: "Enter your name",
                        filled: true,
                        fillColor: theme.cardColor,
                        prefixIcon: const Icon(Icons.person_outline),
                        counterText: '', // Hide character count text
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: primaryColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Submit button spans full width, with elevated styling
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submitName,
                        style: ElevatedButton.styleFrom(
                          elevation: 4,
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          "Continue",
                          style: TextStyle(fontSize: 16, color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
