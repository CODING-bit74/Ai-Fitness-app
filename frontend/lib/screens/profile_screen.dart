import 'package:flutter/material.dart';
import '../widgets/profile/profile_header_top.dart';
import '../widgets/profile/profile_stats_row.dart';
import '../widgets/profile/body_stats_grid.dart';
import '../widgets/profile/fitness_goal_card.dart';
import '../widgets/profile/ai_coach_mini_card.dart';
import '../widgets/profile/profile_achievements.dart';
import '../widgets/profile/account_settings_list.dart';
import '../widgets/profile/logout_button.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onProfileUpdated;
  const ProfileScreen({super.key, this.onProfileUpdated});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final data = await ApiService.getProfile();
      if (mounted) {
        setState(() {
          _userData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D0D0D),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchProfile,
          color: const Color(0xFFFF8C00),
          backgroundColor: const Color(0xFF1A1A1A),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                ProfileHeaderTop(
                  userData: _userData,
                  onProfileUpdated: (newData) {
                    setState(() {
                      _userData = newData;
                    });
                    widget.onProfileUpdated?.call();
                  },
                ),
                const SizedBox(height: 32),
                const SizedBox(height: 32),
                ProfileStatsRow(userData: _userData),
                const SizedBox(height: 32),
                BodyStatsGrid(userData: _userData),
                const SizedBox(height: 32),
                FitnessGoalCard(userData: _userData),
                const SizedBox(height: 32),
                AiCoachMiniCard(userData: _userData, onRefresh: _fetchProfile),
                const SizedBox(height: 32),
                ProfileAchievements(
                  unlockedAchievements: List<String>.from(
                    _userData?['unlocked_achievements'] ?? [],
                  ),
                ),
                const SizedBox(height: 32),
                AccountSettingsList(
                  userData: _userData,
                  onProfileUpdated: (newData) {
                    setState(() => _userData = newData);
                    widget.onProfileUpdated?.call();
                    _fetchProfile();
                  },
                ),
                const SizedBox(height: 40),
                const LogoutButton(),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
