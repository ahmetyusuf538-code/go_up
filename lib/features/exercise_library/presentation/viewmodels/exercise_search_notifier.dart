import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/exercise.dart';
import 'exercise_library_notifier.dart';

class ExerciseSearchState {
  final String query;
  final ExerciseCategory? selectedCategory;
  final List<Exercise> allExercises;

  const ExerciseSearchState({
    this.query = '',
    this.selectedCategory,
    this.allExercises = const [],
  });

  List<Exercise> get filtered {
    var result = allExercises;
    if (selectedCategory != null) {
      result = result.where((e) => e.category == selectedCategory).toList();
    }
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result
          .where((e) =>
              e.name.toLowerCase().contains(q) ||
              e.primaryMuscles
                  .any((m) => m.name.toLowerCase().contains(q)) ||
              e.equipment.name.toLowerCase().contains(q))
          .toList();
    }
    return result;
  }

  ExerciseSearchState copyWith({
    String? query,
    ExerciseCategory? selectedCategory,
    List<Exercise>? allExercises,
    bool clearCategory = false,
  }) {
    return ExerciseSearchState(
      query: query ?? this.query,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      allExercises: allExercises ?? this.allExercises,
    );
  }
}

class ExerciseSearchNotifier extends StateNotifier<ExerciseSearchState> {
  ExerciseSearchNotifier() : super(const ExerciseSearchState());

  void setExercises(List<Exercise> exercises) {
    if (state.allExercises.length != exercises.length) {
      state = state.copyWith(allExercises: exercises);
    }
  }

  void search(String query) {
    state = state.copyWith(query: query);
  }

  void filterByCategory(ExerciseCategory? category) {
    state = state.copyWith(
      selectedCategory: category,
      clearCategory: category == null,
    );
  }
}

final exerciseSearchProvider =
    StateNotifierProvider<ExerciseSearchNotifier, ExerciseSearchState>((ref) {
  final notifier = ExerciseSearchNotifier();
  ref.listen(exerciseLibraryProvider, (_, next) {
    if (next.hasValue) {
      notifier.setExercises(next.value!);
    }
  });
  return notifier;
});
