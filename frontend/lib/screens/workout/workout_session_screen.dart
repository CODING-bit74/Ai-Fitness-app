import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/workout_session_provider.dart';
import '../../models/workout_session_models.dart';
import 'workout_summary_screen.dart';
import '../subscription_screen.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key});

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // For now, hardcoding user ID or leaving it generic. In a real app we'd fetch from auth.
      ref.read(workoutSessionProvider.notifier).fetchWorkout("user123");
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(workoutSessionProvider);

    if (state is WorkoutSessionLoading || state is WorkoutSessionInitial) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0D0D),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
        ),
      );
    }

    if (state is WorkoutSessionError) {
      return Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 16),
              Text(
                state.message,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              if (state.message.toLowerCase().contains(
                "insufficient ai credit",
              ))
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8C00),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SubscriptionScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Top Up Credits',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (state is WorkoutSessionLoaded) {
      return _buildSessionUI(context, state);
    }

    return const SizedBox.shrink();
  }

  Widget _buildSessionUI(BuildContext context, WorkoutSessionLoaded state) {
    final exercise = state.currentExercise;
    // Calculate overall progress
    final progress =
        (state.currentExerciseIndex + 1) / state.plan.exercises.length;
    _progressController.animateTo(progress);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            // Show confirmation dialog before popping
            _showExitDialog(context, state);
          },
        ),
        title: AnimatedBuilder(
          animation: _progressController,
          builder: (context, child) {
            return LinearProgressIndicator(
              value: _progressController.value,
              backgroundColor: Colors.grey[800],
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFFF8C00),
              ),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Header stats (calories, duration)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatPill(
                    Icons.local_fire_department,
                    "${state.plan.estimatedCalories} kcal",
                  ),
                  _buildStatPill(
                    Icons.timer,
                    _formatTime(state.totalElapsedSeconds),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Main Active Area
            Expanded(
              child: !state.isStarted
                  ? _buildStartScreen(state)
                  : state.isResting
                  ? _buildRestTimer(state)
                  : _buildActiveExercise(state, exercise),
            ),

            // Controls
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!state.isStarted)
                    _buildControlButton(
                      label: "START WORKOUT",
                      icon: Icons.play_arrow,
                      color: const Color(0xFFFF8C00),
                      onTap: () {
                        ref
                            .read(workoutSessionProvider.notifier)
                            .startWorkout();
                      },
                    )
                  else if (state.isResting)
                    _buildControlButton(
                      label: "SKIP REST",
                      icon: Icons.skip_next,
                      color: Colors.white,
                      onTap: () {
                        ref.read(workoutSessionProvider.notifier).skipRest();
                      },
                    )
                  else
                    _buildControlButton(
                      label: state.isLastExercise ? "FINISH" : "NEXT SET",
                      icon: state.isLastExercise
                          ? Icons.done_all
                          : Icons.arrow_forward,
                      color: const Color(0xFFFF8C00),
                      onTap: () async {
                        if (state.isLastExercise) {
                          final result = await ref
                              .read(workoutSessionProvider.notifier)
                              .completeWorkout();
                          if (!mounted) return;
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WorkoutSummaryScreen(
                                plan: state.plan,
                                elapsedSeconds: state.totalElapsedSeconds,
                                xpEarned: (result?['xp_earned'] as int?) ?? 0,
                                creditsEarned:
                                    (result?['credits_earned'] as int?) ?? 0,
                              ),
                            ),
                          );
                        } else {
                          ref.read(workoutSessionProvider.notifier).nextSet();
                        }
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartScreen(WorkoutSessionLoaded state) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Using a built-in Flutter placeholder until an asset is provided
          // Since Lottie animations need asset path or URL, we provide a placeholder container
          SizedBox(
            height: 250,
            child: Image.asset(
              state.plan.workoutName.toLowerCase().contains("muscle") ||
                      state.plan.workoutName.toLowerCase().contains("strength")
                  ? 'assets/images/ai_coach_advanced.png'
                  : state.plan.workoutName.toLowerCase().contains("hiit") ||
                        state.plan.workoutName.toLowerCase().contains(
                          "weight",
                        ) ||
                        state.plan.workoutName.toLowerCase().contains("fat")
                  ? 'assets/images/male_ai_coach.png'
                  : 'assets/images/ai_agent.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.fitness_center,
                size: 100,
                color: Color(0xFFFF8C00),
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            "Get Ready to Crush It!",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Follow AI Coach instructions closely. Make sure you're hydrated and warmed up.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            "First Exercise:\n${state.currentExercise.name}",
            style: const TextStyle(
              fontSize: 20,
              color: Color(0xFFFF8C00),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getExerciseImageUrl(String name) {
    name = name.toLowerCase();
    if (name.contains("push"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Push-Up.gif';
    if (name.contains("squat"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/SQUAT.gif';
    if (name.contains("plank"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Plank.gif';
    if (name.contains("jack"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Jumping-Jacks.gif';
    if (name.contains("lunge"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Lunge.gif';
    if (name.contains("burpee"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Burpee.gif';
    if (name.contains("pull"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Pull-up.gif';
    if (name.contains("crunch") || name.contains("sit"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Crunch.gif';
    if (name.contains("curl"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Dumbbell-Curl.gif';
    if (name.contains("dip"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Triceps-Dips.gif';
    if (name.contains("mountain") || name.contains("climber"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Mountain-Climber.gif';
    if (name.contains("high knee"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/High-Knee-Run.gif';
    if (name.contains("leg raise"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Leg-Raise.gif';
    if (name.contains("deadlift"))
      return 'https://fitnessprogramer.com/wp-content/uploads/2021/02/Barbell-Deadlift.gif';

    // Fallback generic workout image
    return 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=800&auto=format&fit=crop';
  }

  Widget _buildActiveExercise(
    WorkoutSessionLoaded state,
    ExerciseItem exercise,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Exercise Image / GIF
        Container(
          height: 150,
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.network(
            _getExerciseImageUrl(exercise.name),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const Icon(
              Icons.fitness_center,
              size: 80,
              color: Color(0xFFFF8C00),
            ),
          ),
        ),
        // Pulsing Circle for active rep tracking
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFF8C00), width: 4),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF8C00).withOpacity(0.2),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${exercise.reps}",
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  "REPS",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white54,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 40),
        Text(
          exercise.name,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          "Set ${state.setsCompletedForCurrent + 1} of ${exercise.sets}",
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFFFF8C00),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildRestTimer(WorkoutSessionLoaded state) {
    int maxRest = state.currentExercise.restSeconds;
    if (state.setsCompletedForCurrent == 0 && state.currentExerciseIndex > 0) {
      maxRest =
          state.plan.exercises[state.currentExerciseIndex - 1].restSeconds;
    }
    if (maxRest <= 0) maxRest = 1; // Prevent division by zero

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "REST",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white54,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 20),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                value: state.restTimeRemaining / maxRest,
                strokeWidth: 8,
                backgroundColor: Colors.grey[800],
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.greenAccent,
                ),
              ),
            ),
            Text(
              _formatTime(state.restTimeRemaining),
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        Text(
          "Next: ${state.currentExercise.name}",
          style: const TextStyle(fontSize: 20, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildStatPill(IconData icon, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFFF8C00), size: 18),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 12),
              Icon(icon, color: color),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showExitDialog(BuildContext context, WorkoutSessionLoaded state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          "End Workout?",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "Are you sure you want to end this session? Progress won't be saved if you leave now.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // close screen
            },
            child: const Text(
              "END SESSION",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
