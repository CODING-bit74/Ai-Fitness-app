class ExerciseItem {
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;
  final int caloriesEstimate;

  ExerciseItem({
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.caloriesEstimate,
  });

  factory ExerciseItem.fromJson(Map<String, dynamic> json) {
    return ExerciseItem(
      name: json['name'] ?? '',
      sets: json['sets'] ?? 0,
      reps: json['reps'] ?? 0,
      restSeconds: json['rest_seconds'] ?? 0,
      caloriesEstimate: json['calories_estimate'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sets': sets,
      'reps': reps,
      'rest_seconds': restSeconds,
      'calories_estimate': caloriesEstimate,
    };
  }
}

class WorkoutPlan {
  final String workoutName;
  final int totalDuration;
  final int estimatedCalories;
  final List<ExerciseItem> exercises;

  WorkoutPlan({
    required this.workoutName,
    required this.totalDuration,
    required this.estimatedCalories,
    required this.exercises,
  });

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    return WorkoutPlan(
      workoutName: json['workout_name'] ?? '',
      totalDuration: json['total_duration'] ?? 0,
      estimatedCalories: json['estimated_calories'] ?? 0,
      exercises:
          (json['exercises'] as List?)
              ?.map((e) => ExerciseItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
