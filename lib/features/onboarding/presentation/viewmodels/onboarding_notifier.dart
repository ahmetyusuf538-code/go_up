import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_service.dart';
import '../../../../core/data/isar_database.dart';
import '../../../../core/domain/enums.dart';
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

  OnboardingData get data => _data;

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

  void updateAge(int age) { _data.age = age; _emit(); }
  void updateGender(Gender gender) { _data.gender = gender; _emit(); }
  void updateHeight(double? height) { _data.height = height; _emit(); }
  void updateWeight(double? weight) { _data.weight = weight; _emit(); }
  void updateActivityLevel(ActivityLevel level) { _data.activityLevel = level; _emit(); }
  void updateExperienceLevel(ExperienceLevel level) { _data.experienceLevel = level; _emit(); }
  void updateGoal(Goal goal) { _data.goal = goal; _emit(); }
  void updateLocation(WorkoutLocation location) { _data.location = location; _emit(); }
  void updateDaysPerWeek(int days) { _data.daysPerWeek = days; _emit(); }
  void updateSessionDuration(int duration) { _data.sessionDuration = duration; _emit(); }
  void updatePainRegion(BodyPart part, bool hasPain) { _data.painRegions[part] = hasPain; _emit(); }

  void _emit() {
    state = state.copyWith(dataVersion: state.dataVersion + 1);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(isLoading: true, error: null);

    if (_data.age < 10 || _data.age > 120) {
      state = state.copyWith(isLoading: false,
          error: 'Lutfen gecerli bir yas girin (10-120)');
      return;
    }

    try {
      await IsarDatabase.instance;
    } catch (e) {
      state = state.copyWith(isLoading: false,
          error: 'Veritabani baslatilamadi: $e');
      return;
    }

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
        painRegions: _data.painRegions.entries
            .where((e) => e.value)
            .map((e) => e.key)
            .toList(),
      );
      await _repository.saveUserProfile(profile);
      await _repository.setOnboardingCompleted(true);
      await AuthService().setOnboardingDone();
      state = state.copyWith(isLoading: false, error: null);
    } catch (e) {
      state = state.copyWith(isLoading: false,
          error: 'Kayit basarisiz: ${e.toString()}');
    }
  }
}
