import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../exercise_library/data/repositories/exercise_repository_io.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../data/repositories/program_memory_repository_io.dart';
import '../../domain/models/program.dart';
import '../../domain/services/exercise_filter.dart';
import '../../domain/services/program_builder.dart';
import '../../domain/services/program_generation_service.dart';
import '../../domain/services/program_json_converter.dart';

class ProgramGenerationServiceImpl implements ProgramGenerationService {
  static const _maxReplacementsPerGeneration = 1;

  @override
  Future<Program> generate(
      UserProfile profile, List<Exercise> allExercises, {int? seed}) async {
    final filtered = ExerciseFilter.filter(allExercises, profile);
    if (filtered.isEmpty) {
      throw Exception(
          'Uygun egzersiz bulunamadi. Profil ayarlarinizi kontrol edin.');
    }

    final adaptRepo = AdaptationRepositoryImpl();
    final adaptations = await adaptRepo.getAllAdaptations();

    final builder = ProgramBuilder();
    final baseProgram =
        await builder.build(profile, filtered,
            adaptations: adaptations, seed: seed ?? DateTime.now().millisecondsSinceEpoch);

    final memoryRepo = ProgramMemoryRepository();
    final memory = await memoryRepo.getMemory();

    if (memory.replacementPreferences.isEmpty) {
      return baseProgram;
    }

    final exerciseRepo = ExerciseRepositoryImpl();
    await exerciseRepo.seedExercisesIfNeeded();

    final replacementExercises =
        allExercises.where((e) => filtered.contains(e)).toList();

    var program = baseProgram;
    var applied = 0;

    for (final entry in memory.replacementPreferences.entries) {
      if (applied >= _maxReplacementsPerGeneration) break;

      final newExercise = await exerciseRepo.getExerciseById(entry.value);
      if (newExercise != null &&
          replacementExercises.any((e) => e.id == newExercise.id)) {
        program = _applySingleReplacement(program, entry.key, newExercise);
        applied++;
      }
    }

    await memoryRepo.clearReplacements();
    return program;
  }

  Program _applySingleReplacement(
      Program program, String hardId, Exercise replacement) {
    final newDays = program.days.map((day) {
      if (day.isRestDay) return day;

      final newExercises = day.exercises.map((pe) {
        if (pe.phase == 'main' && pe.exercise.id == hardId) {
          return pe.copyWith(exercise: replacement);
        }
        return pe;
      }).toList();

      return day.copyWith(exercises: newExercises);
    }).toList();

    return program.copyWith(days: newDays);
  }

  @override
  Future<Map<String, dynamic>> generateAsJson(
      UserProfile profile, List<Exercise> allExercises) async {
    final program = await generate(profile, allExercises);
    return ProgramJsonConverter.toJson(program);
  }
}
