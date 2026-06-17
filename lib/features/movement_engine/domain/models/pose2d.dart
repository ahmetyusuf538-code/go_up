class Pose2D {
  final double headX;
  final double headY;
  final double shoulderWidth;
  final double hipHeight;
  final double spineCurve;

  final double leftShoulderAngle;
  final double leftElbowAngle;
  final double rightShoulderAngle;
  final double rightElbowAngle;

  final double leftHipAngle;
  final double leftKneeAngle;
  final double rightHipAngle;
  final double rightKneeAngle;

  const Pose2D({
    this.headX = 0,
    this.headY = 0,
    this.shoulderWidth = 0,
    this.hipHeight = 0,
    this.spineCurve = 0,
    this.leftShoulderAngle = 0,
    this.leftElbowAngle = 0,
    this.rightShoulderAngle = 0,
    this.rightElbowAngle = 0,
    this.leftHipAngle = 0,
    this.leftKneeAngle = 0,
    this.rightHipAngle = 0,
    this.rightKneeAngle = 0,
  });

  @override
  bool operator ==(Object other) =>
      other is Pose2D &&
      headX == other.headX &&
      headY == other.headY &&
      shoulderWidth == other.shoulderWidth &&
      hipHeight == other.hipHeight &&
      spineCurve == other.spineCurve &&
      leftShoulderAngle == other.leftShoulderAngle &&
      leftElbowAngle == other.leftElbowAngle &&
      rightShoulderAngle == other.rightShoulderAngle &&
      rightElbowAngle == other.rightElbowAngle &&
      leftHipAngle == other.leftHipAngle &&
      leftKneeAngle == other.leftKneeAngle &&
      rightHipAngle == other.rightHipAngle &&
      rightKneeAngle == other.rightKneeAngle;

  @override
  int get hashCode => Object.hash(
        headX, headY, shoulderWidth, hipHeight, spineCurve,
        leftShoulderAngle, leftElbowAngle, rightShoulderAngle, rightElbowAngle,
        leftHipAngle, leftKneeAngle, rightHipAngle, rightKneeAngle,
      );
}
