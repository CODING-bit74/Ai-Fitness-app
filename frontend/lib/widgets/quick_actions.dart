import 'package:flutter/material.dart';
import '../screens/ai_coach_screen.dart';
import '../screens/ai_body_analysis_screen.dart';
import '../screens/nutrition_scanner_screen.dart';
import '../screens/workout_screen.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback? onStartWorkout;
  final VoidCallback? onAskAI;
  final Map<String, dynamic>? coachData;

  const QuickActions({
    super.key,
    this.onStartWorkout,
    this.onAskAI,
    this.coachData,
  });

  @override
  Widget build(BuildContext context) {
    final coachId = coachData?['id'] ?? 'veer';
    final coachColor = coachId == 'daksha'
        ? const Color(0xFF00F2FF)
        : (coachId == 'shanti'
              ? Colors.purple
              : (coachId == 'vikram' ? Colors.red : const Color(0xFFFF8C00)));

    final coachAvatar = coachId == 'daksha'
        ? 'assets/images/ai_agent.png'
        : (coachId == 'shanti'
              ? 'assets/images/coach_aura.png'
              : (coachId == 'vikram'
                    ? 'assets/images/coach_titan.png'
                    : 'assets/images/coach_jax.png'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: [
            _buildActionItem(
              context,
              'AI Camera',
              Icons.camera_alt_outlined,
              coachColor, // Set to coach color for consistency
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AiBodyAnalysisScreen(),
                  ),
                );
              },
            ),
            _buildActionItem(
              context,
              'Scan Food',
              Icons.restaurant_outlined,
              Colors.green,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const NutritionScannerScreen(),
                  ),
                );
              },
            ),
            _buildActionItem(
              context,
              'Start Workout',
              Icons.fitness_center_outlined,
              Colors.blue,
              onTap: () {
                if (onStartWorkout != null) {
                  onStartWorkout!();
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const WorkoutScreen(),
                    ),
                  );
                }
              },
            ),
            _buildActionItem(
              context,
              'Ask AI',
              Icons.auto_awesome_outlined,
              coachColor,
              imageAsset: coachAvatar,
              onTap: () {
                if (onAskAI != null) {
                  onAskAI!();
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AICoachScreen(),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionItem(
    BuildContext context,
    String label,
    IconData icon,
    Color color, {
    String? imageAsset,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageAsset != null)
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(imageAsset, fit: BoxFit.cover),
                ),
              )
            else
              Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
