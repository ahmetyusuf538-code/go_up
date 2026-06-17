import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../exercise_library/data/repositories/exercise_repository_io.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../data/repositories/program_memory_repository_io.dart';
import '../../domain/models/program.dart';
import '../../domain/models/program_day.dart';
import '../../domain/services/exercise_filter.dart';
import '../../domain/services/program_builder.dart';
import '../../domain/services/program_generation_service.dart';
import '../../domain/services/program_json_converter.dart';

class ProgramGenerationServiceImpl implements ProgramGenerationService {
  @override
  Future<Program> generate(
      UserProfile profile, List<Exercise> allExercises) async {
    final filtered = ExerciseFilter.filter(allExercises, profile);
    if (filtered.isEmpty) {
      throw Exception(
          'Uygun egzersiz bulunamadi. Profil ayarlarinizi kontrol edin.');
    }

    final adaptRepo = AdaptationRepositoryImpl();
    final adaptations = await adaptRepo.getAllAdaptations();

    final builder = ProgramBuilder();
    var program =
        builder.build(profile, filtered, adaptations: adaptations);

    final memoryRepo = ProgramMemoryRepository();
    final memory = await memoryRepo.getMemory();

    if (memory.replacementPreferences.isNotEmpty) {
      final exerciseRepo = ExerciseRepositoryImpl();
      await exerciseRepo.seedExercisesIfNeeded();

      final target = memory.replacementPreferences.entries.first;
      final replacementExercises =
          allExercises.where((e) => filtered.contains(e)).toList();
      final newExercise = await exerciseRepo.getExerciseById(target.value);

      if (newExercise != null &&
          replacementExercises.any((e) => e.id == newExercise.id)) {
        program = _applySingleReplacement(
            program, target.key, newExercise);
      }

      await memoryRepo.clearReplacements();
    }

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
