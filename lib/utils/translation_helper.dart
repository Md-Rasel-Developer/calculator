import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TranslationHelper extends ChangeNotifier {
  static final TranslationHelper _instance = TranslationHelper._internal();
  factory TranslationHelper() => _instance;
  TranslationHelper._internal();

  String _langCode = "en"; // default English

  String get langCode => _langCode;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _langCode = prefs.getString("langCode") ?? "en";
  }

  Future<void> setLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    _langCode = code;
    await prefs.setString("langCode", code);
    notifyListeners();
  }

  /// All translations dictionary
  static const Map<String, Map<String, String>> _translations = {
    "en": {
      "settings": "Settings",
      "dark_mode": "Dark Mode",
      "vibrate": "Vibrate on key press",
      "haptic": "Haptic feedback",
      "accent": "Accent Color",
      "reset": "Reset Preferences",
      "language": "Language",
      "calculator": "Calculator",
      "unit": "Unit Converter",
      "currency": "Currency",
      "graph": "Graph",
      "clock": "Clock",
      "calendar": "Calendar",
      "history": "History",
    },
    "bn": {
      "settings": "সেটিংস",
      "dark_mode": "ডার্ক মোড",
      "vibrate": "কী চাপলে ভাইব্রেট",
      "haptic": "হ্যাপটিক ফিডব্যাক",
      "accent": "অ্যাকসেন্ট রঙ",
      "reset": "রিসেট প্রেফারেন্স",
      "language": "ভাষা",
      "calculator": "ক্যালকুলেটর",
      "unit": "একক রূপান্তর",
      "currency": "মুদ্রা",
      "graph": "গ্রাফ",
      "clock": "ঘড়ি",
      "calendar": "ক্যালেন্ডার",
      "history": "ইতিহাস",
    },
    "hi": {
      "settings": "सेटिंग्स",
      "dark_mode": "डार्क मोड",
      "vibrate": "की दबाने पर वाइब्रेट",
      "haptic": "हैप्टिक फीडबैक",
      "accent": "एक्सेंट रंग",
      "reset": "रीसेट प्राथमिकताएँ",
      "language": "भाषा",
      "calculator": "कैलकुलेटर",
      "unit": "यूनिट कन्वर्टर",
      "currency": "मुद्रा",
      "graph": "ग्राफ",
      "clock": "घड़ी",
      "calendar": "कैलेंडर",
      "history": "इतिहास",
    },
    "zh": {
      "settings": "设置",
      "dark_mode": "黑暗模式",
      "vibrate": "按键振动",
      "haptic": "触觉反馈",
      "accent": "强调颜色",
      "reset": "重置偏好",
      "language": "语言",
      "calculator": "计算器",
      "unit": "单位转换器",
      "currency": "货币",
      "graph": "图表",
      "clock": "时钟",
      "calendar": "日历",
      "history": "历史",
    },
    "ar": {
      "settings": "الإعدادات",
      "dark_mode": "الوضع الداكن",
      "vibrate": "اهتزاز عند الضغط",
      "haptic": "التغذية اللمسية",
      "accent": "لون مميز",
      "reset": "إعادة التفضيلات",
      "language": "اللغة",
      "calculator": "آلة حاسبة",
      "unit": "محول الوحدات",
      "currency": "العملة",
      "graph": "الرسم البياني",
      "clock": "الساعة",
      "calendar": "التقويم",
      "history": "السجل",
    },
    "ru": {
      "settings": "Настройки",
      "dark_mode": "Темный режим",
      "vibrate": "Вибрация при нажатии",
      "haptic": "Тактильная отдача",
      "accent": "Акцентный цвет",
      "reset": "Сбросить настройки",
      "language": "Язык",
      "calculator": "Калькулятор",
      "unit": "Конвертер единиц",
      "currency": "Валюта",
      "graph": "График",
      "clock": "Часы",
      "calendar": "Календарь",
      "history": "История",
    },
    "fr": {
      "settings": "Paramètres",
      "dark_mode": "Mode sombre",
      "vibrate": "Vibrer à l'appui",
      "haptic": "Retour haptique",
      "accent": "Couleur d'accent",
      "reset": "Réinitialiser",
      "language": "Langue",
      "calculator": "Calculatrice",
      "unit": "Convertisseur d'unités",
      "currency": "Devise",
      "graph": "Graphique",
      "clock": "Horloge",
      "calendar": "Calendrier",
      "history": "Historique",
    },
  };

  /// Get translated text
  String text(String key) {
    return _translations[_langCode]?[key] ??
        _translations["en"]![key] ??
        key;
  }

  /// List of supported languages with flags
  static List<Map<String, String>> getSupportedLanguages() {
    return [
      {"code": "en", "name": "English", "flag": "🇬🇧"},
      {"code": "bn", "name": "বাংলা", "flag": "🇧🇩"},
      {"code": "hi", "name": "हिन्दी", "flag": "🇮🇳"},
      {"code": "zh", "name": "中文", "flag": "🇨🇳"},
      {"code": "ar", "name": "العربية", "flag": "🇸🇦"},
      {"code": "ru", "name": "Русский", "flag": "🇷🇺"},
      {"code": "fr", "name": "Français", "flag": "🇫🇷"},
    ];
  }

  static TranslationHelper of(BuildContext context) {
    return _instance;
  }
}
