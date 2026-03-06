import 'package:flutter/material.dart';
import '../../screens/edit_profile_screen.dart';
import '../../screens/subscription_screen.dart';
import '../../screens/connected_devices_screen.dart';
import '../../screens/help_support_screen.dart';

class AccountSettingsList extends StatelessWidget {
  final Map<String, dynamic>? userData;
  final Function(Map<String, dynamic>)? onProfileUpdated;

  const AccountSettingsList({super.key, this.userData, this.onProfileUpdated});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACCOUNT SETTINGS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          _buildSettingsTile(
            context,
            Icons.person_outline,
            'Edit Profile',
            null,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(
                    userData: userData,
                    onProfileUpdated: onProfileUpdated,
                  ),
                ),
              );
            },
          ),
          _buildSettingsTile(
            context,
            Icons.account_balance_wallet_outlined,
            'Subscription & Billing',
            _getPlanText(userData?['current_plan']),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SubscriptionScreen(),
                ),
              );
            },
            isPlanTile: true,
            planId: userData?['current_plan'],
          ),
          _buildSettingsTile(
            context,
            Icons.show_chart,
            'Connected Devices',
            'Apple Watch, Health Kit',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ConnectedDevicesScreen(),
                ),
              );
            },
          ),
          _buildSettingsTile(
            context,
            Icons.help_outline,
            'Help & Support',
            null,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HelpSupportScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _getPlanText(String? planId) {
    if (planId == 'pro_250') return 'Pro Plan Active';
    if (planId == 'elite_yearly') return 'Elite Plan Active';
    return 'Free Pack Active';
  }

  Widget _buildSettingsTile(
    BuildContext context,
    IconData icon,
    String title,
    String? subtitle, {
    VoidCallback? onTap,
    bool isPlanTile = false,
    String? planId,
  }) {
    Color subtitleColor = Colors.white.withOpacity(0.3);
    if (isPlanTile) {
      if (planId == 'pro_250') {
        subtitleColor = const Color(0xFFFF8C00);
      } else if (planId == 'elite_yearly') {
        subtitleColor = Colors.purpleAccent;
      } else {
        subtitleColor = Colors.grey;
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF131313),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.blueGrey[400], size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 12,
                        fontWeight: isPlanTile
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.2)),
          ],
        ),
      ),
    );
  }
}
