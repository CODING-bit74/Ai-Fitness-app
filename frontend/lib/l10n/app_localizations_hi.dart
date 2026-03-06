// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get accountSection => 'खाता';

  @override
  String get editProfile => 'प्रोफ़ाइल संपादित करें';

  @override
  String get changePassword => 'पासवर्ड बदलें';

  @override
  String get privacySettings => 'गोपनीयता सेटिंग्स';

  @override
  String get preferencesSection => 'प्राथमिकताएं';

  @override
  String get unitsTitle => 'इकाइयां';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get notificationsSection => 'सूचनाएं';

  @override
  String get pushNotifications => 'पुश सूचनाएं';

  @override
  String get emailAlerts => 'ईमेल अलर्ट';

  @override
  String get supportSection => 'समर्थन';

  @override
  String get helpCenter => 'मदद केंद्र';

  @override
  String get termsOfService => 'सेवा की शर्तें';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get deleteAccount => 'खाता हटाएं';

  @override
  String get deleteAccountTitle => 'खाता हटाएं?';

  @override
  String get deleteAccountWarning =>
      'यह कार्रवाई स्थायी है और आपका सभी फिटनेस डेटा, इतिहास और सक्रिय योजनाएं हटा देगी।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get delete => 'हटाएं';

  @override
  String get connectedDevicesTitle => 'जुड़े हुए उपकरण';

  @override
  String get connectedDevicesSubtitle =>
      'अपने पसंदीदा स्वास्थ्य प्लेटफार्मों को जोड़कर अपने वर्कआउट, कदम और बायोमेट्रिक्स को स्वचालित रूप से सिंक करें।';

  @override
  String get availableIntegrations => 'उपलब्ध एकीकरण';

  @override
  String get appleHealthOnlyOnIos =>
      'Apple Health केवल iOS उपकरणों पर उपलब्ध है।';

  @override
  String successfullyConnected(String deviceName) {
    return '$deviceName से सफलतापूर्वक जुड़ गया';
  }

  @override
  String permissionDenied(String deviceName) {
    return '$deviceName के लिए अनुमति अस्वीकार कर दी गई';
  }

  @override
  String get errorConnecting => 'स्वास्थ्य प्लेटफ़ॉर्म से जुड़ने में त्रुटि';
}
