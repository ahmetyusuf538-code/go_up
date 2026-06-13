# OpenGo Flutter Migrasyon - Implementasyon Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** OpenGo Android fitness uygulamasını Flutter'a taşımak — 8 Isar collection, Riverpod state management, go_router navigation, JSON-based program motoru, ve movement pattern tabanlı egzersiz seçimi ile.

**Architecture:** Feature-First + Clean Architecture Hybrid. Her feature data/domain/presentation katmanlarına sahip. Data layer Isar entities ile, domain layer freezed modellerle, presentation layer Riverpod + go_router ile çalışır.

**Tech Stack:** Flutter 3.9+, Isar, Riverpod, go_router, freezed, json_serializable, logger, shared_preferences

---

## Dosya Yapısı (Planlanan)

```
lib/
├── core/
│   ├── data/
│   │   └── isar_database.dart
│   ├── domain/
│   │   └── enums.dart
│   ├── navigation/
│   │   └── app_router.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   └── utils/
│       └── logger.dart
├── features/
│   ├── onboarding/
│   │   ├── data/
│   │   │   ├── models/user_profile_entity.dart
│   │   │   └── repositories/user_profile_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── models/user_profile.dart
│   │   │   └── repositories/user_profile_repository.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── onboarding_screen.dart
│   │       │   ├── personal_info_screen.dart
│   │       │   ├── fitness_level_screen.dart
│   │       │   ├── workout_preferences_screen.dart
│   │       │   ├── goal_screen.dart
│   │       │   └── body_pain_screen.dart
│   │       ├── viewmodels/
│   │       │   └── onboarding_notifier.dart
│   │       └── states/
│   │           └── onboarding_state.dart
│   ├── exercise_library/
│   │   ├── data/
│   │   │   ├── models/exercise_entity.dart
│   │   │   ├── sources/exercise_seed_loader.dart
│   │   │   └── repositories/exercise_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── models/exercise.dart
│   │   │   └── repositories/exercise_repository.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── exercise_library_screen.dart
│   │       │   └── exercise_detail_screen.dart
│   │       └── viewmodels/
│   │           └── exercise_library_notifier.dart
│   ├── program_generation/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── program_entity.dart
│   │   │   │   ├── program_day_entity.dart
│   │   │   │   └── program_exercise_entity.dart
│   │   │   ├── sources/program_rules_loader.dart
│   │   │   └── repositories/
│   │   │       ├── program_repository_impl.dart
│   │   │       └── program_rules_repository.dart
│   │   ├── domain/
│   │   │   ├── models/
│   │   │   │   ├── program.dart
│   │   │   │   ├── program_day.dart
│   │   │   │   └── program_exercise.dart
│   │   │   ├── repositories/
│   │   │   │   └── program_repository.dart
│   │   │   └── usecases/
│   │   │       └── generate_program.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── program_screen.dart
│   │       │   └── workout_day_screen.dart
│   │       └── viewmodels/
│   │           └── program_notifier.dart
│   ├── workout/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── workout_session_entity.dart
│   │   │   │   └── set_log_entity.dart
│   │   │   └── repositories/
│   │   │       └── workout_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── models/
│   │   │   │   ├── workout_session.dart
│   │   │   │   └── set_log.dart
│   │   │   └── usecases/
│   │   │       ├── start_workout.dart
│   │   │       ├── complete_set.dart
│   │   │       └── complete_workout.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── active_workout_screen.dart
│   │       │   └── workout_summary_screen.dart
│   │       └── viewmodels/
│   │           └── workout_notifier.dart
│   └── progress/
│       ├── data/
│       │   ├── models/body_measurement_entity.dart
│       │   └── repositories/
│       │       └── progress_repository_impl.dart
│       ├── domain/
│       │   ├── models/body_measurement.dart
│       │   └── usecases/
│       │       ├── save_measurement.dart
│       │       └── get_measurements.dart
│       └── presentation/
│           ├── screens/
│           │   ├── progress_screen.dart
│           │   └── add_measurement_screen.dart
│           └── viewmodels/
│               └── progress_notifier.dart
├── shared/
│   └── widgets/
│       ├── app_scaffold.dart
│       └── loading_indicator.dart
├── app.dart
└── main.dart

assets/
├── exercises.json
└── program_rules.json
```

---

## Sprint 1: Altyapı (Proje Kurulumu, Tema, Navigation, Logger, Isar)

### Task 1: pubspec.yaml Güncelleme

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: pubspec.yaml güncelle**

```yaml
name: go_up
description: "OpenGo - Profesyonel Fitness Uygulamasi"
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ">=3.9.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_riverpod: ^2.5.1
  go_router: ^13.2.1
  isar: ^3.1.8
  isar_flutter_libs: ^3.1.8
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1
  shared_preferences: ^2.2.2
  logger: ^2.0.2
  intl: ^0.19.0
  path_provider: ^2.1.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.4.9
  freezed: ^2.4.5
  json_serializable: ^6.7.1
  isar_generator: ^3.1.8

flutter:
  uses-material-design: true
  assets:
    - assets/exercises.json
    - assets/program_rules.json
```

- [ ] **Step 2: flutter pub get calistir**

Run: `flutter pub get`
Expected: Basarili, dependencies indirildi

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml
```

### Task 2: Analysis Options

**Files:**
- Modify: `analysis_options.yaml`

- [ ] **Step 1: analysis_options.yaml guncelle**

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
  errors:
    invalid_annotation_target: ignore

linter:
  rules:
    prefer_single_quotes: true
    always_declare_return_types: true
    avoid_print: true
    prefer_const_constructors: true
```

- [ ] **Step 2: Commit**

```bash
git add analysis_options.yaml
```

### Task 3: Core Theme

**Files:**
- Create: `lib/core/theme/app_colors.dart`
- Create: `lib/core/theme/app_theme.dart`

- [ ] **Step 1: AppColors yaz**

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFF63A4FF);
  static const Color primaryDark = Color(0xFF004BA0);
  static const Color secondary = Color(0xFF388E3C);
  static const Color secondaryLight = Color(0xFF6ABF69);
  static const Color secondaryDark = Color(0xFF00600F);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF57C00);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF212121);
  static const Color onBackground = Color(0xFF212121);
}
```

- [ ] **Step 2: AppTheme yaz**

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/core/theme/
```

### Task 4: Logger

**Files:**
- Create: `lib/core/utils/logger.dart`

- [ ] **Step 1: Logger yaz**

```dart
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
  );

  static void debug(String message) {
    if (kDebugMode) _logger.d(message);
  }

  static void info(String message) => _logger.i(message);
  static void warning(String message) => _logger.w(message);
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/core/utils/logger.dart
```

### Task 5: GoRouter + main.dart

**Files:**
- Create: `lib/core/navigation/app_router.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1: Router yaz**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static GoRouter get router {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const PlaceholderScreen('Splash')),
        GoRoute(path: '/onboarding', builder: (context, state) => const PlaceholderScreen('Onboarding')),
        GoRoute(path: '/home', builder: (context, state) => const PlaceholderScreen('Home')),
        GoRoute(path: '/exercises', builder: (context, state) => const PlaceholderScreen('Exercises'), routes: [
          GoRoute(path: ':id', builder: (context, state) => PlaceholderScreen('Exercise: ${state.pathParameters['id']}')),
        ]),
        GoRoute(path: '/program', builder: (context, state) => const PlaceholderScreen('Program'), routes: [
          GoRoute(path: 'day/:id', builder: (context, state) => PlaceholderScreen('Day: ${state.pathParameters['id']}')),
        ]),
        GoRoute(path: '/workout', routes: [
          GoRoute(path: 'session/:id', builder: (context, state) => PlaceholderScreen('Workout: ${state.pathParameters['id']}')),
          GoRoute(path: 'summary/:id', builder: (context, state) => PlaceholderScreen('Summary: ${state.pathParameters['id']}')),
        ]),
        GoRoute(path: '/progress', builder: (context, state) => const PlaceholderScreen('Progress'), routes: [
          GoRoute(path: 'add', builder: (context, state) => const PlaceholderScreen('Add Measurement')),
        ]),
        GoRoute(path: '/settings', builder: (context, state) => const PlaceholderScreen('Settings')),
      ],
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text(title)));
}
```

- [ ] **Step 2: main.dart guncelle**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: OpenGoApp()));
}

class OpenGoApp extends StatelessWidget {
  const OpenGoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OpenGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
```

- [ ] **Step 3: Build test et**

Run: `flutter build apk --debug`
Expected: Build basarili

- [ ] **Step 4: Commit**

```bash
git add lib/main.dart lib/core/navigation/app_router.dart
```

### Task 6: Isar 8 Entity

**Files:**
- Create: `lib/features/onboarding/data/models/user_profile_entity.dart`
- Create: `lib/features/exercise_library/data/models/exercise_entity.dart`
- Create: `lib/features/program_generation/data/models/program_entity.dart`
- Create: `lib/features/program_generation/data/models/program_day_entity.dart`
- Create: `lib/features/program_generation/data/models/program_exercise_entity.dart`
- Create: `lib/features/workout/data/models/workout_session_entity.dart`
- Create: `lib/features/workout/data/models/set_log_entity.dart`
- Create: `lib/features/progress/data/models/body_measurement_entity.dart`
- Create: `lib/core/data/isar_database.dart`

- [ ] **Step 1: UserProfileEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'user_profile_entity.g.dart';

@Collection()
class UserProfileEntity {
  Id id = 1;
  late int age;
  late String gender;
  double? height;
  double? weight;
  late String activityLevel;
  late String experienceLevel;
  late String goal;
  late String location;
  late int daysPerWeek;
  late int sessionDuration;
  late List<String> painRegions;
  late DateTime createdAt;
}
```

- [ ] **Step 2: ExerciseEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'exercise_entity.g.dart';

@Collection()
class ExerciseEntity {
  @Index(unique: true)
  late String id;
  late String name;
  late String description;
  late List<String> instructions;
  late String category;
  late String movementPattern;
  late bool isCompound;
  late int priority;
  late List<String> primaryMuscles;
  late List<String> secondaryMuscles;
  late String equipment;
  late String difficulty;
  late List<String> contraindications;
  late List<String> replacementExercises;
  late String imageStart;
  late String imageMiddle;
  late String imageEnd;
}
```

- [ ] **Step 3: ProgramEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'program_entity.g.dart';

@Collection()
class ProgramEntity {
  Id id = Isar.autoIncrement;
  late String name;
  late int weeksDuration;
  late int daysPerWeek;
  late DateTime createdAt;
  late bool isActive;
}
```

- [ ] **Step 4: ProgramDayEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'program_day_entity.g.dart';

@Collection()
class ProgramDayEntity {
  Id id = Isar.autoIncrement;
  late int programId;
  late int dayNumber;
  late String focus;
  late bool isRestDay;
}
```

- [ ] **Step 5: ProgramExerciseEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'program_exercise_entity.g.dart';

@Collection()
class ProgramExerciseEntity {
  Id id = Isar.autoIncrement;
  late int dayId;
  late String exerciseId;
  late int order;
  late int sets;
  late String reps;
  late int restSeconds;
  String? notes;
}
```

- [ ] **Step 6: WorkoutSessionEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'workout_session_entity.g.dart';

@Collection()
class WorkoutSessionEntity {
  Id id = Isar.autoIncrement;
  late int programId;
  late int dayId;
  late DateTime startedAt;
  DateTime? completedAt;
  late bool isCompleted;
  late int durationSeconds;
  late int totalSetsCompleted;
}
```

- [ ] **Step 7: SetLogEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'set_log_entity.g.dart';

@Collection()
class SetLogEntity {
  Id id = Isar.autoIncrement;
  late int sessionId;
  late String exerciseId;
  late int setNumber;
  late int reps;
  double? weight;
  late bool completed;
  late DateTime completedAt;
}
```

- [ ] **Step 8: BodyMeasurementEntity yaz**

```dart
import 'package:isar/isar.dart';
part 'body_measurement_entity.g.dart';

@Collection()
class BodyMeasurementEntity {
  Id id = Isar.autoIncrement;
  late DateTime date;
  double? weight;
  double? waist;
  double? chest;
  double? arm;
  double? thigh;
  double? calf;
}
```

- [ ] **Step 9: IsarDatabase yaz**

```dart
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
  static Future<Isar> get instance async {
    if (_instance == null) {
      final dir = await getApplicationDocumentsDirectory();
      _instance = await Isar.open(
        [
          UserProfileEntitySchema,
          ExerciseEntitySchema,
          ProgramEntitySchema,
          ProgramDayEntitySchema,
          ProgramExerciseEntitySchema,
          WorkoutSessionEntitySchema,
          SetLogEntitySchema,
          BodyMeasurementEntitySchema,
        ],
        directory: dir.path,
      );
    }
    return _instance!;
  }
  static Future<void> close() async {
    await _instance?.close();
    _instance = null;
  }
}
```

- [ ] **Step 10: Code generation**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`
Expected: 8 adet `.g.dart` dosyasi olusmali

- [ ] **Step 11: Build test et**

Run: `flutter build apk --debug`
Expected: Build basarili

- [ ] **Step 12: Commit**

```bash
git add lib/features/*/data/models/ lib/core/data/isar_database.dart
```

---

## Sprint 2: Onboarding (5 Ekran, UserProfile, PainRegions, Test)

### Task 7: Domain Enum'lar

**Files:**
- Create: `lib/core/domain/enums.dart`

- [ ] **Step 1: Tum enum'lari yaz**

```dart
enum Gender { male, female }
enum ActivityLevel { sedentary, lightlyActive, moderatelyActive, veryActive }
enum ExperienceLevel { beginner, intermediate, advanced }
enum Goal { loseWeight, buildMuscle, gainStrength, generalHealth, mobility, pelvicHealth }
enum WorkoutLocation { home, gym }
enum ExerciseCategory { chest, back, legs, shoulders, arms, core, mobility, pelvicFloor }
enum EquipmentType { bodyweight, dumbbell, barbell, resistanceBand, machine, kettlebell }
enum MuscleGroup { chest, back, shoulders, biceps, triceps, forearms, quadriceps, hamstrings, glutes, calves, core, hipFlexors, pelvicFloor }
enum BodyPart { neck, shoulder, elbow, wrist, lowerBack, hip, knee, ankle }
enum DifficultyLevel { beginner, intermediate, advanced }
enum MovementPattern { push, pull, squat, hinge, lunge, carry, rotation, core, mobility }
enum SplitType { fullBody, upperLower, pushPullLegs, custom }
```

- [ ] **Step 2: Commit**

```bash
git add lib/core/domain/enums.dart
```

### Task 8: Domain Modeller (freezed)

**Files:**
- Create: `lib/features/onboarding/domain/models/user_profile.dart`
- Create: `lib/features/exercise_library/domain/models/exercise.dart`

- [ ] **Step 1: UserProfile freezed model yaz**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/enums.dart';
part 'user_profile.freezed.dart';

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required int age,
    required Gender gender,
    double? height,
    double? weight,
    required ActivityLevel activityLevel,
    required ExperienceLevel experienceLevel,
    required Goal goal,
    required WorkoutLocation location,
    required int daysPerWeek,
    required int sessionDuration,
    required List<BodyPart> painRegions,
  }) = _UserProfile;
}
```

- [ ] **Step 2: Exercise freezed model yaz**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/enums.dart';
part 'exercise.freezed.dart';

@freezed
class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    required String description,
    required List<String> instructions,
    required ExerciseCategory category,
    required MovementPattern movementPattern,
    required bool isCompound,
    required int priority,
    required List<MuscleGroup> primaryMuscles,
    required List<MuscleGroup> secondaryMuscles,
    required EquipmentType equipment,
    required DifficultyLevel difficulty,
    required List<BodyPart> contraindications,
    required List<String> replacementExercises,
    required ExerciseImages images,
  }) = _Exercise;
}

@freezed
class ExerciseImages with _$ExerciseImages {
  const factory ExerciseImages({
    required String startPositionUrl,
    required String midPositionUrl,
    required String endPositionUrl,
  }) = _ExerciseImages;
}
```

- [ ] **Step 3: freezed code generation**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`
Expected: `.freezed.dart` dosyalari olusmali

- [ ] **Step 4: Commit**

```bash
git add lib/features/onboarding/domain/models/ lib/features/exercise_library/domain/models/
```

### Task 9: UserProfile Repository

**Files:**
- Create: `lib/features/onboarding/domain/repositories/user_profile_repository.dart`
- Create: `lib/features/onboarding/data/repositories/user_profile_repository_impl.dart`

- [ ] **Step 1: Abstract interface yaz**

```dart
import '../models/user_profile.dart';

abstract class UserProfileRepository {
  Future<UserProfile?> getUserProfile();
  Future<void> saveUserProfile(UserProfile profile);
  Future<bool> hasCompletedOnboarding();
  Future<void> setOnboardingCompleted(bool completed);
}
```

- [ ] **Step 2: Implementation yaz**

```dart
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/data/isar_database.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../models/user_profile_entity.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  @override
  Future<UserProfile?> getUserProfile() async {
    final isar = await IsarDatabase.instance;
    final entity = await isar.userProfileEntitys.get(1);
    if (entity == null) return null;
    return _mapToDomain(entity);
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    final isar = await IsarDatabase.instance;
    final entity = _mapToEntity(profile);
    await isar.writeTxn(() async {
      await isar.userProfileEntitys.put(entity);
    });
  }

  @override
  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_completed') ?? false;
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', completed);
  }

  UserProfile _mapToDomain(UserProfileEntity e) {
    return UserProfile(
      age: e.age,
      gender: Gender.values.byName(e.gender),
      height: e.height,
      weight: e.weight,
      activityLevel: ActivityLevel.values.byName(e.activityLevel),
      experienceLevel: ExperienceLevel.values.byName(e.experienceLevel),
      goal: Goal.values.byName(e.goal),
      location: WorkoutLocation.values.byName(e.location),
      daysPerWeek: e.daysPerWeek,
      sessionDuration: e.sessionDuration,
      painRegions: e.painRegions.map((p) => BodyPart.values.byName(p)).toList(),
    );
  }

  UserProfileEntity _mapToEntity(UserProfile p) {
    return UserProfileEntity()
      ..id = 1
      ..age = p.age
      ..gender = p.gender.name
      ..height = p.height
      ..weight = p.weight
      ..activityLevel = p.activityLevel.name
      ..experienceLevel = p.experienceLevel.name
      ..goal = p.goal.name
      ..location = p.location.name
      ..daysPerWeek = p.daysPerWeek
      ..sessionDuration = p.sessionDuration
      ..painRegions = p.painRegions.map((p) => p.name).toList()
      ..createdAt = DateTime.now();
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/onboarding/domain/repositories/ lib/features/onboarding/data/repositories/
```

### Task 10: Onboarding State (freezed)

**Files:**
- Create: `lib/features/onboarding/presentation/states/onboarding_state.dart`

- [ ] **Step 1: State yaz**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/enums.dart';
part 'onboarding_state.freezed.dart';

@freezed
class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(0) int currentStep,
    @Default(false) bool isLoading,
    String? error,
    required OnboardingData data,
  }) = _OnboardingState;
}

class OnboardingData {
  int age = 25;
  Gender gender = Gender.male;
  double? height;
  double? weight;
  ActivityLevel activityLevel = ActivityLevel.sedentary;
  ExperienceLevel experienceLevel = ExperienceLevel.beginner;
  Goal goal = Goal.generalHealth;
  WorkoutLocation location = WorkoutLocation.home;
  int daysPerWeek = 3;
  int sessionDuration = 30;
  Map<BodyPart, bool> painRegions = {
    for (var part in BodyPart.values) part: false,
  };
}
```

- [ ] **Step 2: Code generation**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`

- [ ] **Step 3: Commit**

```bash
git add lib/features/onboarding/presentation/states/
```

### Task 11: Onboarding Notifier

**Files:**
- Create: `lib/features/onboarding/presentation/viewmodels/onboarding_notifier.dart`

- [ ] **Step 1: Notifier yaz**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/user_profile_repository_impl.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../states/onboarding_state.dart';

final onboardingNotifierProvider = StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier(
    repository: UserProfileRepositoryImpl(),
  );
});

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final UserProfileRepository _repository;
  final OnboardingData _data = OnboardingData();

  OnboardingNotifier({required UserProfileRepository repository})
      : _repository = repository,
        super(OnboardingState(data: OnboardingData()));

  void nextStep() {
    if (state.currentStep < 4) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  void updateAge(int age) => _data.age = age;
  void updateGender(dynamic gender) => _data.gender = gender;
  void updateHeight(double? height) => _data.height = height;
  void updateWeight(double? weight) => _data.weight = weight;
  void updateActivityLevel(dynamic level) => _data.activityLevel = level;
  void updateExperienceLevel(dynamic level) => _data.experienceLevel = level;
  void updateGoal(dynamic goal) => _data.goal = goal;
  void updateLocation(dynamic location) => _data.location = location;
  void updateDaysPerWeek(int days) => _data.daysPerWeek = days;
  void updateSessionDuration(int duration) => _data.sessionDuration = duration;
  void updatePainRegion(dynamic part, bool hasPain) => _data.painRegions[part] = hasPain;

  Future<void> completeOnboarding() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final profile = UserProfile(
        age: _data.age,
        gender: _data.gender,
        height: _data.height,
        weight: _data.weight,
        activityLevel: _data.activityLevel,
        experienceLevel: _data.experienceLevel,
        goal: _data.goal,
        location: _data.location,
        daysPerWeek: _data.daysPerWeek,
        sessionDuration: _data.sessionDuration,
        painRegions: _data.painRegions.entries.where((e) => e.value).map((e) => e.key).toList(),
      );
      await _repository.saveUserProfile(profile);
      await _repository.setOnboardingCompleted(true);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/onboarding/presentation/viewmodels/onboarding_notifier.dart
```

### Task 12: Onboarding Ekranlari

**Files:**
- Create: `lib/features/onboarding/presentation/screens/onboarding_screen.dart`
- Create: `lib/features/onboarding/presentation/screens/personal_info_screen.dart`
- Create: `lib/features/onboarding/presentation/screens/fitness_level_screen.dart`
- Create: `lib/features/onboarding/presentation/screens/workout_preferences_screen.dart`
- Create: `lib/features/onboarding/presentation/screens/goal_screen.dart`
- Create: `lib/features/onboarding/presentation/screens/body_pain_screen.dart`

- [ ] **Step 1: OnboardingScreen (PageView container) yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/onboarding_notifier.dart';
import 'personal_info_screen.dart';
import 'fitness_level_screen.dart';
import 'workout_preferences_screen.dart';
import 'goal_screen.dart';
import 'body_pain_screen.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    final screens = [
      const PersonalInfoScreen(),
      const FitnessLevelScreen(),
      const WorkoutPreferencesScreen(),
      const GoalScreen(),
      const BodyPainScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Adim ${state.currentStep + 1}/5'),
        leading: state.currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: notifier.previousStep,
              )
            : null,
      ),
      body: PageView(
        controller: PageController(initialPage: state.currentStep),
        physics: const NeverScrollableScrollPhysics(),
        children: screens,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: state.currentStep < 4
              ? notifier.nextStep
              : () async {
                  await notifier.completeOnboarding();
                  if (context.mounted) {
                    Navigator.of(context).pushReplacementNamed('/home');
                  }
                },
          child: Text(state.currentStep < 4 ? 'Devam' : 'Tamamla'),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: PersonalInfoScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class PersonalInfoScreen extends ConsumerWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(onboardingNotifierProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kisisel Bilgiler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Yas', border: OutlineInputBorder()),
            onChanged: (value) => notifier.updateAge(int.tryParse(value) ?? 25),
          ),
          const SizedBox(height: 16),
          const Text('Cinsiyet'),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Erkek'),
                  selected: true,
                  onSelected: (_) => notifier.updateGender(Gender.male),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Kadin'),
                  selected: false,
                  onSelected: (_) => notifier.updateGender(Gender.female),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Boy (cm) - Opsiyonel',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => notifier.updateHeight(double.tryParse(value)),
          ),
          const SizedBox(height: 16),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Kilo (kg) - Opsiyonel',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => notifier.updateWeight(double.tryParse(value)),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: FitnessLevelScreen, WorkoutPreferencesScreen, GoalScreen, BodyPainScreen yaz**

Her ekran benzer yapida: `ConsumerWidget`, `ref.read(notifier)`, form fields. BodyPainScreen'de `BodyPart` chip'leri.

- [ ] **Step 4: Commit**

```bash
git add lib/features/onboarding/presentation/screens/
```

### Task 13: Onboarding Testleri

**Files:**
- Create: `test/features/onboarding/onboarding_notifier_test.dart`

- [ ] **Step 1: Test yaz**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/onboarding/presentation/viewmodels/onboarding_notifier.dart';
import 'package:go_up/features/onboarding/presentation/states/onboarding_state.dart';

void main() {
  group('OnboardingNotifier', () {
    test('initial state has currentStep 0', () {
      final notifier = OnboardingNotifier(repository: FakeUserProfileRepository());
      expect(notifier.state.currentStep, 0);
    });

    test('nextStep increments currentStep', () {
      final notifier = OnboardingNotifier(repository: FakeUserProfileRepository());
      notifier.nextStep();
      expect(notifier.state.currentStep, 1);
    });

    test('previousStep decrements currentStep', () {
      final notifier = OnboardingNotifier(repository: FakeUserProfileRepository());
      notifier.nextStep();
      notifier.nextStep();
      notifier.previousStep();
      expect(notifier.state.currentStep, 1);
    });
  });
}

class FakeUserProfileRepository implements UserProfileRepository {
  @override
  Future<bool> hasCompletedOnboarding() async => false;
  @override
  Future<void> setOnboardingCompleted(bool completed) async {}
  @override
  Future<UserProfile?> getUserProfile() async => null;
  @override
  Future<void> saveUserProfile(UserProfile profile) async {}
}
```

- [ ] **Step 2: Test calistir**

Run: `flutter test test/features/onboarding/onboarding_notifier_test.dart`
Expected: PASS

- [ ] **Step 3: Commit**

```bash
git add test/features/onboarding/onboarding_notifier_test.dart
```

---

## Sprint 3: Egzersiz Kütüphanesi (Seed, Repository, Ekranlar)

### Task 14: Exercise Repository

**Files:**
- Create: `lib/features/exercise_library/domain/repositories/exercise_repository.dart`
- Create: `lib/features/exercise_library/data/repositories/exercise_repository_impl.dart`
- Create: `lib/features/exercise_library/data/sources/exercise_seed_loader.dart`

- [ ] **Step 1: Abstract interface yaz**

```dart
import '../models/exercise.dart';

abstract class ExerciseRepository {
  Future<List<Exercise>> getAllExercises();
  Future<Exercise?> getExerciseById(String id);
  Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category);
  Future<void> seedExercisesIfNeeded();
}
```

- [ ] **Step 2: Seed loader yaz**

```dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../models/exercise_entity.dart';

class ExerciseSeedLoader {
  static Future<void> loadIfNeeded() async {
    final isar = await IsarDatabase.instance;
    final count = await isar.exerciseEntitys.count();
    if (count > 0) return;

    final jsonString = await rootBundle.loadString('assets/exercises.json');
    final jsonList = jsonDecode(jsonString) as List<dynamic>;

    final entities = jsonList.map((json) {
      return ExerciseEntity()
        ..id = json['id'] as String
        ..name = json['name'] as String
        ..description = json['description'] as String
        ..instructions = (json['instructions'] as List<dynamic>).cast<String>()
        ..category = json['category'] as String
        ..movementPattern = json['movementPattern'] as String
        ..isCompound = json['isCompound'] as bool
        ..priority = json['priority'] as int
        ..primaryMuscles = (json['primaryMuscles'] as List<dynamic>).cast<String>()
        ..secondaryMuscles = (json['secondaryMuscles'] as List<dynamic>).cast<String>()
        ..equipment = json['equipment'] as String
        ..difficulty = json['difficulty'] as String
        ..contraindications = (json['contraindications'] as List<dynamic>).cast<String>()
        ..replacementExercises = (json['replacementExercises'] as List<dynamic>).cast<String>()
        ..imageStart = json['images']['startPositionUrl'] as String
        ..imageMiddle = json['images']['midPositionUrl'] as String
        ..imageEnd = json['images']['endPositionUrl'] as String;
    }).toList();

    await isar.writeTxn(() async {
      await isar.exerciseEntitys.putAll(entities);
    });
  }
}
```

- [ ] **Step 3: Implementation yaz**

```dart
import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../models/exercise_entity.dart';
import 'exercise_seed_loader.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  @override
  Future<List<Exercise>> getAllExercises() async {
    await ExerciseSeedLoader.loadIfNeeded();
    final isar = await IsarDatabase.instance;
    final entities = await isar.exerciseEntitys.where().findAll();
    return entities.map(_mapToDomain).toList();
  }

  @override
  Future<Exercise?> getExerciseById(String id) async {
    await ExerciseSeedLoader.loadIfNeeded();
    final isar = await IsarDatabase.instance;
    final entity = await isar.exerciseEntitys.where().idEqualTo(id).findFirst();
    return entity != null ? _mapToDomain(entity) : null;
  }

  @override
  Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category) async {
    await ExerciseSeedLoader.loadIfNeeded();
    final isar = await IsarDatabase.instance;
    final entities = await isar.exerciseEntitys.where().categoryEqualTo(category.name).findAll();
    return entities.map(_mapToDomain).toList();
  }

  @override
  Future<void> seedExercisesIfNeeded() => ExerciseSeedLoader.loadIfNeeded();

  Exercise _mapToDomain(ExerciseEntity e) {
    return Exercise(
      id: e.id,
      name: e.name,
      description: e.description,
      instructions: e.instructions,
      category: ExerciseCategory.values.byName(e.category),
      movementPattern: MovementPattern.values.byName(e.movementPattern),
      isCompound: e.isCompound,
      priority: e.priority,
      primaryMuscles: e.primaryMuscles.map((m) => MuscleGroup.values.byName(m)).toList(),
      secondaryMuscles: e.secondaryMuscles.map((m) => MuscleGroup.values.byName(m)).toList(),
      equipment: EquipmentType.values.byName(e.equipment),
      difficulty: DifficultyLevel.values.byName(e.difficulty),
      contraindications: e.contraindications.map((c) => BodyPart.values.byName(c)).toList(),
      replacementExercises: e.replacementExercises,
      images: ExerciseImages(
        startPositionUrl: e.imageStart,
        midPositionUrl: e.imageMiddle,
        endPositionUrl: e.imageEnd,
      ),
    );
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add lib/features/exercise_library/data/repositories/ lib/features/exercise_library/data/sources/ lib/features/exercise_library/domain/repositories/
```

### Task 15: Exercise Library Ekranlari

**Files:**
- Create: `lib/features/exercise_library/presentation/screens/exercise_library_screen.dart`
- Create: `lib/features/exercise_library/presentation/screens/exercise_detail_screen.dart`
- Create: `lib/features/exercise_library/presentation/viewmodels/exercise_library_notifier.dart`

- [ ] **Step 1: Notifier yaz**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/exercise_repository_impl.dart';
import '../../domain/models/exercise.dart';

final exerciseLibraryProvider = FutureProvider<List<Exercise>>((ref) async {
  final repo = ExerciseRepositoryImpl();
  return await repo.getAllExercises();
});

final exerciseDetailProvider = FutureProvider.family<Exercise?, String>((ref, id) async {
  final repo = ExerciseRepositoryImpl();
  return await repo.getExerciseById(id);
});
```

- [ ] **Step 2: ExerciseLibraryScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/exercise_library_notifier.dart';

class ExerciseLibraryScreen extends ConsumerWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercisesAsync = ref.watch(exerciseLibraryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz Kutuphanesi')),
      body: exercisesAsync.when(
        data: (exercises) => ListView.builder(
          itemCount: exercises.length,
          itemBuilder: (context, index) {
            final ex = exercises[index];
            return ListTile(
              title: Text(ex.name),
              subtitle: Text('${ex.category.name} | ${ex.difficulty.name} | ${ex.equipment.name}'),
              trailing: ex.isCompound ? const Chip(label: Text('Compound')) : null,
              onTap: () => context.push('/exercises/${ex.id}'),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Hata: $err')),
      ),
    );
  }
}
```

- [ ] **Step 3: ExerciseDetailScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/exercise_library_notifier.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  final String exerciseId;
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exerciseAsync = ref.watch(exerciseDetailProvider(exerciseId));

    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz Detay')),
      body: exerciseAsync.when(
        data: (ex) {
          if (ex == null) return const Center(child: Text('Egzersiz bulunamadi'));
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ex.name, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(ex.description),
                const SizedBox(height: 16),
                Text('Talimatlar:', style: Theme.of(context).textTheme.titleMedium),
                ...ex.instructions.asMap().entries.map((e) =>
                  Text('${e.key + 1}. ${e.value}'),
                ),
                const SizedBox(height: 16),
                Text('Kategori: ${ex.category.name}'),
                Text('Movement: ${ex.movementPattern.name}'),
                Text('Zorluk: ${ex.difficulty.name}'),
                Text('Ekipman: ${ex.equipment.name}'),
                Text('Compound: ${ex.isCompound ? 'Evet' : 'Hayir'}'),
                Text('Oncelik: ${ex.priority}'),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Hata: $err')),
      ),
    );
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add lib/features/exercise_library/presentation/
```

---

## Sprint 4: Program Motoru (JSON Rules, Generator, Test)

### Task 16: Program Rules Loader

**Files:**
- Create: `lib/features/program_generation/data/sources/program_rules_loader.dart`
- Create: `lib/features/program_generation/domain/models/program_rules.dart`

- [ ] **Step 1: ProgramRules model yaz**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
part 'program_rules.freezed.dart';
part 'program_rules.g.dart';

@freezed
class ProgramRules with _$ProgramRules {
  const factory ProgramRules({
    required Map<String, ExperienceConfig> experienceRules,
    required Map<String, GoalConfig> goalRules,
    required Map<String, LocationConfig> locationRules,
    required Map<String, DurationConfig> durationRules,
    required SafetyConfig safetyRules,
    required Map<String, List<String>> splitTemplates,
  }) = _ProgramRules;

  factory ProgramRules.fromJson(Map<String, dynamic> json) =>
      _$ProgramRulesFromJson(json);
}

@freezed
class ExperienceConfig with _$ExperienceConfig {
  const factory ExperienceConfig({
    required int maxDaysPerWeek,
    required List<int> setsRange,
    required String repsRange,
    required int restSeconds,
    required String splitType,
  }) = _ExperienceConfig;

  factory ExperienceConfig.fromJson(Map<String, dynamic> json) =>
      _$ExperienceConfigFromJson(json);
}

@freezed
class GoalConfig with _$GoalConfig {
  const factory GoalConfig({
    required String repRange,
    required int restSeconds,
    required bool includeCardio,
  }) = _GoalConfig;

  factory GoalConfig.fromJson(Map<String, dynamic> json) =>
      _$GoalConfigFromJson(json);
}

@freezed
class LocationConfig with _$LocationConfig {
  const factory LocationConfig({
    required List<String> allowedEquipment,
  }) = _LocationConfig;

  factory LocationConfig.fromJson(Map<String, dynamic> json) =>
      _$LocationConfigFromJson(json);
}

@freezed
class DurationConfig with _$DurationConfig {
  const factory DurationConfig({
    required int maxExercises,
    required int maxSetsPerExercise,
  }) = _DurationConfig;

  factory DurationConfig.fromJson(Map<String, dynamic> json) =>
      _$DurationConfigFromJson(json);
}

@freezed
class SafetyConfig with _$SafetyConfig {
  const factory SafetyConfig({
    required Map<String, List<String>> painContraindications,
  }) = _SafetyConfig;

  factory SafetyConfig.fromJson(Map<String, dynamic> json) =>
      _$SafetyConfigFromJson(json);
}
```

- [ ] **Step 2: Loader yaz**

```dart
import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/models/program_rules.dart';

class ProgramRulesLoader {
  static ProgramRules? _cached;

  static Future<ProgramRules> load() async {
    if (_cached != null) return _cached!;
    final jsonString = await rootBundle.loadString('assets/program_rules.json');
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    _cached = ProgramRules.fromJson(json);
    return _cached!;
  }
}
```

- [ ] **Step 3: Code generation**

Run: `flutter pub run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/data/sources/ lib/features/program_generation/domain/models/program_rules.dart
```

### Task 17: Program Generation Use Case

**Files:**
- Create: `lib/features/program_generation/domain/usecases/generate_program.dart`

- [ ] **Step 1: GenerateProgramUseCase yaz**

```dart
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../models/program.dart';
import '../models/program_day.dart';
import '../models/program_exercise.dart';
import '../models/program_rules.dart';
import '../../data/sources/program_rules_loader.dart';

class GenerateProgramUseCase {
  final ExerciseRepository _exerciseRepository;

  GenerateProgramUseCase({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  Future<Program> call(UserProfile profile) async {
    final rules = await ProgramRulesLoader.load();
    final experienceRule = rules.experienceRules[profile.experienceLevel.name.toUpperCase()]!;
    final goalRule = rules.goalRules[profile.goal.name.toUpperCase()]!;
    final locationRule = rules.locationRules[profile.location.name.toUpperCase()]!;
    final durationRule = rules.durationRules[profile.sessionDuration.toString()]!;

    // 1. Egzersizleri filtrele
    final allExercises = await _exerciseRepository.getAllExercises();
    final filtered = allExercises.where((ex) {
      // Equipment filter
      if (!locationRule.allowedEquipment.contains(ex.equipment.name.toUpperCase())) return false;
      // Pain filter
      for (var pain in profile.painRegions) {
        final contras = rules.safetyRules.painContraindications[pain.name.toUpperCase()] ?? [];
        if (contras.contains(ex.id)) return false;
      }
      // Difficulty filter
      if (ex.difficulty.index > profile.experienceLevel.index) return false;
      return true;
    }).toList();

    // 2. Split template sec
    final splitTemplate = rules.splitTemplates[experienceRule.splitType] ?? ['FULL_BODY'];

    // 3. Gunleri olustur
    final days = <ProgramDay>[];
    var dayNumber = 1;
    for (var focus in splitTemplate) {
      if (focus == 'REST') {
        days.add(ProgramDay(
          id: 0, programId: 0, dayNumber: dayNumber++, focus: 'Dinlenme', isRestDay: true, exercises: [],
        ));
        continue;
      }

      // 4. Egzersizleri dağıt (movement pattern + compound öncelik)
      final dayExercises = _selectExercisesForDay(
        focus: focus,
        exercises: filtered,
        maxExercises: durationRule.maxExercises,
        goalRule: goalRule,
        experienceRule: experienceRule,
      );

      days.add(ProgramDay(
        id: 0, programId: 0, dayNumber: dayNumber++, focus: focus, isRestDay: false, exercises: dayExercises,
      ));
    }

    return Program(
      id: 0,
      name: '${profile.goal.name} Programi',
      weeksDuration: 4,
      daysPerWeek: profile.daysPerWeek,
      days: days,
      createdAt: DateTime.now(),
      isActive: true,
    );
  }

  List<ProgramExercise> _selectExercisesForDay({
    required String focus,
    required List<Exercise> exercises,
    required int maxExercises,
    required GoalConfig goalRule,
    required ExperienceConfig experienceRule,
  }) {
    // Movement pattern dengesi + compound öncelik
    var candidates = exercises.where((ex) {
      if (focus == 'FULL_BODY') return true;
      if (focus == 'UPPER') return ['PUSH', 'PULL', 'CORE'].contains(ex.movementPattern.name.toUpperCase());
      if (focus == 'LOWER') return ['SQUAT', 'HINGE', 'LUNGE'].contains(ex.movementPattern.name.toUpperCase());
      if (focus == 'PUSH') return ex.movementPattern == MovementPattern.push;
      if (focus == 'PULL') return ex.movementPattern == MovementPattern.pull;
      if (focus == 'LEGS') return ['SQUAT', 'HINGE', 'LUNGE'].contains(ex.movementPattern.name.toUpperCase());
      return true;
    }).toList();

    // Compound öncelik + priority sıralama
    candidates.sort((a, b) {
      if (a.isCompound && !b.isCompound) return -1;
      if (!a.isCompound && b.isCompound) return 1;
      return a.priority.compareTo(b.priority);
    });

    final selected = candidates.take(maxExercises).toList();
    final sets = experienceRule.setsRange[0];

    return selected.asMap().entries.map((entry) => ProgramExercise(
      id: 0,
      dayId: 0,
      exercise: entry.value,
      order: entry.key,
      sets: sets,
      reps: goalRule.repRange,
      restSeconds: goalRule.restSeconds,
    )).toList();
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/usecases/generate_program.dart
```

### Task 18: Program Repository

**Files:**
- Create: `lib/features/program_generation/domain/repositories/program_repository.dart`
- Create: `lib/features/program_generation/data/repositories/program_repository_impl.dart`

- [ ] **Step 1: Abstract interface yaz**

```dart
import '../models/program.dart';

abstract class ProgramRepository {
  Future<Program?> getActiveProgram();
  Future<void> saveProgram(Program program);
  Future<void> deleteProgram(int id);
}
```

- [ ] **Step 2: Implementation yaz**

```dart
import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../domain/models/program.dart';
import '../../domain/models/program_day.dart';
import '../../domain/models/program_exercise.dart';
import '../../domain/repositories/program_repository.dart';
import '../models/program_entity.dart';
import '../models/program_day_entity.dart';
import '../models/program_exercise_entity.dart';

class ProgramRepositoryImpl implements ProgramRepository {
  @override
  Future<Program?> getActiveProgram() async {
    final isar = await IsarDatabase.instance;
    final entity = await isar.programEntitys.where().isActiveEqualTo(true).findFirst();
    if (entity == null) return null;
    return _mapToDomain(entity);
  }

  @override
  Future<void> saveProgram(Program program) async {
    final isar = await IsarDatabase.instance;
    await isar.writeTxn(() async {
      // Eski programi pasif yap
      final active = await isar.programEntitys.where().isActiveEqualTo(true).findFirst();
      if (active != null) {
        active.isActive = false;
        await isar.programEntitys.put(active);
      }

      // Yeni program
      final programEntity = ProgramEntity()
        ..id = Isar.autoIncrement
        ..name = program.name
        ..weeksDuration = program.weeksDuration
        ..daysPerWeek = program.daysPerWeek
        ..createdAt = program.createdAt
        ..isActive = true;
      final programId = await isar.programEntitys.put(programEntity);

      // Gunler
      for (final day in program.days) {
        final dayEntity = ProgramDayEntity()
          ..id = Isar.autoIncrement
          ..programId = programId
          ..dayNumber = day.dayNumber
          ..focus = day.focus
          ..isRestDay = day.isRestDay;
        final dayId = await isar.programDayEntitys.put(dayEntity);

        // Egzersizler
        for (final ex in day.exercises) {
          final exEntity = ProgramExerciseEntity()
            ..id = Isar.autoIncrement
            ..dayId = dayId
            ..exerciseId = ex.exercise.id
            ..order = ex.order
            ..sets = ex.sets
            ..reps = ex.reps
            ..restSeconds = ex.restSeconds;
          await isar.programExerciseEntitys.put(exEntity);
        }
      }
    });
  }

  @override
  Future<void> deleteProgram(int id) async {
    final isar = await IsarDatabase.instance;
    await isar.writeTxn(() async {
      await isar.programEntitys.delete(id);
    });
  }

  Future<Program> _mapToDomain(ProgramEntity e) async {
    final isar = await IsarDatabase.instance;
    final dayEntities = await isar.programDayEntitys.where().programIdEqualTo(e.id).findAll();
    final days = await Future.wait(dayEntities.map((d) async {
      final exEntities = await isar.programExerciseEntitys.where().dayIdEqualTo(d.id).findAll();
      // Exercise mapping burada yapilacak (ExerciseRepository'den getExerciseById ile)
      return ProgramDay(
        id: d.id, programId: d.programId, dayNumber: d.dayNumber,
        focus: d.focus, isRestDay: d.isRestDay, exercises: [],
      );
    }));
    return Program(
      id: e.id, name: e.name, weeksDuration: e.weeksDuration,
      daysPerWeek: e.daysPerWeek, days: days, createdAt: e.createdAt, isActive: e.isActive,
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/program_generation/domain/repositories/ lib/features/program_generation/data/repositories/
```

### Task 19: Program Ekranlari

**Files:**
- Create: `lib/features/program_generation/presentation/screens/program_screen.dart`
- Create: `lib/features/program_generation/presentation/screens/workout_day_screen.dart`
- Create: `lib/features/program_generation/presentation/viewmodels/program_notifier.dart`

- [ ] **Step 1: Notifier yaz**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';
import '../../data/repositories/program_repository_impl.dart';
import '../../domain/models/program.dart';
import '../../domain/usecases/generate_program.dart';

final programProvider = FutureProvider<Program?>((ref) async {
  final repo = ProgramRepositoryImpl();
  return await repo.getActiveProgram();
});

final programNotifierProvider = StateNotifierProvider<ProgramNotifier, AsyncValue<void>>((ref) {
  return ProgramNotifier();
});

class ProgramNotifier extends StateNotifier<AsyncValue<void>> {
  ProgramNotifier() : super(const AsyncValue.data(null));

  Future<void> generateProgram() async {
    state = const AsyncValue.loading();
    try {
      final userRepo = UserProfileRepositoryImpl();
      final profile = await userRepo.getUserProfile();
      if (profile == null) throw Exception('Profil bulunamadi');

      final exerciseRepo = ExerciseRepositoryImpl();
      final useCase = GenerateProgramUseCase(exerciseRepository: exerciseRepo);
      final program = await useCase(profile);

      final programRepo = ProgramRepositoryImpl();
      await programRepo.saveProgram(program);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
```

- [ ] **Step 2: ProgramScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/program_notifier.dart';

class ProgramScreen extends ConsumerWidget {
  const ProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programAsync = ref.watch(programProvider);
    final notifier = ref.read(programNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Programim')),
      body: programAsync.when(
        data: (program) {
          if (program == null) {
            return Center(
              child: ElevatedButton(
                onPressed: notifier.generateProgram,
                child: const Text('Program Olustur'),
              ),
            );
          }
          return ListView.builder(
            itemCount: program.days.length,
            itemBuilder: (context, index) {
              final day = program.days[index];
              return ListTile(
                title: Text('Gun ${day.dayNumber}: ${day.focus}'),
                subtitle: day.isRestDay
                    ? const Text('Dinlenme Gunu')
                    : Text('${day.exercises.length} egzersiz'),
                trailing: day.isRestDay ? null : const Icon(Icons.chevron_right),
                onTap: day.isRestDay ? null : () => context.push('/program/day/${day.id}'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Hata: $err')),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/program_generation/presentation/
```

### Task 20: Program Generation Testleri

**Files:**
- Create: `test/features/program_generation/generate_program_test.dart`

- [ ] **Step 1: Test yaz**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/usecases/generate_program.dart';

void main() {
  group('GenerateProgramUseCase', () {
    test('generates program for beginner', () async {
      final useCase = GenerateProgramUseCase(
        exerciseRepository: FakeExerciseRepository(),
      );
      final profile = UserProfile(
        age: 25, gender: Gender.male, height: 175, weight: 70,
        activityLevel: ActivityLevel.sedentary,
        experienceLevel: ExperienceLevel.beginner,
        goal: Goal.buildMuscle,
        location: WorkoutLocation.home,
        daysPerWeek: 3, sessionDuration: 30,
        painRegions: [],
      );
      final program = await useCase(profile);
      expect(program.days.isNotEmpty, true);
      expect(program.daysPerWeek, 3);
    });
  });
}

class FakeExerciseRepository implements ExerciseRepository {
  @override
  Future<List<Exercise>> getAllExercises() async => [
    Exercise(
      id: 'ex_001', name: 'Push Up', description: 'Serbest bastirma',
      instructions: ['Baslangic', 'Inis', 'Cikis'], category: ExerciseCategory.chest,
      movementPattern: MovementPattern.push, isCompound: true, priority: 1,
      primaryMuscles: [MuscleGroup.chest], secondaryMuscles: [MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      contraindications: [], replacementExercises: [],
      images: ExerciseImages(startPositionUrl: '', midPositionUrl: '', endPositionUrl: ''),
    ),
  ];
  @override Future<Exercise?> getExerciseById(String id) async => null;
  @override Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category) async => [];
  @override Future<void> seedExercisesIfNeeded() async {}
}
```

- [ ] **Step 2: Test calistir**

Run: `flutter test test/features/program_generation/generate_program_test.dart`
Expected: PASS

- [ ] **Step 3: Commit**

```bash
git add test/features/program_generation/generate_program_test.dart
```

---

## Sprint 5: Workout (Session, SetLog, Timer, Test)

### Task 21: Workout Repository

**Files:**
- Create: `lib/features/workout/domain/repositories/workout_repository.dart`
- Create: `lib/features/workout/data/repositories/workout_repository_impl.dart`

- [ ] **Step 1: Abstract interface yaz**

```dart
import '../models/workout_session.dart';
import '../models/set_log.dart';

abstract class WorkoutRepository {
  Future<WorkoutSession> startWorkout(int programId, int dayId);
  Future<void> completeSet(SetLog setLog);
  Future<void> completeWorkout(int sessionId);
  Future<WorkoutSession?> getWorkoutSession(int sessionId);
}
```

- [ ] **Step 2: Implementation yaz**

```dart
import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../domain/models/workout_session.dart';
import '../../domain/models/set_log.dart';
import '../../domain/repositories/workout_repository.dart';
import '../models/workout_session_entity.dart';
import '../models/set_log_entity.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  @override
  Future<WorkoutSession> startWorkout(int programId, int dayId) async {
    final isar = await IsarDatabase.instance;
    final entity = WorkoutSessionEntity()
      ..id = Isar.autoIncrement
      ..programId = programId
      ..dayId = dayId
      ..startedAt = DateTime.now()
      ..isCompleted = false
      ..durationSeconds = 0
      ..totalSetsCompleted = 0;
    final id = await isar.writeTxn(() => isar.workoutSessionEntitys.put(entity));
    entity.id = id;
    return _mapSessionToDomain(entity);
  }

  @override
  Future<void> completeSet(SetLog setLog) async {
    final isar = await IsarDatabase.instance;
    final entity = SetLogEntity()
      ..id = Isar.autoIncrement
      ..sessionId = setLog.sessionId
      ..exerciseId = setLog.exerciseId
      ..setNumber = setLog.setNumber
      ..reps = setLog.reps
      ..weight = setLog.weight
      ..completed = setLog.completed
      ..completedAt = setLog.completedAt;
    await isar.writeTxn(() => isar.setLogEntitys.put(entity));
  }

  @override
  Future<void> completeWorkout(int sessionId) async {
    final isar = await IsarDatabase.instance;
    final session = await isar.workoutSessionEntitys.get(sessionId);
    if (session == null) return;
    final completedSets = await isar.setLogEntitys.where().sessionIdEqualTo(sessionId).findAll();
    await isar.writeTxn(() async {
      session.isCompleted = true;
      session.completedAt = DateTime.now();
      session.durationSeconds = DateTime.now().difference(session.startedAt).inSeconds;
      session.totalSetsCompleted = completedSets.where((s) => s.completed).length;
      await isar.workoutSessionEntitys.put(session);
    });
  }

  @override
  Future<WorkoutSession?> getWorkoutSession(int sessionId) async {
    final isar = await IsarDatabase.instance;
    final entity = await isar.workoutSessionEntitys.get(sessionId);
    return entity != null ? _mapSessionToDomain(entity) : null;
  }

  WorkoutSession _mapSessionToDomain(WorkoutSessionEntity e) {
    return WorkoutSession(
      id: e.id, programId: e.programId, dayId: e.dayId,
      startedAt: e.startedAt, completedAt: e.completedAt,
      isCompleted: e.isCompleted, durationSeconds: e.durationSeconds,
      totalSetsCompleted: e.totalSetsCompleted, setLogs: [],
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/workout/domain/repositories/ lib/features/workout/data/repositories/
```

### Task 22: Workout Notifier

**Files:**
- Create: `lib/features/workout/presentation/viewmodels/workout_notifier.dart`

- [ ] **Step 1: Notifier yaz**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../../domain/models/set_log.dart';
import '../../domain/models/workout_session.dart';

final workoutSessionProvider = FutureProvider.family<WorkoutSession?, int>((ref, sessionId) async {
  final repo = WorkoutRepositoryImpl();
  return await repo.getWorkoutSession(sessionId);
});

final workoutNotifierProvider = StateNotifierProvider<WorkoutNotifier, AsyncValue<void>>((ref) {
  return WorkoutNotifier();
});

class WorkoutNotifier extends StateNotifier<AsyncValue<void>> {
  WorkoutNotifier() : super(const AsyncValue.data(null));

  Future<WorkoutSession> startWorkout(int programId, int dayId) async {
    state = const AsyncValue.loading();
    try {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(programId, dayId);
      state = const AsyncValue.data(null);
      return session;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> completeSet(int sessionId, String exerciseId, int setNumber, int reps, double? weight) async {
    final repo = WorkoutRepositoryImpl();
    await repo.completeSet(SetLog(
      id: 0, sessionId: sessionId, exerciseId: exerciseId,
      setNumber: setNumber, reps: reps, weight: weight,
      completed: true, completedAt: DateTime.now(),
    ));
  }

  Future<void> completeWorkout(int sessionId) async {
    state = const AsyncValue.loading();
    try {
      final repo = WorkoutRepositoryImpl();
      await repo.completeWorkout(sessionId);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/workout/presentation/viewmodels/workout_notifier.dart
```

### Task 23: Workout Ekranlari

**Files:**
- Create: `lib/features/workout/presentation/screens/active_workout_screen.dart`
- Create: `lib/features/workout/presentation/screens/workout_summary_screen.dart`

- [ ] **Step 1: ActiveWorkoutScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/workout_session.dart';
import '../viewmodels/workout_notifier.dart';

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const ActiveWorkoutScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  int _currentExerciseIndex = 0;
  int _currentSet = 1;
  int _reps = 0;
  double? _weight;

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(workoutSessionProvider(widget.sessionId));

    return Scaffold(
      appBar: AppBar(title: const Text('Aktif Antrenman')),
      body: sessionAsync.when(
        data: (session) {
          if (session == null) return const Center(child: Text('Session bulunamadi'));
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text('Set $_currentSet', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tekrar', border: OutlineInputBorder()),
                  onChanged: (v) => setState(() => _reps = int.tryParse(v) ?? 0),
                ),
                const SizedBox(height: 8),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Kilo (kg) - Opsiyonel', border: OutlineInputBorder()),
                  onChanged: (v) => setState(() => _weight = double.tryParse(v)),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    final notifier = ref.read(workoutNotifierProvider.notifier);
                    await notifier.completeSet(
                      widget.sessionId, 'ex_001', _currentSet, _reps, _weight,
                    );
                    setState(() => _currentSet++);
                  },
                  child: const Text('Seti Tamamla'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final notifier = ref.read(workoutNotifierProvider.notifier);
                    await notifier.completeWorkout(widget.sessionId);
                    if (context.mounted) {
                      context.go('/workout/summary/${widget.sessionId}');
                    }
                  },
                  child: const Text('Antrenmani Bitir'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Hata: $err')),
      ),
    );
  }
}
```

- [ ] **Step 2: WorkoutSummaryScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/workout_notifier.dart';

class WorkoutSummaryScreen extends ConsumerWidget {
  final int sessionId;
  const WorkoutSummaryScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(workoutSessionProvider(sessionId));

    return Scaffold(
      appBar: AppBar(title: const Text('Antrenman Ozeti')),
      body: sessionAsync.when(
        data: (session) {
          if (session == null) return const Center(child: Text('Session bulunamadi'));
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Toplam Set: ${session.totalSetsCompleted}', style: Theme.of(context).textTheme.headlineSmall),
                Text('Sure: ${session.durationSeconds ~/ 60} dk ${session.durationSeconds % 60} sn'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Ana Sayfaya Don'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Hata: $err')),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/workout/presentation/screens/
```

### Task 24: Workout Flow Testleri

**Files:**
- Create: `test/features/workout/workout_flow_test.dart`

- [ ] **Step 1: Test yaz**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/data/repositories/workout_repository_impl.dart';

void main() {
  group('WorkoutRepository', () {
    test('starts workout and creates session', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      expect(session.programId, 1);
      expect(session.dayId, 1);
      expect(session.isCompleted, false);
    });

    test('completes workout', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      await repo.completeWorkout(session.id);
      final completed = await repo.getWorkoutSession(session.id);
      expect(completed?.isCompleted, true);
      expect(completed?.durationSeconds, greaterThan(0));
    });
  });
}
```

- [ ] **Step 2: Test calistir**

Run: `flutter test test/features/workout/workout_flow_test.dart`
Expected: PASS

- [ ] **Step 3: Commit**

```bash
git add test/features/workout/workout_flow_test.dart
```

---

## Sprint 6: Progress (Measurement, Ekranlar, UX)

### Task 25: Progress Repository

**Files:**
- Create: `lib/features/progress/domain/repositories/progress_repository.dart`
- Create: `lib/features/progress/data/repositories/progress_repository_impl.dart`

- [ ] **Step 1: Abstract interface yaz**

```dart
import '../models/body_measurement.dart';

abstract class ProgressRepository {
  Future<List<BodyMeasurement>> getAllMeasurements();
  Future<BodyMeasurement?> getLatestMeasurement();
  Future<void> saveMeasurement(BodyMeasurement measurement);
}
```

- [ ] **Step 2: Implementation yaz**

```dart
import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../domain/models/body_measurement.dart';
import '../../domain/repositories/progress_repository.dart';
import '../models/body_measurement_entity.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  @override
  Future<List<BodyMeasurement>> getAllMeasurements() async {
    final isar = await IsarDatabase.instance;
    final entities = await isar.bodyMeasurementEntitys.where().sortByDateDesc().findAll();
    return entities.map(_mapToDomain).toList();
  }

  @override
  Future<BodyMeasurement?> getLatestMeasurement() async {
    final isar = await IsarDatabase.instance;
    final entity = await isar.bodyMeasurementEntitys.where().sortByDateDesc().findFirst();
    return entity != null ? _mapToDomain(entity) : null;
  }

  @override
  Future<void> saveMeasurement(BodyMeasurement measurement) async {
    final isar = await IsarDatabase.instance;
    final entity = BodyMeasurementEntity()
      ..id = measurement.id == 0 ? Isar.autoIncrement : measurement.id
      ..date = measurement.date
      ..weight = measurement.weight
      ..waist = measurement.waist
      ..chest = measurement.chest
      ..arm = measurement.arm
      ..thigh = measurement.thigh
      ..calf = measurement.calf;
    await isar.writeTxn(() => isar.bodyMeasurementEntitys.put(entity));
  }

  BodyMeasurement _mapToDomain(BodyMeasurementEntity e) {
    return BodyMeasurement(
      id: e.id, date: e.date, weight: e.weight,
      waist: e.waist, chest: e.chest, arm: e.arm,
      thigh: e.thigh, calf: e.calf,
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/progress/domain/repositories/ lib/features/progress/data/repositories/
```

### Task 26: Progress Ekranlari

**Files:**
- Create: `lib/features/progress/presentation/screens/progress_screen.dart`
- Create: `lib/features/progress/presentation/screens/add_measurement_screen.dart`
- Create: `lib/features/progress/presentation/viewmodels/progress_notifier.dart`

- [ ] **Step 1: Notifier yaz**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../domain/models/body_measurement.dart';

final measurementsProvider = FutureProvider<List<BodyMeasurement>>((ref) async {
  final repo = ProgressRepositoryImpl();
  return await repo.getAllMeasurements();
});

final progressNotifierProvider = StateNotifierProvider<ProgressNotifier, AsyncValue<void>>((ref) {
  return ProgressNotifier();
});

class ProgressNotifier extends StateNotifier<AsyncValue<void>> {
  ProgressNotifier() : super(const AsyncValue.data(null));

  Future<void> saveMeasurement(BodyMeasurement measurement) async {
    state = const AsyncValue.loading();
    try {
      final repo = ProgressRepositoryImpl();
      await repo.saveMeasurement(measurement);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
```

- [ ] **Step 2: ProgressScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/progress_notifier.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measurementsAsync = ref.watch(measurementsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ilerleme')),
      body: measurementsAsync.when(
        data: (measurements) {
          if (measurements.isEmpty) {
            return const Center(child: Text('Heniz olcum kaydedilmedi'));
          }
          return ListView.builder(
            itemCount: measurements.length,
            itemBuilder: (context, index) {
              final m = measurements[index];
              return ListTile(
                title: Text('${m.date.day}/${m.date.month}/${m.date.year}'),
                subtitle: Text('Kilo: ${m.weight ?? '-'} kg | Bel: ${m.waist ?? '-'} cm'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Hata: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/progress/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

- [ ] **Step 3: AddMeasurementScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/body_measurement.dart';
import '../viewmodels/progress_notifier.dart';

class AddMeasurementScreen extends ConsumerStatefulWidget {
  const AddMeasurementScreen({super.key});

  @override
  ConsumerState<AddMeasurementScreen> createState() => _AddMeasurementScreenState();
}

class _AddMeasurementScreenState extends ConsumerState<AddMeasurementScreen> {
  double? _weight, _waist, _chest, _arm, _thigh, _calf;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Olcum')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildField('Kilo (kg)', (v) => _weight = v),
            _buildField('Bel (cm)', (v) => _waist = v),
            _buildField('Gogus (cm)', (v) => _chest = v),
            _buildField('Kol (cm)', (v) => _arm = v),
            _buildField('Bacak (cm)', (v) => _thigh = v),
            _buildField('Baldir (cm)', (v) => _calf = v),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final notifier = ref.read(progressNotifierProvider.notifier);
                await notifier.saveMeasurement(BodyMeasurement(
                  id: 0, date: DateTime.now(), weight: _weight,
                  waist: _waist, chest: _chest, arm: _arm,
                  thigh: _thigh, calf: _calf,
                ));
                if (context.mounted) context.pop();
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, Function(double?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: (v) => onChanged(double.tryParse(v)),
      ),
    );
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add lib/features/progress/presentation/
```

---

## Sprint 7: Integration Test + Polish + Release

### Task 27: Integration Test

**Files:**
- Create: `integration_test/app_test.dart`

- [ ] **Step 1: Integration test yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:go_up/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('onboarding flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Splash -> Onboarding
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Personal Info
      await tester.enterText(find.byType(TextField).first, '25');
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();

      // Fitness Level
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();

      // Workout Preferences
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();

      // Goal
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();

      // Body Pain
      await tester.tap(find.text('Tamamla'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Home
      expect(find.text('Home'), findsOneWidget);
    });
  });
}
```

- [ ] **Step 2: Integration test calistir**

Run: `flutter test integration_test/app_test.dart`
Expected: PASS

- [ ] **Step 3: Commit**

```bash
git add integration_test/app_test.dart
```

### Task 28: SplashScreen + HomeScreen

**Files:**
- Modify: `lib/core/navigation/app_router.dart` (PlaceholderScreen'lari gercek ekranlarla degistir)
- Create: `lib/features/home/presentation/screens/home_screen.dart`

- [ ] **Step 1: HomeScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('OpenGo')),
      body: const Center(child: Text('Ana Sayfa')),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (index) {
          switch (index) {
            case 0: break; // Home
            case 1: context.push('/program');
            case 2: context.push('/exercises');
            case 3: context.push('/progress');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Program'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Egzersizler'),
          NavigationDestination(icon: Icon(Icons.trending_up), label: 'Ilerleme'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: SplashScreen yaz**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../features/onboarding/data/repositories/user_profile_repository_impl.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(seconds: 2));
    final repo = UserProfileRepositoryImpl();
    final completed = await repo.hasCompletedOnboarding();
    if (mounted) {
      context.go(completed ? '/home' : '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FlutterLogo(size: 100),
            SizedBox(height: 24),
            Text('OpenGo', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Router guncelle (gercek ekranlar)**

`app_router.dart` dosyasinda PlaceholderScreen import'larini kaldir, gercek ekranlari import et.

- [ ] **Step 4: Commit**

```bash
git add lib/features/home/presentation/screens/home_screen.dart lib/core/navigation/app_router.dart
```

### Task 29: Release Build

- [ ] **Step 1: Release build test et**

Run: `flutter build apk --release`
Expected: Build basarili, `build/app/outputs/flutter-apk/app-release.apk` olusmali

- [ ] **Step 2: Final commit**

```bash
git add .
```

---

## Validasyon Checklist

- [ ] Build basarili
- [ ] Isar database olusuyor (8 collection)
- [ ] Seed data (100+ egzersiz) yuklendi
- [ ] Onboarding 5 adim tamamlaniyor (boy/kilo opsiyonel)
- [ ] UserProfile kaydediliyor (painRegions icinde)
- [ ] Program kurallari JSON'dan okunuyor (splitTemplates dahil)
- [ ] Program olusturuluyor (movement pattern + compound oncelik)
- [ ] Antrenman baslatilip set kaydediliyor (completed flag)
- [ ] Ilerleme olcumu kaydediliyor (thigh, calf dahil)
- [ ] Light + Dark tema calisiyor
- [ ] Navigation tum ekranlari kapsiyor (nested routes)
- [ ] Bottom navigation calisiyor
- [ ] Test coverage: Sprint 2, 4, 5 unit testleri
- [ ] Integration test: workout flow
- [ ] Release build basarili

---

*Plan tamamlandi. Implementation icin `subagent-driven-development` veya `executing-plans` kullanilabilir.*
