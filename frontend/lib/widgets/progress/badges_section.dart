import 'package:flutter/material.dart';

class BadgesSection extends StatelessWidget {
  final List<dynamic> badges;

  const BadgesSection({super.key, required this.badges});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Badges',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: badges.map((badge) {
              return _buildBadgeCircle(
                badge['name'] ?? 'Badge',
                _getIconData(badge['icon'] ?? 'stars'),
                _getColor(badge['id'] ?? ''),
                badge['earned'] ?? false,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'wb_sunny':
        return Icons.wb_sunny;
      case 'directions_run':
        return Icons.directions_run;
      case 'auto_awesome':
        return Icons.auto_awesome;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'trending_down':
        return Icons.trending_down;
      default:
        return Icons.stars;
    }
  }

  Color _getColor(String id) {
    switch (id) {
      case 'early_bird':
        return const Color(0xFFFF8C00);
      case 'marathon':
        return Colors.blue;
      case 'consistency':
        return const Color(0xFFFF8C00);
      case 'heavy_lifter':
        return Colors.redAccent;
      case 'weight_loss':
        return Colors.greenAccent;
      default:
        return const Color(0xFFFF8C00);
    }
  }

  Widget _buildBadgeCircle(
    String label,
    IconData icon,
    Color color,
    bool isUnlocked,
  ) {
    return Container(
      margin: const EdgeInsets.only(right: 20),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
              border: Border.all(
                color: isUnlocked
                    ? color.withOpacity(0.3)
                    : Colors.white.withOpacity(0.05),
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: isUnlocked ? color : Colors.white.withOpacity(0.2),
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isUnlocked ? Colors.white : Colors.white.withOpacity(0.3),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
