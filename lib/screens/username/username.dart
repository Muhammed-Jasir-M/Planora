import 'package:dedo/services/user_services.dart';
import 'package:flutter/material.dart';
import 'package:dedo/app.dart';

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  // Controller to get text input from the user
  final TextEditingController _controller = TextEditingController();

  // Key to identify the form and validate inputs
  final _formKey = GlobalKey<FormState>();

  // Function to handle submission of the username
  void _submitName() {
    // Validate form inputs
    if (_formKey.currentState!.validate()) {
      // Save the username to UserService after trimming spaces
      UserService.username = _controller.text.trim();

      // Navigate to the main app screen and replace this one
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MyApp()),
      );
    }
  }

  // Validation logic for username input field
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
    return null; // Valid input
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      // Dismiss keyboard when tapping outside text field
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: theme.colorScheme.background,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey, // Assign form key for validation
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon representing user/person
                    const Icon(
                      Icons.person_pin,
                      size: 80,
                      color: Colors.deepPurple,
                    ),
                    const SizedBox(height: 16),

                    // Welcome text
                    Text(
                      "Welcome to Dedo!",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Prompt to enter username
                    Text(
                      "What should we call you?",
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.hintColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Input field for username
                    TextFormField(
                      controller: _controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submitName(), // Submit on done
                      maxLength: 30,
                      validator: _validateName, // Validation logic
                      decoration: InputDecoration(
                        hintText: "Enter your name",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: theme.cardColor,
                        prefixIcon: const Icon(Icons.person_outline),
                        counterText: '', // Hide character counter
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Continue button to submit username
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submitName,
                        style: ElevatedButton.styleFrom(
                          elevation: 3,
                          backgroundColor: theme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Continue",
                          style: TextStyle(fontSize: 16),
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
