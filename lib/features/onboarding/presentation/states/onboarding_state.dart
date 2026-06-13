import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/enums.dart';

part 'onboarding_state.freezed.dart';

@freezed
class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(0) int currentStep,
    @Default(0) int dataVersion,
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
