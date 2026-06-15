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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        _OnboardingOptionGroup<ActivityLevel>(
          label: 'Aktivite seviyesi',
          values: ActivityLevel.values,
          selected: data.activityLevel,
          labelOf: _activityLabel,
          iconOf: _activityIcon,
          subtitleOf: _activitySub,
          onSelect: notifier.updateActivityLevel,
        ),
        const SizedBox(height: 24),
        _OnboardingOptionGroup<ExperienceLevel>(
          label: 'Deneyim seviyesi',
          values: ExperienceLevel.values,
          selected: data.experienceLevel,
          labelOf: _expLabel,
          iconOf: _expIcon,
          subtitleOf: _expSub,
          onSelect: notifier.updateExperienceLevel,
        ),
      ],
    );
  }

  String _activityLabel(ActivityLevel l) => switch (l) {
        ActivityLevel.sedentary => 'Hareketsiz',
        ActivityLevel.lightlyActive => 'Az aktif',
        ActivityLevel.moderatelyActive => 'Orta aktif',
        ActivityLevel.veryActive => 'Çok aktif',
      };

  String _activitySub(ActivityLevel l) => switch (l) {
        ActivityLevel.sedentary => 'Masa başı, spor yok',
        ActivityLevel.lightlyActive => 'Haftada 1-2 gün',
        ActivityLevel.moderatelyActive => 'Haftada 3-5 gün',
        ActivityLevel.veryActive => 'Her gün aktif',
      };

  IconData _activityIcon(ActivityLevel l) => switch (l) {
        ActivityLevel.sedentary => Icons.weekend_outlined,
        ActivityLevel.lightlyActive => Icons.directions_walk_outlined,
        ActivityLevel.moderatelyActive => Icons.directions_run_outlined,
        ActivityLevel.veryActive => Icons.bolt_outlined,
      };

  String _expLabel(ExperienceLevel l) => switch (l) {
        ExperienceLevel.beginner => 'Yeni başlıyorum',
        ExperienceLevel.intermediate => 'Orta seviye',
        ExperienceLevel.advanced => 'İleri seviye',
      };

  String _expSub(ExperienceLevel l) => switch (l) {
        ExperienceLevel.beginner => 'Egzersiz alışkanlığım yok',
        ExperienceLevel.intermediate => 'Düzenli ama sistematik değil',
        ExperienceLevel.advanced => 'Yıllardır aktif antrenman',
      };

  IconData _expIcon(ExperienceLevel l) => switch (l) {
        ExperienceLevel.beginner => Icons.eco_outlined,
        ExperienceLevel.intermediate => Icons.trending_up_outlined,
        ExperienceLevel.advanced => Icons.emoji_events_outlined,
      };
}

class _OnboardingOptionGroup<T> extends StatelessWidget {
  final String label;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final String Function(T) subtitleOf;
  final IconData Function(T) iconOf;
  final void Function(T) onSelect;

  const _OnboardingOptionGroup({
    required this.label,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.subtitleOf,
    required this.iconOf,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 10),
        ...values.map((v) => _OptionCard(
              label: labelOf(v),
              subtitle: subtitleOf(v),
              icon: iconOf(v),
              selected: selected == v,
              onTap: () => onSelect(v),
            )),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFEEEDFE)
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? const Color(0xFF7F77DD)
                : colorScheme.outlineVariant,
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFCECBF6)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected
                    ? const Color(0xFF534AB7)
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? const Color(0xFF3C3489)
                          : colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected
                          ? const Color(0xFF534AB7)
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF7F77DD), size: 20),
          ],
        ),
      ),
    );
  }
}
