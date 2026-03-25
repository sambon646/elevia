import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('fr'); // valeur par défaut

  Locale get locale => _locale;

  final Map<String, Map<String, String>> _localizedValues = {
    'fr': {
      'hello_user': 'Bonjour, {user}',
      'ready_session': 'Prêt pour une nouvelle séance?',
      'privacy_policy': 'Politique de confidentialité',
      'terms_conditions': 'Conditions d\'utilisation',
      'about': 'À Propos',
      'version': 'Version de l\'application',
      'languages': 'Langues',
      'profile': 'Modifier profil',
      'back_onboarding': 'Retour onboarding',
      'logout': 'Déconnexion',
      'notifications': 'Notifications',
      'privacy_description':
          'Nous respectons votre vie privée.\n\nCette application ne partage aucune donnée personnelle sans votre consentement. Les données sensibles sont stockées localement et sécurisées. Pour toute question, contactez privacy@example.com.',
      'terms_description':
          'En utilisant cette application, vous acceptez nos conditions générales d\'utilisation.\n\n1. Utilisation acceptée\n2. Limitation de responsabilité\n3. Propriété intellectuelle\n\nPour plus d\'informations, rendez-vous sur https://www.example.com/terms.',
      'about_description':
          'Elevia est une application de coaching et méditation créée pour accompagner votre bien-être quotidien.',
      'app_bar_subtitle': 'Prêt pour une nouvelle séance?',
      'rules_footer': 'Règles de confidentialité • Conditions d’utilisation',
    },
    'en': {
      'hello_user': 'Hello, {user}',
      'ready_session': 'Ready for a new session?',
      'privacy_policy': 'Privacy Policy',
      'terms_conditions': 'Terms & Conditions',
      'about': 'About',
      'version': 'App Version',
      'languages': 'Languages',
      'profile': 'Edit Profile',
      'back_onboarding': 'Back to onboarding',
      'logout': 'Log out',
      'notifications': 'Notifications',
      'privacy_description':
          'We respect your privacy.\n\nThis app does not share personal data without your consent. Sensitive data is stored locally and secured. For inquiries, contact privacy@example.com.',
      'terms_description':
          'By using this app, you agree to our terms and conditions.\n\n1. Accepted use\n2. Limitation of liability\n3. Intellectual property\n\nFor more information, visit https://www.example.com/terms.',
      'about_description':
          'Elevia is a coaching and meditation app designed to support your daily wellness.',
      'app_bar_subtitle': 'Ready for a new session?',
      'rules_footer': 'Privacy policy • Terms of use',
    },
    'ar': {
      'hello_user': 'مرحبا، {user}',
      'ready_session': 'مستعد لجلسة جديدة؟',
      'privacy_policy': 'سياسة الخصوصية',
      'terms_conditions': 'الشروط والأحكام',
      'about': 'حول التطبيق',
      'version': 'إصدار التطبيق',
      'languages': 'اللغات',
      'profile': 'تعديل الملف الشخصي',
      'back_onboarding': 'العودة إلى الإعداد',
      'logout': 'تسجيل الخروج',
      'notifications': 'الإشعارات',
      'privacy_description':
          'نحن نحترم خصوصيتك.\n\nهذا التطبيق لا يشارك البيانات الشخصية بدون موافقتك. يتم تخزين البيانات الحساسة محلياً ومؤمناً. للاستفسار، تواصل عبر privacy@example.com.',
      'terms_description':
          'باستخدام هذا التطبيق، فإنك توافق على الشروط والأحكام الخاصة بنا.\n\n1. الاستخدام المقبول\n2. تحديد المسؤولية\n3. الملكية الفكرية\n\nللمزيد من المعلومات، قم بزيارة https://www.example.com/terms.',
      'about_description':
          'Elevia هو تطبيق تدريب وتأمل مصمم لدعم رفاهيتك اليومية.',
      'app_bar_subtitle': 'مستعد لجلسة جديدة؟',
      'rules_footer': 'سياسة الخصوصية • شروط الاستخدام',
    },
  };

  static const Map<String, String> _flagMap = {
    'fr': '🇫🇷',
    'en': '🇺🇸',
    'ar': '🇸🇦',
  };

  String get localeCode => _locale.languageCode;
  String get flag => _flagMap[_locale.languageCode] ?? '🌍';

  /// Charger la langue sauvegardée
  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('localeCode') ?? 'fr';
    _locale = Locale(code);
    notifyListeners();
  }

  /// Changer la langue et sauvegarder
  Future<void> setLocale(String code) async {
    if (code == _locale.languageCode) return;
    _locale = Locale(code);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('localeCode', code);
  }

  /// Traduction avec paramètres dynamiques
  String translate(String key, {Map<String, String>? params}) {
    final value = _localizedValues[_locale.languageCode]?[key];
    if (value == null) return key;
    if (params == null || params.isEmpty) return value;
    var result = value;
    params.forEach((pKey, pValue) {
      result = result.replaceAll('{$pKey}', pValue);
    });
    return result;
  }
}