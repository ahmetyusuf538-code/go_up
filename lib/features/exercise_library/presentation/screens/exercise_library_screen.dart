import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/exercise.dart';
import '../viewmodels/exercise_library_notifier.dart';
import '../viewmodels/exercise_search_notifier.dart';

class ExerciseLibraryScreen extends ConsumerWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercisesAsync = ref.watch(exerciseLibraryProvider);
    final searchState = ref.watch(exerciseSearchProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Isim, kas veya ekipman ara...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onChanged: (q) =>
                ref.read(exerciseSearchProvider.notifier).search(q),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('Tumu'),
                  selected: searchState.selectedCategory == null,
                  onSelected: (_) => ref
                      .read(exerciseSearchProvider.notifier)
                      .filterByCategory(null),
                ),
              ),
              ...ExerciseCategory.values.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_categoryLabel(cat)),
                    selected: searchState.selectedCategory == cat,
                    onSelected: (_) => ref
                        .read(exerciseSearchProvider.notifier)
                        .filterByCategory(cat),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: exercisesAsync.when(
            data: (exercises) {
              ref
                  .read(exerciseSearchProvider.notifier)
                  .setExercises(exercises);
              final filtered = searchState.filtered;
              if (filtered.isEmpty) {
                return const Center(
                    child: Text('Eslesen egzersiz bulunamadi'));
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Text('${filtered.length} egzersiz',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text('${exercises.length} toplam',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      padding: const EdgeInsets.only(bottom: 16),
                      itemBuilder: (context, index) =>
                          _ExerciseListItem(exercise: filtered[index]),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('$error',
                    style: const TextStyle(color: AppColors.error),
                    textAlign: TextAlign.center),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _categoryLabel(ExerciseCategory category) {
    switch (category) {
      case ExerciseCategory.chest:
        return 'Gogus';
      case ExerciseCategory.back:
        return 'Sirt';
      case ExerciseCategory.legs:
        return 'Bacak';
      case ExerciseCategory.shoulders:
        return 'Omuz';
      case ExerciseCategory.arms:
        return 'Kol';
      case ExerciseCategory.core:
        return 'Core';
      case ExerciseCategory.mobility:
        return 'Mobilite';
      case ExerciseCategory.pelvicFloor:
        return 'Pelvik';
    }
  }
}

class _ExerciseListItem extends StatelessWidget {
  final Exercise exercise;
  const _ExerciseListItem({required this.exercise});

  Color _categoryColor(ExerciseCategory c) {
    switch (c) {
      case ExerciseCategory.chest: return Colors.red;
      case ExerciseCategory.back: return Colors.blue;
      case ExerciseCategory.legs: return Colors.orange;
      case ExerciseCategory.shoulders: return Colors.purple;
      case ExerciseCategory.arms: return Colors.teal;
      case ExerciseCategory.core: return Colors.brown;
      case ExerciseCategory.mobility: return Colors.green;
      case ExerciseCategory.pelvicFloor: return Colors.pink;
    }
  }

  IconData _categoryIcon(ExerciseCategory c) {
    switch (c) {
      case ExerciseCategory.chest:
      case ExerciseCategory.back:
      case ExerciseCategory.shoulders:
        return Icons.accessibility_new;
      case ExerciseCategory.legs: return Icons.directions_run;
      case ExerciseCategory.arms: return Icons.fitness_center;
      case ExerciseCategory.core: return Icons.self_improvement;
      case ExerciseCategory.mobility: return Icons.accessibility;
      case ExerciseCategory.pelvicFloor: return Icons.health_and_safety;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _categoryColor(exercise.category);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/exercises/${exercise.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: catColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_categoryIcon(exercise.category), color: catColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(exercise.name,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (exercise.isCompound)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withAlpha(25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Bilesik',
                              style: TextStyle(color: AppColors.secondary, fontSize: 10, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _tag(exercise.category.name, catColor),
                        const SizedBox(width: 6),
                        _tag(_diffLabel(exercise.difficulty), _diffColor(exercise.difficulty)),
                        const SizedBox(width: 6),
                        Icon(Icons.local_fire_department, size: 12, color: Colors.grey.shade500),
                        const SizedBox(width: 2),
                        Text('${exercise.caloriePerMinute.toStringAsFixed(0)} kcal/dk',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                        ),
                        const Spacer(),
                        Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade400),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: color)),
    );
  }

  Color _diffColor(DifficultyLevel d) {
    switch (d) {
      case DifficultyLevel.beginner: return Colors.green;
      case DifficultyLevel.intermediate: return Colors.orange;
      case DifficultyLevel.advanced: return Colors.red;
    }
  }

  String _diffLabel(DifficultyLevel d) {
    switch (d) {
      case DifficultyLevel.beginner: return 'Baslangic';
      case DifficultyLevel.intermediate: return 'Orta';
      case DifficultyLevel.advanced: return 'Ileri';
    }
  }
}
