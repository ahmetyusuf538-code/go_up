import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/data/isar_database.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../models/user_profile_entity.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  @override
  Future<UserProfile?> getUserProfile() async {
    try {
      final isar = await IsarDatabase.instance;
      final entity = await isar.userProfileEntitys.get(1);
      if (entity == null) return null;
      return _mapToDomain(entity);
    } catch (_) {
      return null;
    }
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
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('onboarding_completed') ?? false;
    } catch (_) {
      return false;
    }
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
