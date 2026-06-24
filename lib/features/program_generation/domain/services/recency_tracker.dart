class RecencyTracker {
  final Map<String, int> _lastSeen = {};
  int _sessionIndex = 0;

  int get sessionIndex => _sessionIndex;

  Map<String, int> get lastSeenMap => Map.unmodifiable(_lastSeen);

  void recordSession(List<String> exerciseIds) {
    _sessionIndex++;
    for (final id in exerciseIds) {
      _lastSeen[id] = _sessionIndex;
    }
    _lastSeen.removeWhere((_, idx) => _sessionIndex - idx > 10);
  }

  ({bool last1, bool last3, bool last7}) getRecency(String exerciseId) {
    final idx = _lastSeen[exerciseId];
    if (idx == null) {
      return (last1: false, last3: false, last7: false);
    }
    final diff = _sessionIndex - idx;
    return (last1: diff <= 1, last3: diff <= 3, last7: diff <= 7);
  }

  void restore(Map<String, int> lastSeen, int sessionIndex) {
    _lastSeen.clear();
    _lastSeen.addAll(lastSeen);
    _sessionIndex = sessionIndex;
  }
}
