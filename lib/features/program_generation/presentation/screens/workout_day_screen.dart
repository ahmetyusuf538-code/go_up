import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../workout/presentation/viewmodels/workout_notifier.dart';
import '../viewmodels/program_notifier.dart';

class WorkoutDayScreen extends ConsumerWidget {
  final int dayId;

  const WorkoutDayScreen({required this.dayId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programAsync = ref.watch(activeProgramProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Antrenman Gunu')),
      body: programAsync.when(
        data: (program) {
          if (program == null) {
            return const Center(child: Text('Program bulunamadi'));
          }
          final day = program.days.firstWhere(
            (d) => d.id == dayId,
            orElse: () => throw Exception('Gun bulunamadi: $dayId'),
          );

          if (day.isRestDay) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bedtime, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('Gun ${day.dayNumber} - Dinlenme',
                      style: Theme.of(context).textTheme.headlineSmall),
                ],
              ),
            );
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
                        const Icon(Icons.fitness_center, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(day.focus,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                          fontWeight: FontWeight.bold)),
                              Text(
                                  '${day.exercises.length} egzersiz',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: day.exercises.length,
                  itemBuilder: (context, index) {
                    final pe = day.exercises[index];
                    final showHeader = index == 0 ||
                        pe.phase != day.exercises[index - 1].phase;
                    final phaseColor = switch (pe.phase) {
                      'warmup' => Colors.orange,
                      'cooldown' => Colors.teal,
                      _ => AppColors.primary,
                    };
                    final phaseLabel = switch (pe.phase) {
                      'warmup' => 'ISINMA',
                      'cooldown' => 'SOGUMA',
                      _ => 'ANA ANTRENMAN',
                    };

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showHeader)
                          Padding(
                            padding: const EdgeInsets.only(top: 16, bottom: 6),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: phaseColor.withAlpha(30),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(phaseLabel,
                                    style: TextStyle(
                                      fontSize: 11, fontWeight: FontWeight.w700,
                                      color: phaseColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (pe.phase != 'main')
                                  Text(
                                    pe.phase == 'warmup' ? 'Vucudu antrenmana hazirla' : 'Kaslari gevset ve rahatla',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                  ),
                              ],
                            ),
                          ),
                        Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: phaseColor,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${pe.order + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(pe.exercise.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15)),
                                      const SizedBox(height: 4),
                                      Text(
                                        pe.phase == 'warmup' || pe.phase == 'cooldown'
                                            ? '${pe.reps}  |  ${pe.exercise.caloriePerMinute.toStringAsFixed(0)} kcal/dk'
                                            : '${pe.sets} set x ${pe.reps} tekrar  |  Dinlenme: ${pe.restSeconds}s  |  ${pe.exercise.caloriePerMinute.toStringAsFixed(0)} kcal/dk',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (pe.exercise.isCompound && pe.phase == 'main')
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary.withAlpha(30),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text('Bilesik',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.secondary)),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          final notifier =
                              ref.read(workoutNotifierProvider.notifier);
                          final session = await notifier.startWorkout(
                            day.programId,
                            dayId,
                          );
                          if (context.mounted) {
                            context.push('/workout/session/${session.id}');
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Hata: $e')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Antrenmani Baslat'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
      ),
    );
  }
}
