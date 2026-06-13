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
              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) =>
                    _ExerciseListItem(exercise: filtered[index]),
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

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Row(
          children: [
            Expanded(
              child: Text(exercise.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            if (exercise.isCompound)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Bilesik',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
          ],
        ),
        subtitle: Text(
          '${_catLabel(exercise.category)} | ${_diffLabel(exercise.difficulty)} | ${_eqLabel(exercise.equipment)}',
          style: TextStyle(
              color: AppColors.onSurface.withAlpha(179), fontSize: 13),
        ),
        onTap: () => context.push('/exercises/${exercise.id}'),
      ),
    );
  }

  String _catLabel(ExerciseCategory c) {
    switch (c) {
      case ExerciseCategory.chest: return 'Gogus';
      case ExerciseCategory.back: return 'Sirt';
      case ExerciseCategory.legs: return 'Bacak';
      case ExerciseCategory.shoulders: return 'Omuz';
      case ExerciseCategory.arms: return 'Kol';
      case ExerciseCategory.core: return 'Core';
      case ExerciseCategory.mobility: return 'Mobilite';
      case ExerciseCategory.pelvicFloor: return 'Pelvik';
    }
  }

  String _diffLabel(DifficultyLevel d) {
    switch (d) {
      case DifficultyLevel.beginner: return 'Baslangic';
      case DifficultyLevel.intermediate: return 'Orta';
      case DifficultyLevel.advanced: return 'Ileri';
    }
  }

  String _eqLabel(EquipmentType e) {
    switch (e) {
      case EquipmentType.bodyweight: return 'Vucut';
      case EquipmentType.dumbbell: return 'Dambil';
      case EquipmentType.barbell: return 'Barbell';
      case EquipmentType.resistanceBand: return 'Bant';
      case EquipmentType.machine: return 'Makine';
      case EquipmentType.kettlebell: return 'Kettlebell';
    }
  }
}
