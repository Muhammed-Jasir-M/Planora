import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/lock_gate.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/main/main_page.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/text_form_field.dart';

/// Screen to collect user name before entering Planora.
/// Follows the Hybrid Modern Editorial design system with brand emblem,
/// tactile card surface, and Finora Cyan accents.
class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();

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

  void _submitName() {
    HapticFeedback.lightImpact();
    if (_formKey.currentState!.validate()) {
      UserService.username = _controller.text.trim();

      // Ensure onboarding is marked completed
      final box = GetStorage();
      box.write('onboarding_completed', true);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LockGate(child: MainPage())),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: isDark ? DColors.bgDark : DColors.bgLight,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: DSizes.defaultSpace,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Brand Logo Emblem
                    Container(
                      width: 80,
                      height: 80,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? DColors.cardDark : DColors.cardLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              isDark ? DColors.darkBorder : DColors.lightBorder,
                          width: 1.0,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/logos/app_icon.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: DSizes.md),

                    // Welcoming Headline
                    Text(
                      'Welcome to Planora',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: DSizes.xs),

                    // Editorial Subtitle
                    Text(
                      'Personalize your workspace to begin.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color:
                            isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary,
                      ),
                    ),
                    const SizedBox(height: DSizes.lg),

                    // Tactile Form Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(DSizes.defaultSpace),
                      decoration: BoxDecoration(
                        color: isDark ? DColors.cardDark : DColors.cardLight,
                        borderRadius: BorderRadius.circular(DSizes.cardRadius),
                        border: Border.all(
                          color:
                              isDark ? DColors.darkBorder : DColors.lightBorder,
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'What should we call you?',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: DSizes.xs),
                          Text(
                            'This name will appear on your daily dashboard.',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(
                              color:
                                  isDark
                                      ? DColors.darkInkTertiary
                                      : DColors.lightInkTertiary,
                            ),
                          ),
                          const SizedBox(height: DSizes.md),

                          // Standardized DTextFormField
                          DTextFormField(
                            controller: _controller,
                            focusNode: _focusNode,
                            title: 'Your Name',
                            hintText: 'e.g. Alex, Maya',
                            prefixIcon: Icons.person_outline_rounded,
                            maxLength: 30,
                            validator: _validateName,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submitName(),
                          ),
                          const SizedBox(height: DSizes.md),

                          // Tactile Submit Button
                          DButton(
                            onTap: _submitName,
                            btnTitle: 'Enter Planora',
                            width: double.infinity,
                            height: 50,
                            btnColor: DColors.primary,
                            icon: Icons.arrow_forward_rounded,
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
      ),
    );
  }
}
