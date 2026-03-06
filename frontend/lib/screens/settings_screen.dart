import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/settings/settings_tile.dart';
import '../widgets/settings/settings_group.dart';
import '../services/api_service.dart';
import '../providers/locale_provider.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'settings/change_password_screen.dart';
import 'settings/privacy_settings_screen.dart';
import 'settings/terms_of_service_screen.dart';
import 'help_support_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailAlerts = false;
  String _units = 'Metric';
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final data = await ApiService.getProfile();
      setState(() {
        _userData = data;
        _pushNotifications = data['push_notifications'] ?? true;
        _emailAlerts = data['email_alerts'] ?? false;
        _units = data['units'] ?? 'Metric';
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    // Optimistic UI Update
    final oldPush = _pushNotifications;
    final oldEmail = _emailAlerts;
    final oldUnits = _units;

    setState(() {
      if (key == 'push_notifications') _pushNotifications = value;
      if (key == 'email_alerts') _emailAlerts = value;
      if (key == 'units') _units = value;
    });

    try {
      if (key == 'push_notifications' && value == true) {
        final status = await Permission.notification.request();
        if (!status.isGranted) {
          // Revert if permission denied
          setState(() => _pushNotifications = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notification permission denied')),
            );
          }
          return;
        }
      }

      await ApiService.updateProfile({key: value});
      // Don't reload everything, just rely on local state or sync if needed
    } catch (e) {
      // Revert on error
      if (mounted) {
        setState(() {
          _pushNotifications = oldPush;
          _emailAlerts = oldEmail;
          _units = oldUnits;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update: $e')));
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          'Delete Account?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This action is permanent and will delete all your fitness data, history, and active plans.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white38),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Logic for account deletion would go here (Backend endpoint needed)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account deletion requested.')),
      );
    }
  }

  void _showUnitsPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Select Units',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                title: const Text(
                  'Metric (kg, cm)',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: _units == 'Metric'
                    ? const Icon(Icons.check, color: Color(0xFFFF8C00))
                    : null,
                onTap: () {
                  _updateSetting('units', 'Metric');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text(
                  'Imperial (lbs, in)',
                  style: TextStyle(color: Colors.white),
                ),
                trailing: _units == 'Imperial'
                    ? const Icon(Icons.check, color: Color(0xFFFF8C00))
                    : null,
                onTap: () {
                  _updateSetting('units', 'Imperial');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguagePicker() {
    final List<String> availableLanguages = ['English', 'Hindi'];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Select Language',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...availableLanguages
                  .map(
                    (lang) => ListTile(
                      title: Text(
                        lang,
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing:
                          ref.watch(localeProvider).languageCode ==
                              (lang == 'English' ? 'en' : 'hi')
                          ? const Icon(Icons.check, color: Color(0xFFFF8C00))
                          : null,
                      onTap: () {
                        _updateSetting('settings_language', lang);
                        ref.read(localeProvider.notifier).setLocale(lang);
                        Navigator.pop(context);
                      },
                    ),
                  )
                  .toList(),
            ],
          ),
        );
      },
    );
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
        title: Text(
          AppLocalizations.of(context)!.settingsTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            SettingsGroup(
              title: AppLocalizations.of(context)!.accountSection,
              items: [
                SettingsTile(
                  icon: Icons.person_outline,
                  title: AppLocalizations.of(context)!.editProfile,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProfileScreen(
                          userData: _userData,
                          onProfileUpdated: (newData) =>
                              setState(() => _userData = newData),
                        ),
                      ),
                    );
                  },
                ),
                SettingsTile(
                  icon: Icons.lock_outline,
                  title: AppLocalizations.of(context)!.changePassword,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),
                SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: AppLocalizations.of(context)!.privacySettings,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PrivacySettingsScreen(userData: _userData),
                      ),
                    );
                  },
                ),
              ],
            ),
            SettingsGroup(
              title: AppLocalizations.of(context)!.preferencesSection,
              items: [
                SettingsTile(
                  icon: Icons.straighten,
                  title: AppLocalizations.of(context)!.unitsTitle,
                  trailing: Text(
                    _units,
                    style: const TextStyle(
                      color: Color(0xFFFF8C00),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: _showUnitsPicker,
                ),
                SettingsTile(
                  icon: Icons.language,
                  title: AppLocalizations.of(context)!.languageTitle,
                  trailing: Text(
                    ref.watch(localeProvider).languageCode == 'en'
                        ? 'English'
                        : 'Hindi',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  onTap: _showLanguagePicker,
                ),
              ],
            ),
            SettingsGroup(
              title: AppLocalizations.of(context)!.notificationsSection,
              items: [
                SettingsTile(
                  icon: Icons.notifications_none,
                  title: AppLocalizations.of(context)!.pushNotifications,
                  trailing: Switch(
                    value: _pushNotifications,
                    activeColor: const Color(0xFFFF8C00),
                    onChanged: (val) =>
                        _updateSetting('push_notifications', val),
                  ),
                ),
                SettingsTile(
                  icon: Icons.mail_outline,
                  title: AppLocalizations.of(context)!.emailAlerts,
                  trailing: Switch(
                    value: _emailAlerts,
                    activeColor: const Color(0xFFFF8C00),
                    onChanged: (val) => _updateSetting('email_alerts', val),
                  ),
                ),
              ],
            ),
            SettingsGroup(
              title: AppLocalizations.of(context)!.supportSection,
              items: [
                SettingsTile(
                  icon: Icons.help_outline,
                  title: AppLocalizations.of(context)!.helpCenter,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HelpSupportScreen(),
                      ),
                    );
                  },
                ),
                SettingsTile(
                  icon: Icons.description_outlined,
                  title: AppLocalizations.of(context)!.termsOfService,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TermsOfServiceScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LogoutTile(
                onTap: () async {
                  await ApiService.removeToken();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextButton(
                onPressed: _confirmDeleteAccount,
                child: const Text(
                  'Delete Account',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'FitAI Version 1.0.2',
              style: TextStyle(
                color: Colors.white.withOpacity(0.1),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class LogoutTile extends StatelessWidget {
  final VoidCallback onTap;
  const LogoutTile({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF131313),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.1)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.logout, color: Colors.red, size: 20),
        ),
        title: Text(
          AppLocalizations.of(context)!.logout,
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Colors.red.withOpacity(0.2),
          size: 20,
        ),
      ),
    );
  }
}
