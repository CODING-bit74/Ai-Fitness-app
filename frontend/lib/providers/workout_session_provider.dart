import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout_session_models.dart';
import '../services/api_service.dart';

// ----------------------------------------------------------------------
// States
// ----------------------------------------------------------------------

abstract class WorkoutSessionState {}

class WorkoutSessionInitial extends WorkoutSessionState {}

class WorkoutSessionLoading extends WorkoutSessionState {}

class WorkoutSessionLoaded extends WorkoutSessionState {
  final WorkoutPlan plan;
  final int currentExerciseIndex;
  final int setsCompletedForCurrent;
  final bool isResting;
  final int restTimeRemaining;
  final int totalElapsedSeconds;
  final bool isStarted;

  WorkoutSessionLoaded({
    required this.plan,
    this.currentExerciseIndex = 0,
    this.setsCompletedForCurrent = 0,
    this.isResting = false,
    this.restTimeRemaining = 0,
    this.totalElapsedSeconds = 0,
    this.isStarted = false,
  });

  ExerciseItem get currentExercise => plan.exercises[currentExerciseIndex];

  bool get isLastExercise => currentExerciseIndex == plan.exercises.length - 1;
  bool get isWorkoutComplete =>
      isLastExercise && setsCompletedForCurrent == currentExercise.sets;

  WorkoutSessionLoaded copyWith({
    WorkoutPlan? plan,
    int? currentExerciseIndex,
    int? setsCompletedForCurrent,
    bool? isResting,
    int? restTimeRemaining,
    int? totalElapsedSeconds,
    bool? isStarted,
  }) {
    return WorkoutSessionLoaded(
      plan: plan ?? this.plan,
      currentExerciseIndex: currentExerciseIndex ?? this.currentExerciseIndex,
      setsCompletedForCurrent:
          setsCompletedForCurrent ?? this.setsCompletedForCurrent,
      isResting: isResting ?? this.isResting,
      restTimeRemaining: restTimeRemaining ?? this.restTimeRemaining,
      totalElapsedSeconds: totalElapsedSeconds ?? this.totalElapsedSeconds,
      isStarted: isStarted ?? this.isStarted,
    );
  }
}

class WorkoutSessionError extends WorkoutSessionState {
  final String message;
  WorkoutSessionError(this.message);
}

// ----------------------------------------------------------------------
// Notifier
// ----------------------------------------------------------------------

class WorkoutSessionNotifier extends Notifier<WorkoutSessionState> {
  Timer? _restTimer;
  Timer? _workoutTimer;
  bool _mounted = true;

  @override
  WorkoutSessionState build() {
    ref.onDispose(() {
      _mounted = false;
      _restTimer?.cancel();
      _workoutTimer?.cancel();
    });
    return WorkoutSessionInitial();
  }

  Future<void> fetchWorkout(String userId) async {
    state = WorkoutSessionLoading();
    try {
      final data = await ApiService.generateWorkoutSession(userId);
      final plan = WorkoutPlan.fromJson(data);
      if (!_mounted) return;
      state = WorkoutSessionLoaded(plan: plan);
    } catch (e) {
      if (!_mounted) return;
      state = WorkoutSessionError(e.toString());
    }
  }

  void _startWorkoutTimer() {
    _workoutTimer?.cancel();
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_mounted) return;
      if (state is WorkoutSessionLoaded) {
        final currentState = state as WorkoutSessionLoaded;
        if (currentState.isStarted) {
          state = currentState.copyWith(
            totalElapsedSeconds: currentState.totalElapsedSeconds + 1,
          );
        }
      }
    });
  }

  void startWorkout() {
    if (state is! WorkoutSessionLoaded) return;
    final currentState = state as WorkoutSessionLoaded;
    state = currentState.copyWith(isStarted: true);
    _startWorkoutTimer();
  }

  void nextSet() {
    if (state is! WorkoutSessionLoaded) return;
    final currentState = state as WorkoutSessionLoaded;

    if (currentState.isResting) return; // Prevent double taps

    if (currentState.setsCompletedForCurrent + 1 >=
        currentState.currentExercise.sets) {
      // Finished all sets for this exercise
      if (currentState.isLastExercise) {
        // Finished entire workout
        _workoutTimer?.cancel();
        state = currentState.copyWith(
          setsCompletedForCurrent: currentState.currentExercise.sets,
        );
        return;
      } else {
        // Move to next exercise and start rest
        _startRestTimer(
          currentState.currentExercise.restSeconds,
          isMovingToNext: true,
        );
      }
    } else {
      // Finished a set, but still have sets remaining for this exercise
      _startRestTimer(
        currentState.currentExercise.restSeconds,
        isMovingToNext: false,
      );
    }
  }

  void _startRestTimer(int restSeconds, {required bool isMovingToNext}) {
    if (state is! WorkoutSessionLoaded) return;
    final currentState = state as WorkoutSessionLoaded;

    state = currentState.copyWith(
      isResting: true,
      restTimeRemaining: restSeconds,
      setsCompletedForCurrent: isMovingToNext
          ? 0
          : currentState.setsCompletedForCurrent + 1,
      currentExerciseIndex: isMovingToNext
          ? currentState.currentExerciseIndex + 1
          : currentState.currentExerciseIndex,
    );

    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_mounted) {
        timer.cancel();
        return;
      }
      if (state is! WorkoutSessionLoaded) {
        timer.cancel();
        return;
      }
      final s = state as WorkoutSessionLoaded;

      if (s.restTimeRemaining <= 1) {
        timer.cancel();
        // Rest over
        state = s.copyWith(isResting: false, restTimeRemaining: 0);
      } else {
        state = s.copyWith(restTimeRemaining: s.restTimeRemaining - 1);
      }
    });
  }

  void skipRest() {
    _restTimer?.cancel();
    if (state is WorkoutSessionLoaded) {
      final s = state as WorkoutSessionLoaded;
      state = s.copyWith(isResting: false, restTimeRemaining: 0);
    }
  }

  Future<Map<String, dynamic>?> completeWorkout() async {
    _workoutTimer?.cancel();
    _restTimer?.cancel();

    if (state is! WorkoutSessionLoaded) return null;
    final currentState = state as WorkoutSessionLoaded;

    // Compute total calories from completed sets (rough estimate calculation)
    int exercisesDone =
        currentState.currentExerciseIndex + 1; // 1-based indexing for done

    try {
      final response = await ApiService.completeWorkoutSession({
        "duration_minutes": currentState.totalElapsedSeconds ~/ 60,
        "calories_burned":
            currentState.plan.estimatedCalories, // Or dynamically calculate
        "exercises_done": exercisesDone,
        "exercises": currentState.plan.exercises
            .map((e) => e.toJson())
            .toList(),
      });
      return response;
    } catch (e) {
      // Failed to save
      return null;
    }
  }
}

final workoutSessionProvider =
    NotifierProvider<WorkoutSessionNotifier, WorkoutSessionState>(
      () => WorkoutSessionNotifier(),
    );
