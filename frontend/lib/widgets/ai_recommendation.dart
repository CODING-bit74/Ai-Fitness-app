import 'package:flutter/material.dart';
import '../screens/ai_coach_screen.dart';

class AIRecommendation extends StatelessWidget {
  final String text;
  final Map<String, dynamic>? coachData;
  final int aiCredits;
  final String currentPlan;

  const AIRecommendation({
    super.key,
    required this.text,
    this.coachData,
    this.aiCredits = 0,
    this.currentPlan = 'free_15',
  });

  @override
  Widget build(BuildContext context) {
    final coachId = coachData?['id'] ?? 'veer';
    final coachName = coachData?['name'] ?? 'AI Agent';
    final coachColor = coachId == 'daksha'
        ? const Color(0xFF00F2FF)
        : (coachId == 'shanti'
              ? Colors.purple
              : (coachId == 'vikram' ? Colors.red : const Color(0xFFFF8C00)));

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: coachColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: coachColor.withValues(alpha: 0.05),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundImage: coachId == 'daksha'
                    ? const AssetImage('assets/images/ai_agent.png')
                    : (coachId == 'shanti'
                          ? const AssetImage('assets/images/coach_aura.png')
                          : (coachId == 'vikram'
                                ? const AssetImage(
                                    'assets/images/coach_titan.png',
                                  )
                                : const AssetImage(
                                    'assets/images/coach_jax.png',
                                  ))),
                backgroundColor: Colors.black,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Recommendation by $coachName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Direct to subscription screen if clicked
                  if (aiCredits == 0) {
                    Navigator.pushNamed(context, '/subscription');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: aiCredits == 0
                        ? Colors.red.withOpacity(0.1)
                        : coachColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: aiCredits == 0
                          ? Colors.red.withOpacity(0.3)
                          : coachColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        aiCredits == 0
                            ? Icons.warning_amber_rounded
                            : (currentPlan == 'free_15'
                                  ? Icons.card_giftcard
                                  : Icons.bolt),
                        color: aiCredits == 0 ? Colors.redAccent : coachColor,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        aiCredits == 0
                            ? 'Upgrade Plan'
                            : (currentPlan == 'free_15'
                                  ? 'Free offer'
                                  : '$aiCredits Credits'),
                        style: TextStyle(
                          color: aiCredits == 0 ? Colors.redAccent : coachColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const AICoachScreen(initialVoiceMode: false),
                      ),
                    );
                  },
                  child: _buildButton(
                    'Ask AI',
                    Icons.chat_bubble_outline,
                    Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const AICoachScreen(initialVoiceMode: true),
                      ),
                    );
                  },
                  child: _buildButton(
                    'Voice',
                    Icons.mic_none,
                    coachColor,
                    isPrimary: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    String label,
    IconData icon,
    Color color, {
    bool isPrimary = false,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: isPrimary ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        border: isPrimary
            ? null
            : Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isPrimary ? Colors.black : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, color: isPrimary ? Colors.black : Colors.white, size: 18),
        ],
      ),
    );
  }
}
