import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/onboarding/widgets/onboarding_preview_cards.dart';
import 'package:planora/features/username/username.dart';
import 'package:planora/shared/widgets/button.dart';

/// Multi-step onboarding walkthrough following the Hybrid Modern Editorial design.
/// Introduces key Planora capabilities with tactile UI previews and page indicators.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<_OnboardingItem> _pages = const [
    _OnboardingItem(
      badge: 'FOCUS',
      title: 'Intentional Planning',
      subtitle:
          'Focus on what matters most today. Schedule tasks with priority tiers and time blocks.',
      accentColor: DColors.primary,
      preview: TaskPreviewCard(),
    ),
    _OnboardingItem(
      badge: 'ORGANIZATION',
      title: 'Tactile Structure',
      subtitle:
          'Categorize and organize your routine with custom colors, distinct icons, and clean separation.',
      accentColor: DColors.warmAmber,
      preview: CategoryPreviewCard(),
    ),
    _OnboardingItem(
      badge: 'MOMENTUM',
      title: 'Productivity Insights',
      subtitle:
          'Track completion rates, maintain daily streaks, and discover your peak focus windows.',
      accentColor: DColors.forestSage,
      preview: InsightsPreviewCard(),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    HapticFeedback.lightImpact();
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    final box = GetStorage();
    box.write('onboarding_completed', true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const UsernameScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final isLastPage = _currentIndex == _pages.length - 1;

    return Scaffold(
      backgroundColor: isDark ? DColors.bgDark : DColors.bgLight,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Skip button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DSizes.defaultSpace,
                vertical: DSizes.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Planora Brand Mark Small
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: DColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.task_alt_rounded,
                          size: 16,
                          color: DColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Planora',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  if (!isLastPage)
                    TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        _finishOnboarding();
                      },
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          color:
                              isDark
                                  ? DColors.darkInkSecondary
                                  : DColors.lightInkSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),

            // PageView: Walkthrough Slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final item = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DSizes.defaultSpace,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category / Pill Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: item.accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            item.badge,
                            style: TextStyle(
                              color: item.accentColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: DSizes.sm),

                        // Slide Title
                        Text(
                          item.title,
                          style: Theme.of(
                            context,
                          ).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: DSizes.xs),

                        // Slide Subtitle
                        Text(
                          item.subtitle,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color:
                                isDark
                                    ? DColors.darkInkSecondary
                                    : DColors.lightInkSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: DSizes.lg),

                        // Mock Preview Card
                        item.preview,
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Navigation: Indicator + Next/Get Started Button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                0,
                DSizes.defaultSpace,
                DSizes.lg,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Dot/Pill Indicator
                  Row(
                    children: List.generate(_pages.length, (index) {
                      final isSelected = index == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 6),
                        width: isSelected ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? DColors.primary
                                  : (isDark
                                      ? DColors.darkBorder
                                      : DColors.lightBorder),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),

                  // Next / Get Started Action
                  DButton(
                    onTap: _onNext,
                    btnTitle: isLastPage ? 'Get Started' : 'Next',
                    width: isLastPage ? 140 : 100,
                    height: 48,
                    btnColor: DColors.primary,
                    icon: isLastPage ? Icons.arrow_forward_rounded : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.preview,
  });

  final String badge;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Widget preview;
}
