import 'package:flutter/material.dart';

class AnalyticsGrid extends StatelessWidget {
  final Map<String, dynamic> analytics;

  const AnalyticsGrid({super.key, required this.analytics});

  @override
  Widget build(BuildContext context) {
    final calories = analytics['calories']?['total'] ?? 0;
    final steps = analytics['steps']?['total'] ?? 0;
    final hr = analytics['heart_rate']?['avg'] ?? 72;

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildAnalyticCard(
          'Calories',
          '$calories',
          Icons.local_fire_department,
          const Color(0xFFFF8C00),
        ),
        _buildAnalyticCard(
          'Steps',
          '$steps',
          Icons.directions_walk,
          Colors.blue,
        ),
        _buildAnalyticCard('Hr Avg', '$hr', Icons.favorite, Colors.redAccent),
      ],
    );
  }

  Widget _buildAnalyticCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
