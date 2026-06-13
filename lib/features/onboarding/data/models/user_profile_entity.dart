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
