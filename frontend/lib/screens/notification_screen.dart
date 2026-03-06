import 'package:flutter/material.dart';
import '../widgets/notifications/notification_tile.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<List<dynamic>> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _refreshNotifications();
  }

  void _refreshNotifications() {
    setState(() {
      _notificationsFuture = ApiService.getNotifications();
    });
  }

  Future<void> _markAllRead() async {
    try {
      await ApiService.markAllNotificationsRead();
      _refreshNotifications();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _handleDelete(String id) async {
    try {
      await ApiService.deleteNotification(id);
      _refreshNotifications();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text(
              'Mark all as read',
              style: TextStyle(
                color: Color(0xFFFF8C00),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshNotifications(),
        color: const Color(0xFFFF8C00),
        child: FutureBuilder<List<dynamic>>(
          future: _notificationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.white54),
                ),
              );
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyState();
            }

            final notifications = snapshot.data!;

            // Organize by category
            final now = DateTime.now();
            final today = notifications.where((n) {
              final dt = DateTime.parse(n['created_at']).toLocal();
              return dt.year == now.year &&
                  dt.month == now.month &&
                  dt.day == now.day;
            }).toList();

            final yesterday = notifications.where((n) {
              final dt = DateTime.parse(n['created_at']).toLocal();
              final yest = now.subtract(const Duration(days: 1));
              return dt.year == yest.year &&
                  dt.month == yest.month &&
                  dt.day == yest.day;
            }).toList();

            final earlier = notifications.where((n) {
              final dt = DateTime.parse(n['created_at']).toLocal();
              final yest = now.subtract(const Duration(days: 1));
              return dt.isBefore(DateTime(yest.year, yest.month, yest.day));
            }).toList();

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              children: [
                if (today.isNotEmpty) ...[
                  _buildSectionHeader('Today'),
                  ...today.map((n) => _buildTile(n)),
                ],
                if (yesterday.isNotEmpty) ...[
                  _buildSectionHeader('Yesterday'),
                  ...yesterday.map((n) => _buildTile(n)),
                ],
                if (earlier.isNotEmpty) ...[
                  _buildSectionHeader('Earlier'),
                  ...earlier.map((n) => _buildTile(n)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withOpacity(0.3),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTile(dynamic n) {
    return NotificationTile(
      title: n['title'],
      description: n['message'],
      time: _formatTime(n['created_at']),
      type: _getLegacyType(n['type']),
      isUnread: n['is_unread'],
      onDelete: () => _handleDelete(n['id']),
    );
  }

  NotificationType _getLegacyType(String type) {
    switch (type) {
      case 'achievement':
        return NotificationType.achievement;
      case 'reminder':
        return NotificationType.reminder;
      case 'insight':
        return NotificationType.insight;
      case 'level_up':
        return NotificationType.achievement;
      default:
        return NotificationType.insight;
    }
  }

  String _formatTime(String isoString) {
    final dt = DateTime.parse(isoString).toLocal();
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM dd').format(dt);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            color: Colors.white.withOpacity(0.1),
            size: 80,
          ),
          const SizedBox(height: 20),
          Text(
            'All caught up!',
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No new notifications for now.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.2),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
