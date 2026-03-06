import 'package:flutter/material.dart';

class StatsSection extends StatelessWidget {
  final int calories;
  final int steps;
  final int heartRate;

  const StatsSection({
    super.key,
    required this.calories,
    required this.steps,
    required this.heartRate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildStatCard(
          'Calories',
          '$calories',
          'kcal',
          Icons.local_fire_department,
          const Color(0xFFFF8C00),
        ),
        _buildStatCard(
          'Steps',
          '$steps',
          '',
          Icons.directions_run,
          const Color(0xFF2196F3),
        ),
        _buildStatCard(
          'Heart',
          '$heartRate',
          'bpm',
          Icons.favorite,
          const Color(0xFFF44336),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    String unit,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            unit.isEmpty ? label : unit,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
