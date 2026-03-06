import 'package:flutter/material.dart';
import '../../screens/notification_screen.dart';
import '../../screens/settings_screen.dart';
import '../../services/api_service.dart';

class ProfileHeaderTop extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final Function(Map<String, dynamic>)? onProfileUpdated;

  const ProfileHeaderTop({super.key, this.userData, this.onProfileUpdated});

  @override
  State<ProfileHeaderTop> createState() => _ProfileHeaderTopState();
}

class _ProfileHeaderTopState extends State<ProfileHeaderTop> {
  bool _isGenerating = false;

  Future<void> _changeAvatar() async {
    setState(() => _isGenerating = true);
    try {
      final updatedUser = await ApiService.generateAvatar();
      if (mounted) {
        widget.onProfileUpdated?.call(updatedUser);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avatar updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update avatar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String name = widget.userData?['name'] ?? 'User';
    final int level = widget.userData?['level'] ?? 1;
    final String bio =
        widget.userData?['bio'] ??
        'AI Fitness Enthusiast | Pushing boundaries every day.';
    String? avatarUrl = widget.userData?['avatar_url'];

    if (avatarUrl != null && avatarUrl.startsWith('/')) {
      avatarUrl = '${ApiService.baseUrl}$avatarUrl';
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                child: _buildRoundIcon(Icons.settings_outlined),
              ),
              const Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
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
                child: _buildRoundIcon(Icons.notifications_none),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFF8C00), width: 4),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF8C00).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black,
                  backgroundImage: avatarUrl != null
                      ? NetworkImage(avatarUrl)
                      : NetworkImage(
                              'https://api.dicebear.com/7.x/avataaars/png?seed=$name',
                            )
                            as ImageProvider,
                  child: _isGenerating
                      ? const CircularProgressIndicator(
                          color: Color(0xFFFF8C00),
                          strokeWidth: 2,
                        )
                      : null,
                ),
              ),
            ),
            Positioned(
              bottom: 5,
              right: 5,
              child: GestureDetector(
                onTap: _isGenerating ? null : _changeAvatar,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF8C00),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, color: Colors.black, size: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2A1F14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Level $level',
            style: const TextStyle(
              color: Color(0xFFFF8C00),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Text(
            bio,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoundIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }
}
