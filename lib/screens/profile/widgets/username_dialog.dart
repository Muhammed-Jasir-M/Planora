import 'package:flutter/material.dart';
import 'package:dedo/services/user_services.dart';

/// A dialog widget that allows users to edit and save their username.
/// Uses a form with validation to ensure input correctness.
/// On successful submission, updates the username in the UserService.
class UsernameDialog extends StatefulWidget {
  const UsernameDialog({super.key});

  @override
  State<UsernameDialog> createState() => _UsernameDialogState();
}

class _UsernameDialogState extends State<UsernameDialog> {
  // Form key to manage form state and validation
  final _formKey = GlobalKey<FormState>();

  // Controller for the username text field, initialized with current username
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize controller with the existing username so user can edit it
    _controller = TextEditingController(text: UserService.username);
  }

  /// Validates the username input according to the rules:
  /// - Must not be empty or whitespace only
  /// - Minimum length of 2 characters
  /// - Maximum length of 30 characters
  ///
  /// Returns an error message string if invalid, or null if valid.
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
    return null; // valid input
  }

  /// Handles form submission.
  /// Validates the form, updates the username in the UserService if valid,
  /// and closes the dialog returning true to indicate success.
  void _submit() {
    if (_formKey.currentState!.validate()) {
      // Save trimmed username
      UserService.username = _controller.text.trim();
      // Close dialog and notify caller of successful save
      Navigator.of(context).pop(true);
    }
    // If invalid, the form will show validation errors automatically
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Define a custom primary color used for borders and buttons
    const primaryColor = Color.fromARGB(255, 0, 242, 255);

    return Dialog(
      // Rounded corners and some elevation for a floating card effect
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 10,
      insetPadding: const EdgeInsets.all(24), // padding from screen edges
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min, // shrink dialog height to fit content
          children: [
            // Dialog title with emphasized styling
            Text(
              'Edit Username',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),

            // Form wraps the input field to enable validation
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _controller,
                autofocus: true, // auto focus to bring up keyboard immediately
                textCapitalization:
                    TextCapitalization.words, // capitalize each word
                maxLength: 30, // max input length enforced by keyboard UI
                validator: _validateName, // validation callback

                decoration: InputDecoration(
                  hintText: 'Enter your name',
                  prefixIcon: const Icon(Icons.person_outline),
                  filled: true,
                  fillColor: theme.cardColor, // match card background color
                  counterText: '', // hide character counter below the field
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),

                  // Border styling for different field states
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: primaryColor.withOpacity(0.5),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: primaryColor, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.red),
                  ),
                ),

                // Submit form on keyboard "done" action
                onFieldSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(height: 20),

            // Action buttons row: Cancel and Save
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey[700],
                      side: BorderSide(color: Colors.grey.shade400),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.black,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
