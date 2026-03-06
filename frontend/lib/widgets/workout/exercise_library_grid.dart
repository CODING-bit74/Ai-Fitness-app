import 'package:flutter/material.dart';

class ExerciseLibraryGrid extends StatelessWidget {
  final List<dynamic> stats;
  final Function(String category)? onTap;

  const ExerciseLibraryGrid({super.key, required this.stats, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exercise Library',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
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
          childAspectRatio: 1.2,
          children: stats.map((stat) {
            final colorMap = {
              'blue': Colors.blue,
              'redAccent': Colors.redAccent,
              'orange': Colors.orange,
              'green': Colors.green,
            };

            final iconMap = {
              'fitness_center': Icons.fitness_center,
              'favorite': Icons.favorite,
              'bolt': Icons.bolt,
              'self_improvement': Icons.self_improvement,
            };

            return GestureDetector(
              onTap: () => onTap?.call(stat['title'] ?? ''),
              child: _buildLibraryCard(
                stat['title'] ?? '',
                stat['count'] ?? '',
                iconMap[stat['icon']] ?? Icons.category,
                colorMap[stat['color']] ?? Colors.grey,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLibraryCard(
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                count,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
