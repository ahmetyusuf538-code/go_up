import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/exercise_repository_impl.dart';
import '../../domain/models/exercise.dart';

final exerciseLibraryProvider = FutureProvider<List<Exercise>>((ref) async {
  final repo = ExerciseRepositoryImpl();
  return repo.getAllExercises();
});

final exerciseDetailProvider = FutureProvider.family<Exercise?, String>((ref, id) async {
  final repo = ExerciseRepositoryImpl();
  return repo.getExerciseById(id);
});
