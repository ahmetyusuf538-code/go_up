enum EffortLevel { low, medium, high }

extension EffortLevelSets on EffortLevel {
  int get sets => switch (this) {
    EffortLevel.low    => 1,
    EffortLevel.medium => 1,
    EffortLevel.high   => 2,
  };
}

class EffortClassifier {
  static const _patternLoad = {
    'squat': 4, 'hinge': 4,
    'lunge': 3, 'push': 3, 'pull': 3, 'staticHold': 3,
    'core': 2, 'rotation': 2, 'antiRotation': 2,
    'carry': 1, 'mobility': 1, 'locomotion': 2,
  };

  EffortLevel classify({
    required bool isCompound,
    required int priority,
    required String movementPattern,
    required String category,
  }) {
    if (category == 'mobility' || category == 'pelvicFloor') {
      return EffortLevel.low;
    }

    var load = _patternLoad[movementPattern] ?? 2;

    if (isCompound) load += 2;
    load += (4 - priority);

    if (load <= 3) return EffortLevel.low;
    if (load <= 5) return EffortLevel.medium;
    return EffortLevel.high;
  }
}
