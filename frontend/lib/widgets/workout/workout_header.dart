import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../screens/notification_screen.dart';

class WorkoutHeader extends StatelessWidget {
  const WorkoutHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Workouts',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildCalendarStrip(),
      ],
    );
  }

  Widget _buildCalendarStrip() {
    final now = DateTime.now();
    final weekDays = List.generate(7, (index) {
      return now
          .subtract(Duration(days: now.weekday - 1))
          .add(Duration(days: index));
    });

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: weekDays.map((date) {
        final isToday =
            date.day == now.day &&
            date.month == now.month &&
            date.year == now.year;
        final dayName = DateFormat('E').format(date)[0]; // M, T, W...
        final dayNum = date.day.toString();

        return Container(
          width: 45,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isToday ? const Color(0xFFFF8C00) : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            border: isToday
                ? null
                : Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Text(
                dayName,
                style: TextStyle(
                  color: isToday ? Colors.black : Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dayNum,
                style: TextStyle(
                  color: isToday ? Colors.black : Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
