import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/data/json_store.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/exercise_library/domain/repositories/exercise_repository.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/onboarding/domain/repositories/user_profile_repository.dart';
import 'package:go_up/features/program_generation/data/repositories/recency_repository.dart';
import 'package:go_up/features/program_generation/data/services/program_generation_service_impl.dart';
import 'package:go_up/features/program_generation/domain/models/program.dart';
import 'package:go_up/features/program_generation/domain/repositories/program_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const _profile = UserProfile(
    age: 30, gender: Gender.male,
    activityLevel: ActivityLevel.moderatelyActive,
    experienceLevel: ExperienceLevel.beginner,
    goal: Goal.buildMuscle,
    location: WorkoutLocation.home,
    daysPerWeek: 3, sessionDuration: 60,
    painRegions: [],
  );

  group('Program variant generation', () {
    late ProgramGenerationServiceImpl service;
    late FakeExerciseRepository exerciseRepo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      JsonStore.clearCache();
      exerciseRepo = FakeExerciseRepository();
      service = ProgramGenerationServiceImpl();
      final tracker = await RecencyRepository.load();
      await RecencyRepository.save(tracker);
    });

    test('service generates 3 distinct programs with different seeds', () async {
      final p0 = await service.generate(_profile, exerciseRepo.all, seed: 0);
      final p1 = await service.generate(_profile, exerciseRepo.all, seed: 1);
      final p2 = await service.generate(_profile, exerciseRepo.all, seed: 2);

      final ids0 = _exerciseIds(p0);
      final ids1 = _exerciseIds(p1);
      final ids2 = _exerciseIds(p2);

      expect(ids0, isNotEmpty);
      expect(ids1, isNotEmpty);
      expect(ids2, isNotEmpty);

      final differ01 = !_setEquals(ids0, ids1);
      final differ02 = !_setEquals(ids0, ids2);
      final differ12 = !_setEquals(ids1, ids2);
      expect(differ01 || differ02 || differ12, isTrue,
          reason: 'Expected at least one variant pair to have different exercises');
    });

    test('RecencyRepository save persists tracker state', () async {
      final tracker = await RecencyRepository.load();
      tracker.recordSession(['ex_squat', 'ex_pushup'], weekIndex: 1);
      await RecencyRepository.save(tracker);

      final loaded = await RecencyRepository.load();
      final r = loaded.getRecency('ex_squat');
      expect(r.last1, isTrue);
      expect(r.sameWeek, isTrue);
      expect(r.last3, isTrue);
    });

    test('RecencyRepository load returns fresh tracker when no data saved', () async {
      JsonStore.clearCache();
      SharedPreferences.setMockInitialValues({});
      final tracker = await RecencyRepository.load();
      expect(tracker.sessionIndex, 0);
      expect(tracker.weekIndex, 0);
    });
  });
}

Set<String> _exerciseIds(Program p) {
  final ids = <String>{};
  for (final day in p.days.where((d) => !d.isRestDay)) {
    for (final pe in day.exercises.where((e) => e.phase == 'main')) {
      ids.add(pe.exercise.id);
    }
  }
  return ids;
}

bool _setEquals(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

class FakeExerciseRepository implements ExerciseRepository {
  final List<Exercise> all;

  FakeExerciseRepository() : all = _makeExercises();

  static List<Exercise> _makeExercises() {
    final exercises = <Exercise>[];
    var id = 1;
    for (final category in ExerciseCategory.values) {
      for (final pattern in [MovementPattern.push, MovementPattern.pull,
                             MovementPattern.squat, MovementPattern.hinge,
                             MovementPattern.lunge, MovementPattern.core]) {
        if (id > 50) break;
        final isBeginner = id % 4 != 0;
        exercises.add(Exercise(
          id: 'ex_var_${id++}',
          name: 'Test $category $pattern',
          description: '',
          instructions: [],
          category: category,
          movementPattern: pattern,
          isCompound: id % 3 == 0,
          priority: (id % 3) + 1,
          primaryMuscles: [MuscleGroup.quadriceps, MuscleGroup.glutes],
          secondaryMuscles: [],
          equipment: EquipmentType.bodyweight,
          difficulty: isBeginner ? DifficultyLevel.beginner : DifficultyLevel.intermediate,
          contraindications: [],
          replacementExercises: [],
          images: const ExerciseImages(startPositionUrl: '', midPositionUrl: '', endPositionUrl: ''),
        ));
      }
    }
    return exercises;
  }

  @override Future<List<Exercise>> getAllExercises() async => all;
  @override Future<Exercise?> getExerciseById(String id) async =>
      all.cast<Exercise?>().firstWhere((e) => e!.id == id, orElse: () => null);
  @override Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category) async =>
      all.where((e) => e.category == category).toList();
  @override Future<void> seedExercisesIfNeeded() async {}
}
