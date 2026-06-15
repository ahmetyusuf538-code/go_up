import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../../core/data/json_store.dart';

class ExerciseSeedLoader {
  static Future<void> loadIfNeeded() async {
    final count = await JsonStore.count('_exercises_loaded');
    if (count > 0) return;

    final jsonString = await rootBundle.loadString('assets/exercises.json');
    final jsonList = jsonDecode(jsonString) as List<dynamic>;
    final items = jsonList.cast<Map<String, dynamic>>();
    if (items.isNotEmpty) {
      await JsonStore.putAll('exercises', items, (e) => e['id'] as String);
      await JsonStore.put('_exercises_loaded', 'done', {'loaded': true});
    }
  }
}
