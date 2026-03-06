import 'package:flutter/material.dart';

enum NotificationType { achievement, reminder, insight }

class NotificationTile extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final NotificationType type;
  final bool isUnread;
  final VoidCallback onDelete;

  const NotificationTile({
    super.key,
    required this.title,
    required this.description,
    required this.time,
    required this.type,
    required this.isUnread,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(title + time),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnread ? const Color(0xFF1A1A1A) : const Color(0xFF131313),
          borderRadius: BorderRadius.circular(20),
          border: isUnread
              ? Border.all(color: const Color(0xFFFF8C00).withOpacity(0.1))
              : Border.all(color: Colors.white.withOpacity(0.02)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIcon(),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isUnread
                              ? Colors.white
                              : Colors.white.withOpacity(0.6),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF8C00),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    time,
                    style: TextStyle(
                      color: const Color(0xFFFF8C00).withOpacity(0.5),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    IconData iconData;
    Color iconColor;

    switch (type) {
      case NotificationType.achievement:
        iconData = Icons.emoji_events_outlined;
        iconColor = Colors.amber;
        break;
      case NotificationType.reminder:
        iconData = Icons.alarm;
        iconColor = Colors.blue;
        break;
      case NotificationType.insight:
        iconData = Icons.psychology_outlined;
        iconColor = const Color(0xFFFF8C00);
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(iconData, color: iconColor, size: 22),
    );
  }
}
