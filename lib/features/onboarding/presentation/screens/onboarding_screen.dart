import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/onboarding_notifier.dart';
import 'body_pain_screen.dart';
import 'fitness_level_screen.dart';
import 'goal_screen.dart';
import 'personal_info_screen.dart';
import 'workout_preferences_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;

  static const _stepTitles = [
    'Kisisel Bilgiler',
    'Fitness Seviyesi',
    'Antrenman Tercihleri',
    'Hedef',
    'Agrili Bolgeler',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Adim ${state.currentStep + 1}/5 - ${_stepTitles[state.currentStep]}'),
        leading: state.currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  notifier.previousStep();
                  _goToPage(state.currentStep - 1);
                },
              )
            : null,
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          const PersonalInfoScreen(),
          const FitnessLevelScreen(),
          const WorkoutPreferencesScreen(),
          const GoalScreen(),
          const BodyPainScreen(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.error != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(state.error!,
                        style: const TextStyle(color: Colors.red, fontSize: 13)),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: state.isLoading
                  ? null
                  : () async {
                      if (state.currentStep < 4) {
                        notifier.nextStep();
                        _goToPage(state.currentStep + 1);
                      } else {
                        await notifier.completeOnboarding();
                        if (!mounted) return;
                        final currentState = ref.read(onboardingNotifierProvider);
                        if (currentState.error == null && context.mounted) {
                          context.go('/main');
                        }
                      }
                    },
              child: state.isLoading
                  ? const CircularProgressIndicator()
                  : Text(state.currentStep < 4 ? 'Devam' : 'Tamamla'),
            ),
          ),
        ],
      ),
    );
  }
}
