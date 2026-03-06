// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsTitle => 'Settings';

  @override
  String get accountSection => 'Account';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get privacySettings => 'Privacy Settings';

  @override
  String get preferencesSection => 'Preferences';

  @override
  String get unitsTitle => 'Units';

  @override
  String get languageTitle => 'Language';

  @override
  String get notificationsSection => 'Notifications';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get emailAlerts => 'Email Alerts';

  @override
  String get supportSection => 'Support';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get logout => 'Logout';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountTitle => 'Delete Account?';

  @override
  String get deleteAccountWarning =>
      'This action is permanent and will delete all your fitness data, history, and active plans.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get connectedDevicesTitle => 'Connected Devices';

  @override
  String get connectedDevicesSubtitle =>
      'Sync your workouts, steps, and biometrics automatically by connecting your favorite health platforms.';

  @override
  String get availableIntegrations => 'AVAILABLE INTEGRATIONS';

  @override
  String get appleHealthOnlyOnIos =>
      'Apple Health is only available on iOS devices.';

  @override
  String successfullyConnected(String deviceName) {
    return 'Successfully connected to $deviceName';
  }

  @override
  String permissionDenied(String deviceName) {
    return 'Permission denied for $deviceName';
  }

  @override
  String get errorConnecting => 'Error connecting to health platform';
}
