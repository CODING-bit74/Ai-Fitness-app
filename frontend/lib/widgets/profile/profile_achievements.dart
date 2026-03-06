import 'package:flutter/material.dart';

class ProfileAchievements extends StatelessWidget {
  final List<String> unlockedAchievements;

  const ProfileAchievements({super.key, this.unlockedAchievements = const []});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            'ACHIEVEMENTS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildAchievementBadge(
                Icons.emoji_events,
                'Champion',
                Colors.amber,
                unlockedAchievements.contains('champion'),
              ),
              _buildAchievementBadge(
                Icons.bolt,
                'Fast Learner',
                Colors.blue,
                unlockedAchievements.contains('fast_learner'),
              ),
              _buildAchievementBadge(
                Icons.timer,
                'Early Bird',
                Colors.orange,
                unlockedAchievements.contains('early_bird'),
              ),
              _buildAchievementBadge(
                Icons.workspace_premium,
                'Pro',
                Colors.purple,
                unlockedAchievements.contains('pro'),
              ),
              _buildAchievementBadge(
                Icons.shield,
                'Veteran',
                Colors.green,
                unlockedAchievements.contains('veteran'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementBadge(
    IconData icon,
    String label,
    Color color,
    bool isUnlocked,
  ) {
    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.3,
      child: Container(
        width: 80,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUnlocked
                    ? color.withOpacity(0.1)
                    : Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isUnlocked
                      ? color.withOpacity(0.3)
                      : Colors.transparent,
                ),
              ),
              child: Icon(
                icon,
                color: isUnlocked ? color : Colors.white24,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
