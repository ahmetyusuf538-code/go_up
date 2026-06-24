import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/domain/enums.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';
import '../../data/repositories/program_memory_repository_io.dart';
import '../../domain/models/program.dart';
import '../../domain/models/program_day.dart';
import '../../domain/services/coaching/coaching_recommendation.dart';
import '../../domain/services/coaching/models/recommendation_type.dart';
import '../../../../shared/widgets/app_scaffold_shell.dart';
import '../viewmodels/program_notifier.dart';
import 'program_variant_selection_screen.dart';

class ProgramScreen extends ConsumerWidget {
  const ProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileExistsAsync = ref.watch(userProfileExistsProvider);
    final activeProgramAsync = ref.watch(activeProgramProvider);
    final genState = ref.watch(programNotifierProvider);

    return profileExistsAsync.when(
      data: (hasProfile) {
        if (!hasProfile) {
          return _buildNoProfile(context);
        }
        return activeProgramAsync.when(
          data: (program) {
            if (program == null || program.days.isEmpty) {
              return _buildEmpty(context, ref, genState);
            }
            return _buildProgram(context, program, genState, ref);
          },
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Hata: $e', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(activeProgramProvider),
                  child: const Text('Tekrar Dene'),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
    );
  }

  Widget _buildNoProfile(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Henuz profiliniz yok',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            const Text(
              'Program olusturmak icin once profilinizi tamamlayin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/onboarding'),
                icon: const Icon(Icons.edit),
                label: const Text('Profili Olustur'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(
      BuildContext context, WidgetRef ref, AsyncValue<void> genState) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, size: 64,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            const Text('Henuz bir programiniz yok',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            const Text(
              'Profilinize uygun bilimsel bir egzersiz programi olusturalim.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: genState.isLoading
                    ? null
                    : () => _generateProgram(context, ref),
                icon: genState.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome),
                label: Text(genState.isLoading
                    ? 'Olusturuluyor...'
                    : 'Program Olustur'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            if (genState.hasError) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _friendlyError(genState.error.toString()),
                          style: const TextStyle(color: Colors.red, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProgram(BuildContext context, Program program,
      AsyncValue<void> genState, WidgetRef ref) {
    final compAsync = ref.watch(programCompletionProvider(program.id));
    final weekGroups = <int, List<ProgramDay>>{};
    for (final day in program.days) {
      final week = ((day.dayNumber - 1) ~/ 7) + 1;
      weekGroups.putIfAbsent(week, () => []).add(day);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(program.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              '${program.daysPerWeek} gun / ${program.weeksDuration} hafta',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ilerleme',
                        onPressed: () => MainShell.switchTab(3),
                        icon: const Icon(Icons.trending_up_rounded, size: 20),
                      ),
                      TextButton.icon(
                        onPressed: genState.isLoading
                            ? null
                            : () => _confirmRenew(context, ref),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Yenile'),
                      ),
                    ],
                  ),
                  compAsync.when(
                    data: (comp) {
                      if (comp.planned == 0) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${comp.completed}/${comp.planned} antrenman',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const Spacer(),
                                Text(
                                  '${(comp.ratio * 100).toInt()}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: comp.ratio,
                                minHeight: 6,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
        compAsync.when(
          data: (comp) {
            if (comp.isComplete) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D9E75).withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF1D9E75).withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          color: Color(0xFF1D9E75), size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Program Tamamlandi!',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: Color(0xFF1D9E75))),
                            Text(
                              '${comp.completed}/${comp.planned} antrenman yaptin.',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: genState.isLoading
                            ? null
                            : () => _generateProgram(context, ref),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1D9E75),
                        ),
                        child: const Text('Yeni Program'),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (comp.isExpired) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE67E22).withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFFE67E22).withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_rounded,
                          color: Color(0xFFE67E22), size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Program suren doldu',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: Color(0xFFE67E22))),
                            Text(
                              '${comp.completed}/${comp.planned} antrenman tamamlandi.',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        // Coaching recommendations
        _CoachingSection(programId: program.id),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: weekGroups.length,
            itemBuilder: (context, weekIdx) {
              final week = weekGroups.keys.toList()..sort();
              final days = weekGroups[week[weekIdx]]!;
              final totalExercises = days
                  .where((d) => !d.isRestDay)
                  .fold<int>(0, (s, d) => s + d.exercises.length);
              final trainingDays = days.where((d) => !d.isRestDay).length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('Hafta ${week[weekIdx]}',
                            style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('$trainingDays antrenman gunu  |  $totalExercises egzersiz',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  ...days.map((day) => Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    color: day.isRestDay ? Colors.grey.shade100 : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: day.isRestDay
                            ? Colors.grey.shade300
                            : Theme.of(context).colorScheme.primary,
                        child: Icon(
                          day.isRestDay ? Icons.bedtime : Icons.fitness_center,
                          color: Colors.white, size: 16,
                        ),
                      ),
                      title: Text(
                        day.focus,
                        style: TextStyle(
                          fontWeight: day.isRestDay ? FontWeight.normal : FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: day.isRestDay
                          ? const Text('Dinlenme', style: TextStyle(fontSize: 12))
                          : Text('${day.exercises.length} egzersiz',
                              style: const TextStyle(fontSize: 12)),
                      trailing: day.isRestDay ? null : const Icon(Icons.chevron_right, size: 20),
                      dense: true,
                      onTap: day.isRestDay
                          ? null
                          : () => context.push('/program/day/${day.id}'),
                    ),
                  )),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  String _friendlyError(String error) {
    if (error.contains('User profile not found')) {
      return 'Profil bulunamadi. Lutfen once profilinizi olusturun.';
    }
    if (error.contains('No exercises')) {
      return 'Egzersiz verisi yuklenemedi. Uygulamayi yeniden baslatin.';
    }
    if (error.contains('No duration rules') ||
        error.contains('Missing rules')) {
      return 'Program kurallari eksik. Uygulamayi guncelleyin.';
    }
    return error;
  }

  Future<void> _confirmRenew(BuildContext context, WidgetRef ref) async {
    final programAsync = ref.read(activeProgramProvider);
    final program = programAsync.valueOrNull;
    if (program == null) {
      _generateProgram(context, ref);
      return;
    }

    final previewAsync =
        ref.read(renewalPreviewProvider(program.id));
    final preview = previewAsync.valueOrNull;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Programi Yenile?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mevcut program arsivlenecek ve yeni bir program olusturulacak.'),
              if (preview != null) ...[
                const SizedBox(height: 14),
                Text(
                    'Tamamlanan: ${preview.completedWorkouts}/${preview.plannedWorkouts} antrenman',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (preview.adaptedCount > 0) ...[
                  const SizedBox(height: 4),
                  Text('Adapte edilen: ${preview.adaptedCount} egzersiz',
                      style: const TextStyle(fontSize: 13)),
                ],
                if (preview.hardExercises.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('En zorlandigin: ${preview.hardExercises.take(3).join(", ")}',
                      style: const TextStyle(fontSize: 13, color: Color(0xFFE24B4A))),
                ],
                if (preview.easyExercises.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('En kolay: ${preview.easyExercises.take(3).join(", ")}',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF1D9E75))),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Iptal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Yenile')),
        ],
      ),
    );
    if (confirm == true) {
      _generateProgram(context, ref);
    }
  }

  void _generateProgram(BuildContext context, WidgetRef ref) {
    ref.read(programVariantsProvider.notifier).generateVariants().then((_) {
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProgramVariantSelectionScreen()),
        );
      }
    });
  }
}

class _CoachingSection extends ConsumerWidget {
  final int programId;

  const _CoachingSection({required this.programId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(coachingRecommendationsProvider);

    return async.when(
      data: (recommendations) {
        if (recommendations.isEmpty) return const SizedBox.shrink();
        return Column(
          children: recommendations.map((r) => _CoachingCard(
                recommendation: r,
                programId: programId,
              )).toList(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _CoachingCard extends ConsumerWidget {
  final CoachingRecommendation recommendation;
  final int programId;

  const _CoachingCard({
    required this.recommendation,
    required this.programId,
  });

  Color get _color => switch (recommendation.priority) {
        3 => const Color(0xFF7F77DD),
        2 => const Color(0xFFE67E22),
        _ => const Color(0xFF1D9E75),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _color.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _color.withAlpha(50)),
        ),
        child: Row(
          children: [
            Icon(
              recommendation.type == RecommendationType.progression
                  ? Icons.trending_up_rounded
                  : recommendation.type == RecommendationType.recovery
                      ? Icons.self_improvement_rounded
                      : Icons.lightbulb_outline_rounded,
              color: _color,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recommendation.title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: _color)),
                  Text(recommendation.message,
                      style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
            if (recommendation.type == RecommendationType.progression)
              TextButton(
                onPressed: () => _acceptLevelUp(ref),
                child: const Text('Yukselt', style: TextStyle(fontSize: 12)),
              ),
            if (recommendation.type == RecommendationType.replacement &&
                recommendation.exerciseId != null &&
                recommendation.replacementId != null)
              TextButton(
                onPressed: () => _acceptReplacement(
                    ref, recommendation.exerciseId!,
                    recommendation.replacementId!),
                child:
                    const Text('Degistir', style: TextStyle(fontSize: 12)),
              ),
            TextButton(
              onPressed: () => _dismissRecommendation(
                  ref, recommendation),
              child: const Text('Kapat', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _acceptLevelUp(WidgetRef ref) async {
    final profileRepo = UserProfileRepositoryImpl();
    final profile = await profileRepo.getUserProfile();
    if (profile == null) return;

    final newLevel = profile.experienceLevel == ExperienceLevel.beginner
        ? ExperienceLevel.intermediate
        : ExperienceLevel.advanced;

    final updated = profile.copyWith(experienceLevel: newLevel);
    await profileRepo.saveUserProfile(updated);
    ref.invalidate(coachingRecommendationsProvider);
  }

  void _acceptReplacement(
      WidgetRef ref, String exerciseId, String replacementId) async {
    final repo = ProgramMemoryRepository();
    await repo.saveReplacementPreference(exerciseId, replacementId);
    ref.invalidate(coachingRecommendationsProvider);
  }

  void _dismissRecommendation(
      WidgetRef ref, CoachingRecommendation recommendation) async {
    final repo = ProgramMemoryRepository();

    if (recommendation.type == RecommendationType.replacement &&
        recommendation.exerciseId != null) {
      await repo.dismissReplacement(recommendation.exerciseId!);
    }

    await repo.saveCooldown(
      recommendation.type.name,
      recommendation.exerciseId,
      DateTime.now().add(const Duration(days: 7)),
    );

    ref.invalidate(coachingRecommendationsProvider);
  }
}
