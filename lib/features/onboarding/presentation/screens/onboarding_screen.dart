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

  static const _coachMessages = [
    'Merhaba! Ben senin kişisel antrenörün.\nSeni biraz tanıyalım — temel bilgilerini gir.',
    'Harika! Şu anki aktivite ve deneyim seviyeni merak ediyorum.',
    'Antrenmanlarını nasıl planlamak istediğini söyle.',
    'Sana özel program oluşturmak için — asıl hedefiniz ne?',
    'Son bir şey — ağrılı bölgelerini bilmek egzersizleri doğru seçmeme yardımcı olur.',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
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
    final step = state.currentStep;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Progress dots
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: List.generate(5, (i) {
                  final isDone = i < step;
                  final isActive = i == step;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 6),
                    height: 4,
                    width: isActive ? 32 : isDone ? 24 : 16,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: isDone
                          ? const Color(0xFF1D9E75)
                          : isActive
                              ? const Color(0xFF7F77DD)
                              : colorScheme.outlineVariant,
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 4),
            Text(
              'Adım ${step + 1} / 5',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),

            // Coach balonu
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEDFE),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('🏋️', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        key: ValueKey(step),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(14),
                            bottomLeft: Radius.circular(14),
                            bottomRight: Radius.circular(14),
                          ),
                        ),
                        child: Text(
                          _coachMessages[step],
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Adım içeriği
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  PersonalInfoScreen(),
                  FitnessLevelScreen(),
                  WorkoutPreferencesScreen(),
                  GoalScreen(),
                  BodyPainScreen(),
                ],
              ),
            ),

            // Hata mesajı
            if (state.error != null)
              Container(
                width: double.infinity,
                color: colorScheme.errorContainer,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: colorScheme.onErrorContainer, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Alt butonlar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  if (step > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: OutlinedButton(
                        onPressed: () {
                          notifier.previousStep();
                          _goToPage(step - 1);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                        ),
                        child: const Icon(Icons.arrow_back, size: 20),
                      ),
                    ),
                  Expanded(
                    child: FilledButton(
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              if (step < 4) {
                                notifier.nextStep();
                                _goToPage(step + 1);
                              } else {
                                await notifier.completeOnboarding();
                                if (!mounted) return;
                                final s = ref.read(onboardingNotifierProvider);
                                if (s.error == null && context.mounted) {
                                  context.go('/main');
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF7F77DD),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: state.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              step < 4 ? 'Devam' : 'Başlayalım 🚀',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                    ),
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
