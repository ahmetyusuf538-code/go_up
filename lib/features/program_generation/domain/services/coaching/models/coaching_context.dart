import '../../../../../../core/domain/enums.dart';
import '../../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../../../onboarding/domain/models/user_profile.dart';
import '../../../../../workout/domain/models/workout_session.dart';
import '../../../models/program.dart';
import '../program_memory.dart';

class CoachingContext {
  final UserProfile profile;
  final Program? activeProgram;
  final List<WorkoutSession> sessions;
  final ProgramMemory memory;
  final DateTime now;
  final Map<String, ExerciseAdaptation> adaptations;
  final double completionRate;
  final int totalPlannedWorkouts;
  final int totalCompletedWorkouts;
  final double hardRatio;
  final int inactivityDays;
  final Set<String> recentExerciseIds;
  final double lastCompletionRate;
  final double secondLastCompletionRate;
  final int completedPrograms;
  final int totalAdaptationEvents;
  final bool isCompletionTrendingDown;
  final bool isHighFatigue;
  final bool isInactive;
  final bool levelUpEligible;

  CoachingContext({
    required this.profile,
    this.activeProgram,
    this.sessions = const [],
    this.memory = const ProgramMemory(),
    DateTime? now,
    this.adaptations = const {},
    this.completionRate = 0,
    this.totalPlannedWorkouts = 0,
    this.totalCompletedWorkouts = 0,
    this.hardRatio = 0,
    this.inactivityDays = 0,
    this.recentExerciseIds = const {},
    this.lastCompletionRate = 0,
    this.secondLastCompletionRate = 0,
    this.completedPrograms = 0,
    this.totalAdaptationEvents = 0,
    this.isCompletionTrendingDown = false,
    this.isHighFatigue = false,
    this.isInactive = false,
    this.levelUpEligible = false,
  }) : now = now ?? DateTime.now();

  factory CoachingContext.compute({
    required UserProfile profile,
    Program? activeProgram,
    required List<WorkoutSession> sessions,
    required ProgramMemory memory,
    required Map<String, ExerciseAdaptation> adaptations,
    required int completedPrograms,
    required double lastCompletionRate,
    required double secondLastCompletionRate,
    required Set<String> recentExerciseIds,
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();

    final plannedDays =
        activeProgram?.days.where((d) => !d.isRestDay).length ?? 0;
    final completedSessions =
        sessions.where((s) => s.isCompleted).length;
    final completionRate =
        plannedDays > 0 ? completedSessions / plannedDays : 0.0;

    final adaptCount = adaptations.length;
    final hardCount = adaptations.values
        .where((a) => a.weightedDifficulty > 0.5)
        .length;
    final hardRatio = adaptCount > 0 ? hardCount / adaptCount : 0.0;

    final persistentHardCount = adaptations.values
        .where((a) => a.weightedDifficulty > 0.5 && a.totalUseCount >= 3)
        .length;
    final persistentHardRatio =
        adaptCount > 0 ? persistentHardCount / adaptCount : 0.0;

    DateTime? lastWorkoutDate;
    final completedSessionsList =
        sessions.where((s) => s.isCompleted).toList();
    if (completedSessionsList.isNotEmpty) {
      completedSessionsList.sort((a, b) =>
          (b.completedAt ?? b.startedAt)
              .compareTo(a.completedAt ?? a.startedAt));
      lastWorkoutDate = completedSessionsList.first.completedAt ??
          completedSessionsList.first.startedAt;
    } else if (sessions.isNotEmpty) {
      final sorted = List<WorkoutSession>.from(sessions)
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
      lastWorkoutDate = sorted.first.startedAt;
    } else {
      lastWorkoutDate = memory.lastCompletedAt;
    }

    final inactivityDays = lastWorkoutDate != null
        ? currentTime.difference(lastWorkoutDate).inDays
        : 0;

    final isCompletionTrendingDown = secondLastCompletionRate > 0 &&
        lastCompletionRate < secondLastCompletionRate;

    final isHighFatigue = hardRatio > 0.3 || persistentHardRatio > 0.2;

    final isInactive = inactivityDays > 0;

    final avgRate = (lastCompletionRate + secondLastCompletionRate) / 2;
    final levelUpEligible =
        (profile.experienceLevel == ExperienceLevel.beginner &&
                completedPrograms >= 3 &&
                avgRate >= 0.8) ||
            (profile.experienceLevel == ExperienceLevel.intermediate &&
                completedPrograms >= 5 &&
                avgRate >= 0.8);

    int totalAdaptationEvents = 0;
    for (final a in adaptations.values) {
      totalAdaptationEvents += a.totalUseCount;
    }

    return CoachingContext(
      profile: profile,
      activeProgram: activeProgram,
      sessions: sessions,
      memory: memory,
      now: currentTime,
      adaptations: adaptations,
      completionRate: completionRate,
      totalPlannedWorkouts: plannedDays,
      totalCompletedWorkouts: completedSessions,
      hardRatio: hardRatio,
      inactivityDays: inactivityDays,
      recentExerciseIds: recentExerciseIds,
      lastCompletionRate: lastCompletionRate,
      secondLastCompletionRate: secondLastCompletionRate,
      completedPrograms: completedPrograms,
      totalAdaptationEvents: totalAdaptationEvents,
      isCompletionTrendingDown: isCompletionTrendingDown,
      isHighFatigue: isHighFatigue,
      isInactive: isInactive,
      levelUpEligible: levelUpEligible,
    );
  }
}
