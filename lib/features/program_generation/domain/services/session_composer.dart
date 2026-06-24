import 'dart:math';
import 'recency_tracker.dart';

class SessionComposer {
  static const minAcceptable = 3;

  final List<_ComposableExercise> _pool;
  final RecencyTracker _tracker;
  final int _seed;
  final int _maxExercises;
  final Random _random;
  final _usedPatterns = <String>{};
  final _consecutivePattern = <String, int>{};
  final _patternPicks = <String, int>{};
  final Map<String, int> _patternPoolCounts;
  final String? _experienceLevel;

  int get _maxPerPattern => _pool.length < 10 ? 4 : 2;

  SessionComposer._({
    required List<_ComposableExercise> pool,
    required RecencyTracker tracker,
    required int seed,
    required int maxExercises,
    String? experienceLevel,
  })  : _pool = pool,
        _tracker = tracker,
        _seed = seed,
        _maxExercises = maxExercises,
        _random = Random(seed),
        _patternPoolCounts = _computePatternCounts(pool),
        _experienceLevel = experienceLevel;

  static Map<String, int> _computePatternCounts(List<_ComposableExercise> pool) {
    final counts = <String, int>{};
    for (final e in pool) {
      counts[e.movementPattern] = (counts[e.movementPattern] ?? 0) + 1;
    }
    return counts;
  }

  static List<_ComposableExercise> composeStub({
    required List<dynamic> pool,
    required RecencyTracker tracker,
    required int seed,
    int maxExercises = 12,
    String? experienceLevel,
  }) {
    final cast = pool.map((e) => _ComposableExercise(
      id: (e as dynamic).id as String,
      movementPattern: (e).movementPattern as String,
      isCompound: (e).isCompound as bool,
      priority: (e).priority as int,
      category: (e).category as String,
    )).toList();

    final composer = SessionComposer._(
      pool: cast, tracker: tracker, seed: seed, maxExercises: maxExercises,
      experienceLevel: experienceLevel,
    );
    return composer._compose();
  }

  _ComposableExercise? _bestInCandidates(
    List<_ComposableExercise> candidates, List<_ComposableExercise> result, bool strict,
  ) {
    _ComposableExercise? best;
    var bestScore = -99999;
    for (final c in candidates) {
      if (result.any((r) => r.id == c.id)) continue;
      if (strict && _tracker.getRecency(c.id).last1) continue;
      final s = _score(c);
      if (s > bestScore) { bestScore = s; best = c; }
    }
    return best;
  }

  void _pickLoop(List<_ComposableExercise> result, Map<String, List<_ComposableExercise>> byPattern, bool strict) {
    final patterns = byPattern.keys.toList()..shuffle(_random);
    var patternIndex = 0;
    _patternPicks.clear();
    var pickedThisRound = false;

    while (result.length < _maxExercises && result.length < _pool.length) {
      if (patternIndex >= patterns.length) {
        if (!pickedThisRound) break;
        patterns.shuffle(_random);
        patternIndex = 0;
        _patternPicks.clear();
        pickedThisRound = false;
      }
      final pattern = patterns[patternIndex];
      final candidates = byPattern[pattern]!;
      if ((_patternPicks[pattern] ?? 0) >= _maxPerPattern) { patternIndex++; continue; }

      final picked = _bestInCandidates(candidates, result, strict);
      if (picked == null) { patternIndex++; continue; }

      result.add(picked);
      _usedPatterns.add(pattern);
      _patternPicks[pattern] = (_patternPicks[pattern] ?? 0) + 1;
      _consecutivePattern[pattern] = (_consecutivePattern[pattern] ?? 0) + 1;
      for (final p in _consecutivePattern.keys.where((k) => k != pattern)) {
        _consecutivePattern[p] = 0;
      }
      pickedThisRound = true;
      patternIndex++;
    }
  }

  static const _guaranteedCategories = {
    'legs', 'chest', 'back', 'shoulders', 'arms', 'core', 'mobility', 'pelvicFloor',
  };

  List<_ComposableExercise> _compose() {
    final result = <_ComposableExercise>[];

    // Phase 1: Category quota — guarantee 1 from each eligible category
    final byCategory = <String, List<_ComposableExercise>>{};
    for (final e in _pool) {
      final cat = e.category.toLowerCase();
      if (_guaranteedCategories.contains(cat)) {
        byCategory.putIfAbsent(cat, () => []).add(e);
      }
    }

    for (final cat in _guaranteedCategories) {
      final candidates = byCategory[cat];
      if (candidates == null || candidates.isEmpty) continue;
      if (result.length >= _maxExercises) break;

      final picked = _bestInCandidates(candidates, result, false);
      if (picked != null) {
        result.add(picked);
        _usedPatterns.add(picked.movementPattern);
        _consecutivePattern[picked.movementPattern] =
            (_consecutivePattern[picked.movementPattern] ?? 0) + 1;
      }
    }

    // Phase 2: Free slots — existing pattern-based round-robin
    final byPattern = <String, List<_ComposableExercise>>{};
    for (final e in _pool) {
      byPattern.putIfAbsent(e.movementPattern, () => []).add(e);
    }

    _pickLoop(result, byPattern, true);

    if (result.length < minAcceptable) {
      _pickLoop(result, byPattern, false);
    }

    return result;
  }

  int _score(_ComposableExercise e) {
    var s = 0;
    if (!_usedPatterns.contains(e.movementPattern)) s += 20;
    final recency = _tracker.getRecency(e.id);
    if (recency.last1) {
      s -= recency.sameWeek ? 20 : 10;
    } else if (recency.last3) {
      s -= recency.sameWeek ? 12 : 5;
    } else if (recency.last7) {
      s -= recency.sameWeek ? 5 : 2;
    }
    final consecutive = _consecutivePattern[e.movementPattern] ?? 0;
    if (consecutive == 1) s -= 5;
    if (consecutive >= 2) s -= 15;
    if (e.isCompound) s += 3;
    // Difficulty weighting: advanced users prefer harder exercises,
    // beginners prefer lower-priority isolation exercises.
    if (_experienceLevel == 'advanced') {
      if (e.isCompound) s += 2;
      s += (4 - e.priority).clamp(0, 3);
    } else if (_experienceLevel == 'intermediate') {
      if (e.isCompound) s += 1;
    }
    // Inverse pattern weight: patterns with fewer exercises get a bonus
    final patternCount = _patternPoolCounts[e.movementPattern] ?? 1;
    s += (6 - patternCount).clamp(0, 5);
    final input = '$_seed:${e.id}';
    final hash = input.codeUnits.fold(0, (h, c) => ((h * 31) + c) & 0x3FFFFFFF);
    s += hash % 5 - 2;
    return s;
  }
}

class _ComposableExercise {
  final String id;
  final String movementPattern;
  final bool isCompound;
  final int priority;
  final String category;
  const _ComposableExercise({
    required this.id, required this.movementPattern,
    required this.isCompound, required this.priority, required this.category,
  });
}
