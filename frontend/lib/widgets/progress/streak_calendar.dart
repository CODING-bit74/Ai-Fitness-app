import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StreakCalendar extends StatelessWidget {
  final List<String> streakDays;

  const StreakCalendar({super.key, required this.streakDays});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekStarting = now.subtract(Duration(days: now.weekday - 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weekly Activity',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final date = weekStarting.add(Duration(days: index));
              final dateKey = DateFormat('yyyy-MM-dd').format(date);
              final isToday = dateKey == DateFormat('yyyy-MM-dd').format(now);
              final isCompleted = streakDays.contains(dateKey);

              return Column(
                children: [
                  Text(
                    DateFormat('E').format(date)[0],
                    style: TextStyle(
                      color: isToday
                          ? const Color(0xFFFF8C00)
                          : Colors.white.withOpacity(0.4),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFFFF8C00).withOpacity(0.2)
                          : Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                      border: isCompleted
                          ? Border.all(
                              color: const Color(0xFFFF8C00),
                              width: 1.5,
                            )
                          : null,
                      boxShadow: isCompleted
                          ? [
                              BoxShadow(
                                color: const Color(0xFFFF8C00).withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: isCompleted
                        ? const Icon(
                            Icons.check,
                            color: Color(0xFFFF8C00),
                            size: 16,
                          )
                        : null,
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
