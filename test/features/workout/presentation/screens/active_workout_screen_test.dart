import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/program_generation/domain/models/program_exercise.dart';
import 'package:go_up/features/workout/presentation/screens/active_workout_screen.dart';

void main() {
  test('programExerciseToWorkoutData maps restSeconds', () {
    final pe = const ProgramExercise(
      id: 1,
      dayId: 1,
      exercise: Exercise(
        id: 'ex_1',
        name: 'Squat',
        description: '',
        instructions: [],
        category: ExerciseCategory.legs,
        movementPattern: MovementPattern.squat,
        isCompound: true,
        priority: 1,
        primaryMuscles: [],
        secondaryMuscles: [],
        equipment: EquipmentType.barbell,
        difficulty: DifficultyLevel.intermediate,
        contraindications: [],
        replacementExercises: [],
        images: ExerciseImages(
          startPositionUrl: '',
          midPositionUrl: '',
          endPositionUrl: '',
        ),
      ),
      order: 0,
      sets: 3,
      reps: '10',
      restSeconds: 75,
    );

    final data = programExerciseToWorkoutData(pe);

    expect(data.id, 'ex_1');
    expect(data.name, 'Squat');
    expect(data.defaultSets, 3);
    expect(data.defaultReps, 10);
    expect(data.restSeconds, 75);
  });
}
