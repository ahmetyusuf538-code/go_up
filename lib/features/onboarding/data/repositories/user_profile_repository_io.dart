import '../../../../core/auth/auth_service.dart';
import '../../../../core/data/json_store.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  static const _collection = 'user_profile';
  static const _id = '1';

  @override
  Future<UserProfile?> getUserProfile() async {
    final json = await JsonStore.get(_collection, _id);
    if (json == null) return null;
    return _fromJson(json);
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    await JsonStore.put(_collection, _id, _toJson(profile));
  }

  @override
  Future<bool> hasCompletedOnboarding() async {
    return AuthService().isOnboardingDone();
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    if (completed) {
      await AuthService().setOnboardingDone();
    }
  }

  Map<String, dynamic> _toJson(UserProfile p) => {
    'age': p.age, 'gender': p.gender.name,
    'height': p.height, 'weight': p.weight,
    'activityLevel': p.activityLevel.name,
    'experienceLevel': p.experienceLevel.name,
    'goal': p.goal.name, 'location': p.location.name,
    'daysPerWeek': p.daysPerWeek,
    'sessionDuration': p.sessionDuration,
    'painRegions': p.painRegions.map((e) => e.name).toList(),
  };

  UserProfile _fromJson(Map<String, dynamic> j) => UserProfile(
    age: j['age'] as int, gender: Gender.values.byName(j['gender'] as String),
    height: j['height'] as double?,
    weight: j['weight'] as double?,
    activityLevel: ActivityLevel.values.byName(j['activityLevel'] as String),
    experienceLevel: ExperienceLevel.values.byName(j['experienceLevel'] as String),
    goal: Goal.values.byName(j['goal'] as String),
    location: WorkoutLocation.values.byName(j['location'] as String),
    daysPerWeek: j['daysPerWeek'] as int,
    sessionDuration: j['sessionDuration'] as int,
    painRegions: (j['painRegions'] as List<dynamic>?)?.map((e) => BodyPart.values.byName(e as String)).toList() ?? [],
  );
}
