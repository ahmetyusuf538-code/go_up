import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class WorkoutPreferencesScreen extends ConsumerWidget {
  const WorkoutPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);
    final data = notifier.data;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        // Antrenman yeri
        const _Label(text: 'Antrenman yeri'),
        const SizedBox(height: 10),
        Row(
          children: WorkoutLocation.values.map((loc) {
            final isHome = loc == WorkoutLocation.home;
            final sel = data.location == loc;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: isHome ? 6 : 0, left: isHome ? 0 : 6),
                child: _IconSelectCard(
                  label: isHome ? 'Evde' : 'Spor salonu',
                  icon: isHome ? Icons.home_outlined : Icons.fitness_center_outlined,
                  selected: sel,
                  onTap: () => notifier.updateLocation(loc),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        // Haftalık gün
        const _Label(text: 'Haftada kaç gün?'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [2, 3, 4, 5, 6].map((days) {
            final sel = data.daysPerWeek == days;
            return _ChipCard(
              label: '$days gün',
              selected: sel,
              onTap: () => notifier.updateDaysPerWeek(days),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        // Seans süresi
        const _Label(text: 'Seans süresi'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [20, 30, 45, 60, 90].map((dur) {
            final sel = data.sessionDuration == dur;
            return _ChipCard(
              label: '$dur dk',
              selected: sel,
              onTap: () => notifier.updateSessionDuration(dur),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class _IconSelectCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _IconSelectCard({
    required this.label,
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
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEEDFE) : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF7F77DD) : colorScheme.outlineVariant,
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 28,
                color: selected ? const Color(0xFF534AB7) : colorScheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: selected ? const Color(0xFF3C3489) : colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipCard extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChipCard({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEEDFE) : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? const Color(0xFF7F77DD) : colorScheme.outlineVariant,
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: selected ? const Color(0xFF3C3489) : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
