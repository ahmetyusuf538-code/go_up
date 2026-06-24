class RecencyTracker {
  final Map<String, int> _lastSeen = {};
  final Map<String, int> _lastSeenWeek = {};
  int _sessionIndex = 0;
  int _weekIndex = 0;

  int get sessionIndex => _sessionIndex;
  int get weekIndex => _weekIndex;

  Map<String, int> get lastSeenMap => Map.unmodifiable(_lastSeen);
  Map<String, int> get lastSeenWeekMap => Map.unmodifiable(_lastSeenWeek);

  void recordSession(List<String> exerciseIds, {int? weekIndex}) {
    _sessionIndex++;
    _weekIndex = weekIndex ?? _weekIndex + 1;
    for (final id in exerciseIds) {
      _lastSeen[id] = _sessionIndex;
      _lastSeenWeek[id] = _weekIndex;
    }
    _lastSeen.removeWhere((_, idx) => _sessionIndex - idx > 10);
    _lastSeenWeek.removeWhere((id, _) => !_lastSeen.containsKey(id));
  }

  ({bool last1, bool last3, bool last7, bool sameWeek}) getRecency(String exerciseId) {
    final idx = _lastSeen[exerciseId];
    if (idx == null) {
      return (last1: false, last3: false, last7: false, sameWeek: false);
    }
    final diff = _sessionIndex - idx;
    final sameWeek = _lastSeenWeek[exerciseId] == _weekIndex;
    return (last1: diff <= 1, last3: diff <= 3, last7: diff <= 7, sameWeek: sameWeek);
  }

  void restore(Map<String, int> lastSeen, int sessionIndex,
      {int weekIndex = 0, Map<String, int>? lastSeenWeek}) {
    _lastSeen.clear();
    _lastSeen.addAll(lastSeen);
    _sessionIndex = sessionIndex;
    _weekIndex = weekIndex;
    if (lastSeenWeek != null) {
      _lastSeenWeek.clear();
      _lastSeenWeek.addAll(lastSeenWeek);
    }
  }
}
