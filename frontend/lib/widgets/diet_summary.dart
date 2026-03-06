import 'package:flutter/material.dart';

class DietSummary extends StatelessWidget {
  final int consumed;
  final int goal;
  final int protein;
  final int carbs;
  final int fat;
  final int consumedProtein;
  final int consumedCarbs;
  final int consumedFats;

  const DietSummary({
    super.key,
    required this.consumed,
    required this.goal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.consumedProtein = 0,
    this.consumedCarbs = 0,
    this.consumedFats = 0,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = (consumed / goal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '$consumed ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: '/ $goal kcal',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'Calories Consumed',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              CircularProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withOpacity(0.05),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFFFF8C00),
                ),
                strokeWidth: 8,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMacroInfo(
                'Protein',
                '${consumedProtein}g / ${protein}g',
                Colors.red,
              ),
              _buildMacroInfo(
                'Carbs',
                '${consumedCarbs}g / ${carbs}g',
                Colors.blue,
              ),
              _buildMacroInfo(
                'Fat',
                '${consumedFats}g / ${fat}g',
                Colors.yellow,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFFF8C00),
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroInfo(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        const SizedBox(height: 4),
        Container(width: 30, height: 3, color: color),
      ],
    );
  }
}
