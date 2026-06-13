import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class FitnessLevelScreen extends ConsumerWidget {
  const FitnessLevelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);
    final data = notifier.data;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Aktivite Seviyesi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ActivityLevel.values.map((level) {
              return ChoiceChip(
                label: Text(_activityLevelLabel(level)),
                selected: data.activityLevel == level,
                onSelected: (selected) {
                  if (selected) notifier.updateActivityLevel(level);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('Deneyim Seviyesi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ExperienceLevel.values.map((level) {
              return ChoiceChip(
                label: Text(_experienceLevelLabel(level)),
                selected: data.experienceLevel == level,
                onSelected: (selected) {
                  if (selected) notifier.updateExperienceLevel(level);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _activityLevelLabel(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary: return 'Hareketsiz';
      case ActivityLevel.lightlyActive: return 'Az Aktif';
      case ActivityLevel.moderatelyActive: return 'Orta Aktif';
      case ActivityLevel.veryActive: return 'Cok Aktif';
    }
  }

  String _experienceLevelLabel(ExperienceLevel level) {
    switch (level) {
      case ExperienceLevel.beginner: return 'Baslangic';
      case ExperienceLevel.intermediate: return 'Orta';
      case ExperienceLevel.advanced: return 'Ileri';
    }
  }
}
