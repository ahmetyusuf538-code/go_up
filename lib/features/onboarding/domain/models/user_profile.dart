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
