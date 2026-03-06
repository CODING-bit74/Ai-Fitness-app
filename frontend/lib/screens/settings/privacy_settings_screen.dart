import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class PrivacySettingsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const PrivacySettingsScreen({super.key, this.userData});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _shareActivity = true;
  bool _showProgress = true;
  bool _personalizedAds = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // In a real app, these would come from userData preferences
    _shareActivity = widget.userData?['share_activity'] ?? true;
    _showProgress = widget.userData?['show_progress_publicly'] ?? false;
    _personalizedAds = widget.userData?['personalized_ads'] ?? false;
  }

  Future<void> _updatePrivacy(String key, bool value) async {
    setState(() => _isSaving = true);
    try {
      // Live update with backend API
      await ApiService.updateProfile({key: value});
      setState(() {
        if (key == 'share_activity') _shareActivity = value;
        if (key == 'show_progress_publicly') _showProgress = value;
        if (key == 'personalized_ads') _personalizedAds = value;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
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
          'Privacy Settings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          if (_isSaving)
            const LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              color: Color(0xFFFF8C00),
              minHeight: 2,
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    'Public Profile',
                    'Control what others see when they visit your profile.',
                    [
                      _buildSwitchTile(
                        'Share Activity Feed',
                        'Allow followers to see your recent workouts.',
                        _shareActivity,
                        (v) => _updatePrivacy('share_activity', v),
                      ),
                      _buildSwitchTile(
                        'Public Progress',
                        'Show your weight and goal progress to others.',
                        _showProgress,
                        (v) => _updatePrivacy('show_progress_publicly', v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildSection(
                    'Data & Personalization',
                    'Manage how we use your data to improve your experience.',
                    [
                      _buildSwitchTile(
                        'Personalized Insights',
                        'Use my biometric data for better AI recommendations.',
                        true,
                        (v) {},
                        enabled: false,
                      ),
                      _buildSwitchTile(
                        'Marketing Alerts',
                        'Receive news about new features and offers.',
                        _personalizedAds,
                        (v) => _updatePrivacy('personalized_ads', v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  Center(
                    child: Text(
                      'Your data is encrypted and never shared with third parties.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.2),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String subtitle, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.white38, fontSize: 13),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF131313),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged, {
    bool enabled = true,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text(
        title,
        style: TextStyle(
          color: enabled ? Colors.white : Colors.white38,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.white30, fontSize: 12),
      ),
      trailing: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: const Color(0xFFFF8C00),
      ),
    );
  }
}
