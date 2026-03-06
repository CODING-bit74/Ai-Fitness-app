import 'package:flutter/material.dart';

class ProfileStatsRow extends StatelessWidget {
  final Map<String, dynamic>? userData;
  const ProfileStatsRow({super.key, this.userData});

  @override
  Widget build(BuildContext context) {
    final stats = userData?['stats'] ?? {};
    final int workouts = stats['workout_count'] ?? 0;
    final int calories = stats['total_calories'] ?? 0;
    final int streak = stats['streak'] ?? 0;

    String formatCalories(int cals) {
      if (cals >= 1000) {
        return '${(cals / 1000).toStringAsFixed(1)}k';
      }
      return '$cals';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('$workouts', 'WORKOUTS')),
          const SizedBox(width: 12),
          Expanded(child: _buildStatCard(formatCalories(calories), 'CALORIES')),
          const SizedBox(width: 12),
          Expanded(child: _buildStatCard('$streak', 'DAY STREAK')),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF131313),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFFF8C00),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
