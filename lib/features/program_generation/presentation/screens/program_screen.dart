import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/program.dart';
import '../../domain/models/program_day.dart';
import '../viewmodels/program_notifier.dart';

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
                    : () => _generateProgram(ref),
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
              child: Row(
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
                  TextButton.icon(
                    onPressed: genState.isLoading
                        ? null
                        : () => _generateProgram(ref),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Yenile'),
                  ),
                ],
              ),
            ),
          ),
        ),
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

  void _generateProgram(WidgetRef ref) {
    ref.read(programNotifierProvider.notifier).generateProgram().then((_) {
      ref.invalidate(activeProgramProvider);
    });
  }
}
