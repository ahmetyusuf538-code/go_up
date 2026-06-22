class EvaluationTrace {
  final String evaluatorId;
  final int produced;
  final int suppressed;

  const EvaluationTrace({
    required this.evaluatorId,
    required this.produced,
    this.suppressed = 0,
  });

  EvaluationTrace copyWithSuppressed(int count) =>
      EvaluationTrace(evaluatorId: evaluatorId, produced: produced, suppressed: count);
}
