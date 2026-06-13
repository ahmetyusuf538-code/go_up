import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/onboarding/domain/repositories/user_profile_repository.dart';
import 'package:go_up/features/onboarding/presentation/viewmodels/onboarding_notifier.dart';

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
