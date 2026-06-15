import '../../../../../core/domain/enums.dart';

class ActivityRules {
  ActivityRules._();

  static double getMultiplier(ActivityLevel level) => switch (level) {
        ActivityLevel.sedentary => 0.85,
        ActivityLevel.lightlyActive => 0.95,
        ActivityLevel.moderatelyActive => 1.0,
        ActivityLevel.veryActive => 1.1,
      };
}
