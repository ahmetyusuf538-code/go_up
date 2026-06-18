class MonthlySummary {
  final int year;
  final int month;
  final int sessions;
  final int minutes;

  const MonthlySummary({
    required this.year,
    required this.month,
    this.sessions = 0,
    this.minutes = 0,
  });

  MonthlySummary copyWith({
    int? year,
    int? month,
    int? sessions,
    int? minutes,
  }) =>
      MonthlySummary(
        year: year ?? this.year,
        month: month ?? this.month,
        sessions: sessions ?? this.sessions,
        minutes: minutes ?? this.minutes,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlySummary &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month &&
          sessions == other.sessions &&
          minutes == other.minutes;

  @override
  int get hashCode =>
      year.hashCode ^ month.hashCode ^ sessions.hashCode ^ minutes.hashCode;
}
