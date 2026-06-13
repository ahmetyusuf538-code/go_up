import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/exercise.dart';
import '../viewmodels/exercise_library_notifier.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  final String exerciseId;

  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseAsync = ref.watch(exerciseDetailProvider(exerciseId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Egzersiz Detayi'),
      ),
      body: exerciseAsync.when(
        data: (exercise) => exercise != null
            ? _ExerciseDetailContent(exercise: exercise)
            : const Center(child: Text('Egzersiz bulunamadi.')),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Hata olustu: $error',
              style: const TextStyle(color: AppColors.error),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseDetailContent extends StatelessWidget {
  final Exercise exercise;

  const _ExerciseDetailContent({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and badges
          Row(
            children: [
              Expanded(
                child: Text(
                  exercise.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              if (exercise.isCompound)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Bilesik',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Priority
          Text(
            'Oncelik: ${exercise.priority}',
            style: TextStyle(
              color: AppColors.onSurface.withAlpha(179),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),

          // Description
          Text(
            'Aciklama',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(exercise.description),
          const SizedBox(height: 24),

          // Instructions
          Text(
            'Talimatlar',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          ...exercise.instructions.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key + 1}. ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Expanded(child: Text(entry.value)),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),

          // Info Grid
          _InfoSection(
            title: 'Bilgiler',
            items: [
              _InfoItem('Kategori', _categoryLabel(exercise.category)),
              _InfoItem('Hareket Kalibi', _movementPatternLabel(exercise.movementPattern)),
              _InfoItem('Zorluk', _difficultyLabel(exercise.difficulty)),
              _InfoItem('Ekipman', _equipmentLabel(exercise.equipment)),
            ],
          ),
          const SizedBox(height: 24),

          // Muscles
          _InfoSection(
            title: 'Calisan Kaslar',
            items: [
              _InfoItem('Birincil Kaslar', exercise.primaryMuscles.map(_muscleLabel).join(', ')),
              if (exercise.secondaryMuscles.isNotEmpty)
                _InfoItem('Ikincil Kaslar', exercise.secondaryMuscles.map(_muscleLabel).join(', ')),
            ],
          ),
          const SizedBox(height: 24),

          // Contraindications
          if (exercise.contraindications.isNotEmpty) ...[
            _InfoSection(
              title: 'Kontrendikasyonlar',
              items: [
                _InfoItem('Dikkat', exercise.contraindications.map(_bodyPartLabel).join(', ')),
              ],
            ),
            const SizedBox(height: 24),
          ],

          // Replacement exercises
          if (exercise.replacementExercises.isNotEmpty) ...[
            Text(
              'Alternatif Egzersizler',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: exercise.replacementExercises.map((replacement) {
                return Chip(
                  label: Text(replacement),
                  backgroundColor: AppColors.primaryLight.withAlpha(51),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Image placeholders
          Text(
            'Gorseller',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ImagePlaceholder(
                label: 'Baslangic',
                url: exercise.images.startPositionUrl,
              ),
              const SizedBox(width: 8),
              _ImagePlaceholder(
                label: 'Orta',
                url: exercise.images.midPositionUrl,
              ),
              const SizedBox(width: 8),
              _ImagePlaceholder(
                label: 'Bitis',
                url: exercise.images.endPositionUrl,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _categoryLabel(ExerciseCategory category) {
    switch (category) {
      case ExerciseCategory.chest: return 'Gogus';
      case ExerciseCategory.back: return 'Sirt';
      case ExerciseCategory.legs: return 'Bacak';
      case ExerciseCategory.shoulders: return 'Omuz';
      case ExerciseCategory.arms: return 'Kol';
      case ExerciseCategory.core: return 'Core';
      case ExerciseCategory.mobility: return 'Mobilite';
      case ExerciseCategory.pelvicFloor: return 'Pelvik Taban';
    }
  }

  String _movementPatternLabel(MovementPattern pattern) {
    switch (pattern) {
      case MovementPattern.push: return 'Itme';
      case MovementPattern.pull: return 'Cekme';
      case MovementPattern.squat: return 'Cokme';
      case MovementPattern.hinge: return 'Menteşe';
      case MovementPattern.lunge: return 'Lunge';
      case MovementPattern.carry: return 'Tasima';
      case MovementPattern.rotation: return 'Rotasyon';
      case MovementPattern.core: return 'Core';
      case MovementPattern.mobility: return 'Mobilite';
    }
  }

  String _difficultyLabel(DifficultyLevel difficulty) {
    switch (difficulty) {
      case DifficultyLevel.beginner: return 'Baslangic';
      case DifficultyLevel.intermediate: return 'Orta';
      case DifficultyLevel.advanced: return 'Ileri';
    }
  }

  String _equipmentLabel(EquipmentType equipment) {
    switch (equipment) {
      case EquipmentType.bodyweight: return 'Vucut Agirligi';
      case EquipmentType.dumbbell: return 'Dambil';
      case EquipmentType.barbell: return 'Barbell';
      case EquipmentType.resistanceBand: return 'Elastik Bant';
      case EquipmentType.machine: return 'Makine';
      case EquipmentType.kettlebell: return 'Kettlebell';
    }
  }

  String _muscleLabel(MuscleGroup muscle) {
    switch (muscle) {
      case MuscleGroup.chest: return 'Gogus';
      case MuscleGroup.back: return 'Sirt';
      case MuscleGroup.shoulders: return 'Omuz';
      case MuscleGroup.biceps: return 'Biceps';
      case MuscleGroup.triceps: return 'Triceps';
      case MuscleGroup.forearms: return 'On Kol';
      case MuscleGroup.quadriceps: return 'Quadriceps';
      case MuscleGroup.hamstrings: return 'Hamstrings';
      case MuscleGroup.glutes: return 'Gluteus';
      case MuscleGroup.calves: return 'Baldır';
      case MuscleGroup.core: return 'Core';
      case MuscleGroup.hipFlexors: return 'Kalca Fleksorleri';
      case MuscleGroup.pelvicFloor: return 'Pelvik Taban';
    }
  }

  String _bodyPartLabel(BodyPart part) {
    switch (part) {
      case BodyPart.neck: return 'Boyun';
      case BodyPart.shoulder: return 'Omuz';
      case BodyPart.elbow: return 'Dirsek';
      case BodyPart.wrist: return 'Bilek';
      case BodyPart.lowerBack: return 'Bel';
      case BodyPart.hip: return 'Kalca';
      case BodyPart.knee: return 'Diz';
      case BodyPart.ankle: return 'Ayak Bilegi';
    }
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<_InfoItem> items;

  const _InfoSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      item.label,
                      style: TextStyle(
                        color: AppColors.onSurface.withAlpha(179),
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.value,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _InfoItem {
  final String label;
  final String value;

  const _InfoItem(this.label, this.value);
}

class _ImagePlaceholder extends StatelessWidget {
  final String label;
  final String url;

  const _ImagePlaceholder({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.onSurface.withAlpha(26)),
            ),
            child: const Center(
              child: Icon(Icons.image, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.onSurface.withAlpha(179),
            ),
          ),
        ],
      ),
    );
  }
}
