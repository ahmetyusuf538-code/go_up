import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/onboarding/data/models/user_profile_entity.dart';
import '../../features/exercise_library/data/models/exercise_entity.dart';
import '../../features/program_generation/data/models/program_entity.dart';
import '../../features/program_generation/data/models/program_day_entity.dart';
import '../../features/program_generation/data/models/program_exercise_entity.dart';
import '../../features/workout/data/models/workout_session_entity.dart';
import '../../features/workout/data/models/set_log_entity.dart';
import '../../features/progress/data/models/body_measurement_entity.dart';

class IsarDatabase {
  static Isar? _instance;
  static bool _opening = false;

  static Future<Isar> get instance async {
    if (_instance != null) return _instance!;

    if (_opening) {
      while (_opening) {
        await Future.delayed(const Duration(milliseconds: 50));
        if (_instance != null) return _instance!;
      }
    }
    _opening = true;

    try {
      String dirPath;
      try {
        final dir = await getApplicationDocumentsDirectory();
        dirPath = dir.path;
      } catch (_) {
        dirPath = '.';
      }

      _instance = await Isar.open(
        [
          UserProfileEntitySchema, ExerciseEntitySchema, ProgramEntitySchema,
          ProgramDayEntitySchema, ProgramExerciseEntitySchema,
          WorkoutSessionEntitySchema, SetLogEntitySchema,
          BodyMeasurementEntitySchema,
        ],
        directory: dirPath,
        maxSizeMiB: 256,
      );
      return _instance!;
    } finally {
      _opening = false;
    }
  }

  static Future<void> close() async {
    await _instance?.close();
    _instance = null;
  }
}
