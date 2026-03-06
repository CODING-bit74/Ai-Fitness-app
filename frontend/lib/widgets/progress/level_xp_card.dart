import 'package:flutter/material.dart';

class LevelXpCard extends StatelessWidget {
  final int level;
  final int currentXp;
  final int maxXp;

  const LevelXpCard({
    super.key,
    required this.level,
    required this.currentXp,
    required this.maxXp,
  });

  @override
  Widget build(BuildContext context) {
    double progress = (currentXp / maxXp).clamp(0.0, 1.0);
    int nextLevel = level + 1;
    int xpRemaining = maxXp - currentXp;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildLevelIndicator(level),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getRankTitle(level),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$currentXp / $maxXp XP to Level $nextLevel',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFF2D3238),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFFF8C00),
              ),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFooterStat(
                'XP Progress',
                Icons.trending_up,
                const Color(0xFFFF8C00),
              ),
              _buildFooterStat(
                '$xpRemaining XP needed',
                Icons.bolt,
                const Color(0xFFFF8C00),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelIndicator(int level) {
    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFFF8C00).withOpacity(0.3),
          width: 4,
        ),
        gradient: const RadialGradient(
          colors: [Color(0xFFFF8C00), Color(0xFFB36200)],
        ),
      ),
      child: Center(
        child: Text(
          '$level',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  String _getRankTitle(int level) {
    if (level < 5) return 'Fitness Novice';
    if (level < 15) return 'Active Explorer';
    if (level < 25) return 'Fitness Enthusiast';
    if (level < 50) return 'Dedicated Athlete';
    return 'Elite Warrior';
  }

  Widget _buildFooterStat(String text, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
