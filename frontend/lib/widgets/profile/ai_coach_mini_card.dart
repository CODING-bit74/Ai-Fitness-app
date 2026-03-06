import 'package:flutter/material.dart';
import '../../screens/coach_selection_screen.dart';

class AiCoachMiniCard extends StatelessWidget {
  final Map<String, dynamic>? userData;
  final VoidCallback? onRefresh;
  const AiCoachMiniCard({super.key, this.userData, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final activeCoach = userData?['active_coach'];
    final bool isCyber = activeCoach?['id'] == 'cyber';
    final Color mainColor = isCyber
        ? const Color(0xFF00F2FF)
        : const Color(0xFFFF8C00);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACTIVE AI COACH',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF131313),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: mainColor.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: mainColor.withOpacity(0.3),
                      width: 1,
                    ),
                    image: DecorationImage(
                      image: AssetImage(
                        activeCoach?['avatar'] ?? 'assets/images/coach_jax.png',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeCoach?['name'] ?? 'AI Coach',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        activeCoach?['role'] ?? 'Elite Performance AI',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final changed = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CoachSelectionScreen(
                          currentCoachId: activeCoach?['id'] ?? 'jax',
                        ),
                      ),
                    );
                    if (changed == true && context.mounted) {
                      onRefresh?.call();
                    }
                  },
                  child: Text(
                    'Change',
                    style: TextStyle(
                      color: mainColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
