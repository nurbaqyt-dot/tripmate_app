import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/cascade_reveal.dart';
import '../../../core/widgets/trip_photo.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<Map<String, String>> _slides = [
    {
      'cover': 'amalfi',
      'title': 'Plan it.',
      'description': 'Your next great story starts with a simple plan.',
    },
    {
      'cover': 'kyoto',
      'title': 'Pack it.',
      'description': 'Keep every detail, list and place in one calm space.',
    },
    {
      'cover': 'alps',
      'title': 'Go.',
      'description': 'Make room for the moments you will remember.',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Блок 2.4: жизненный цикл StatefulWidget.
    debugPrint('TripMate onboarding opened');
  }

  @override
  void dispose() {
    _pageController.dispose();
    // Блок 2.4: освобождаем PageController при закрытии экрана.
    debugPrint('TripMate onboarding closed');
    super.dispose();
  }

  Future<void> _continue() async {
    if (_currentPage == _slides.length - 1) {
      await ref.read(settingsStateProvider).completeOnboarding();
      if (!mounted) return;
      // Блок 5.2: переход к Trips по имени маршрута.
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.auth,
        (route) => false,
      );
      return;
    }

    _pageController.nextPage(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _skip() async {
    final settings = ref.read(settingsStateProvider);
    await settings.completeOnboarding();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.auth,
      (route) => false,
      arguments: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompactHeight = size.height < 700;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return TripPhoto(
                seed: slide['cover']!,
                child: const SizedBox.expand(),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.imageGlass,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.imageGlassBorder),
                        ),
                        child: const Icon(
                          Icons.explore_rounded,
                          color: AppColors.imageForeground,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'TripMate',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: AppColors.imageForeground),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _skip,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.imageForeground,
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: List<Widget>.generate(_slides.length, (index) {
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 4,
                          margin: EdgeInsets.only(
                            right: index == _slides.length - 1 ? 0 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: index <= _currentPage
                                ? AppColors.imageForeground
                                : AppColors.imageUnselectedSegment,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CascadeReveal(
                          key: ValueKey('onboarding-title-$_currentPage'),
                          child: Text(
                            _slides[_currentPage]['title']!,
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(color: AppColors.imageForeground),
                          ),
                        ),
                        const SizedBox(height: 8),
                        CascadeReveal(
                          key: ValueKey('onboarding-description-$_currentPage'),
                          index: 1,
                          child: Text(
                            _slides[_currentPage]['description']!,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: AppColors.imageSecondaryText,
                                  fontSize: 16,
                                ),
                          ),
                        ),
                        SizedBox(height: isCompactHeight ? 20 : 28),
                        CascadeReveal(
                          key: ValueKey('onboarding-button-$_currentPage'),
                          index: 2,
                          child: AppButton(
                            label: _currentPage == _slides.length - 1
                                ? 'Get started'
                                : 'Continue',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: _continue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isCompactHeight ? 2 : 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
