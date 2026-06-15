import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);
    final data = notifier.data;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: Goal.values.map((goal) {
        final sel = data.goal == goal;
        final colorScheme = Theme.of(context).colorScheme;
        return GestureDetector(
          onTap: () => notifier.updateGoal(goal),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: sel ? const Color(0xFFEEEDFE) : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: sel ? const Color(0xFF7F77DD) : colorScheme.outlineVariant,
                width: sel ? 1.5 : 0.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFFCECBF6) : colorScheme.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(_goalEmoji(goal), style: const TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _goalLabel(goal),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: sel ? const Color(0xFF3C3489) : colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _goalSub(goal),
                        style: TextStyle(
                          fontSize: 12,
                          color: sel ? const Color(0xFF534AB7) : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (sel)
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF7F77DD), size: 20),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  String _goalLabel(Goal g) => switch (g) {
        Goal.loseWeight => 'Kilo vermek',
        Goal.buildMuscle => 'Kas geliştirmek',
        Goal.gainStrength => 'Kuvvet kazanmak',
        Goal.generalHealth => 'Genel sağlık',
        Goal.mobility => 'Esneklik & mobilite',
        Goal.pelvicHealth => 'Pelvik taban sağlığı',
      };

  String _goalSub(Goal g) => switch (g) {
        Goal.loseWeight => 'Yağ yakma odaklı program',
        Goal.buildMuscle => 'Hacim ve hipertrofi',
        Goal.gainStrength => 'Güç ve performans',
        Goal.generalHealth => 'Uzun vadeli sağlıklı yaşam',
        Goal.mobility => 'Eklem sağlığı ve esneme',
        Goal.pelvicHealth => 'Pelvik taban egzersizleri',
      };

  String _goalEmoji(Goal g) => switch (g) {
        Goal.loseWeight => '🔥',
        Goal.buildMuscle => '💪',
        Goal.gainStrength => '🏋️',
        Goal.generalHealth => '❤️',
        Goal.mobility => '🧘',
        Goal.pelvicHealth => '🌸',
      };
}
