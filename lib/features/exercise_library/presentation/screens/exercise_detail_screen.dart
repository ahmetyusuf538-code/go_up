import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/exercise.dart';
import '../../data/sources/exercise_image_service.dart';
import '../viewmodels/exercise_library_notifier.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  final String exerciseId;

  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseAsync = ref.watch(exerciseDetailProvider(exerciseId));

    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz Detayi')),
      body: exerciseAsync.when(
        data: (exercise) => exercise != null
            ? _ExerciseDetailContent(exercise: exercise)
            : const Center(child: Text('Egzersiz bulunamadi.')),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('$error',
                style: const TextStyle(color: AppColors.error),
                textAlign: TextAlign.center),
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
    final images = ExerciseImageService.images(exercise.id);
    final animationUrl = ExerciseImageService.animation(exercise.id);
    final hasImages = images.isNotEmpty || animationUrl != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(exercise.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        )),
              ),
              if (exercise.isCompound)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('Bilesik',
                      style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${exercise.caloriePerMinute.toStringAsFixed(0)} kcal/dk  |  Oncelik: ${exercise.priority}',
              style: TextStyle(color: AppColors.onSurface.withAlpha(179), fontSize: 14)),
          const SizedBox(height: 16),

          // Exercise images
          if (hasImages) ...[
            _ImageGallery(images: images, animationUrl: animationUrl),
            const SizedBox(height: 16),
          ],

          Text(exercise.description),
          const SizedBox(height: 24),

          // Instructions
          Text('Talimatlar',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...exercise.instructions.asMap().entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22, height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Center(
                        child: Text('${entry.key + 1}',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(entry.value)),
                  ],
                ),
              )),
          const SizedBox(height: 24),

          _InfoSection(title: 'Bilgiler', items: [
            _InfoItem('Kategori', _categoryLabel(exercise.category)),
            _InfoItem('Hareket Kalibi', _movementPatternLabel(exercise.movementPattern)),
            _InfoItem('Zorluk', _difficultyLabel(exercise.difficulty)),
            _InfoItem('Ekipman', _equipmentLabel(exercise.equipment)),
            _InfoItem('Kalori', '${exercise.caloriePerMinute.toStringAsFixed(1)} kcal/dk'),
          ]),
          const SizedBox(height: 24),

          _InfoSection(title: 'Calisan Kaslar', items: [
            _InfoItem('Birincil', exercise.primaryMuscles.map(_muscleLabel).join(', ')),
            if (exercise.secondaryMuscles.isNotEmpty)
              _InfoItem('Ikincil', exercise.secondaryMuscles.map(_muscleLabel).join(', ')),
          ]),

          if (exercise.contraindications.isNotEmpty) ...[
            const SizedBox(height: 24),
            _InfoSection(title: 'Dikkat', items: [
              _InfoItem('Sakincali', exercise.contraindications.map(_bodyPartLabel).join(', ')),
            ]),
          ],

          if (exercise.replacementExercises.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Alternatif Egzersizler',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: exercise.replacementExercises.map((r) =>
                Chip(label: Text(r), backgroundColor: AppColors.primaryLight.withAlpha(51)),
              ).toList(),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _categoryLabel(ExerciseCategory c) => switch (c) {
    ExerciseCategory.chest => 'Gogus', ExerciseCategory.back => 'Sirt',
    ExerciseCategory.legs => 'Bacak', ExerciseCategory.shoulders => 'Omuz',
    ExerciseCategory.arms => 'Kol', ExerciseCategory.core => 'Core',
    ExerciseCategory.mobility => 'Mobilite', ExerciseCategory.pelvicFloor => 'Pelvik',
  };
  String _movementPatternLabel(MovementPattern p) => switch (p) {
    MovementPattern.push => 'Itme', MovementPattern.pull => 'Cekme',
    MovementPattern.squat => 'Cokme', MovementPattern.hinge => 'Menteşe',
    MovementPattern.lunge => 'Lunge', MovementPattern.carry => 'Tasima',
    MovementPattern.rotation => 'Rotasyon', MovementPattern.core => 'Core',
    MovementPattern.mobility => 'Mobilite',
  };
  String _difficultyLabel(DifficultyLevel d) => switch (d) {
    DifficultyLevel.beginner => 'Baslangic', DifficultyLevel.intermediate => 'Orta',
    DifficultyLevel.advanced => 'Ileri',
  };
  String _equipmentLabel(EquipmentType e) => switch (e) {
    EquipmentType.bodyweight => 'Vucut Agirligi', EquipmentType.dumbbell => 'Dambil',
    EquipmentType.barbell => 'Barbell', EquipmentType.resistanceBand => 'Elastik Bant',
    EquipmentType.machine => 'Makine', EquipmentType.kettlebell => 'Kettlebell',
  };
  String _muscleLabel(MuscleGroup m) => switch (m) {
    MuscleGroup.chest => 'Gogus', MuscleGroup.back => 'Sirt', MuscleGroup.shoulders => 'Omuz',
    MuscleGroup.biceps => 'Biceps', MuscleGroup.triceps => 'Triceps', MuscleGroup.forearms => 'On Kol',
    MuscleGroup.quadriceps => 'Quadriceps', MuscleGroup.hamstrings => 'Hamstrings',
    MuscleGroup.glutes => 'Gluteus', MuscleGroup.calves => 'Baldır', MuscleGroup.core => 'Core',
    MuscleGroup.hipFlexors => 'Kalca Fleksor', MuscleGroup.pelvicFloor => 'Pelvik Taban',
  };
  String _bodyPartLabel(BodyPart p) => switch (p) {
    BodyPart.neck => 'Boyun', BodyPart.shoulder => 'Omuz', BodyPart.elbow => 'Dirsek',
    BodyPart.wrist => 'Bilek', BodyPart.lowerBack => 'Bel', BodyPart.hip => 'Kalca',
    BodyPart.knee => 'Diz', BodyPart.ankle => 'Ayak Bilegi',
  };
}

class _ImageGallery extends StatefulWidget {
  final List<String> images;
  final String? animationUrl;
  const _ImageGallery({required this.images, this.animationUrl});

  @override
  State<_ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<_ImageGallery> {
  int _currentIndex = 0;
  bool _showAnimation = false;

  int get _totalItems => widget.images.length + (widget.animationUrl != null ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    if (_totalItems == 0) return const SizedBox.shrink();

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 240,
            width: double.infinity,
            child: _showAnimation && widget.animationUrl != null
                ? Lottie.network(
                    widget.animationUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, e, s) => _buildImage(widget.images[_currentIndex]),
                  )
                : _buildImage(widget.images.isNotEmpty
                    ? widget.images[_currentIndex.clamp(0, widget.images.length - 1)]
                    : ''),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.animationUrl != null)
              _tab('3D Animasyon', _showAnimation, () => setState(() => _showAnimation = true)),
            if (widget.images.isNotEmpty) ...[
              if (widget.animationUrl != null) const SizedBox(width: 8),
              _tab('Baslangic', !_showAnimation && _currentIndex == 0,
                  () => setState(() { _showAnimation = false; _currentIndex = 0; })),
              if (widget.images.length > 1) ...[
                const SizedBox(width: 8),
                _tab('Bitis', !_showAnimation && _currentIndex == 1,
                    () => setState(() { _showAnimation = false; _currentIndex = 1; })),
              ],
            ],
          ],
        ),
      ],
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.grey.shade700,
              fontSize: 12, fontWeight: FontWeight.w600,
            )),
      ),
    );
  }

  Widget _buildImage(String url) {
    if (url.isEmpty) {
      return Container(
        color: Colors.grey.shade200,
        child: const Center(child: Icon(Icons.image, size: 48, color: Colors.grey)),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (_, p) => Container(
        color: Colors.grey.shade100,
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (_, e, s) => Container(
        color: Colors.grey.shade100,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Gorsel yuklenemedi', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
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
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 120, child: Text(item.label,
                      style: TextStyle(color: AppColors.onSurface.withAlpha(179), fontSize: 14))),
                  Expanded(child: Text(item.value, style: const TextStyle(fontSize: 14))),
                ],
              ),
            )),
      ],
    );
  }
}

class _InfoItem {
  final String label, value;
  const _InfoItem(this.label, this.value);
}
