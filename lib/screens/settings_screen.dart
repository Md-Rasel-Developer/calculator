import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/translation_helper.dart';

class SettingsScreen extends StatefulWidget {
  final void Function([bool? forceDark]) onToggleTheme;
  final VoidCallback onChanged;

  const SettingsScreen({
    super.key,
    required this.onToggleTheme,
    required this.onChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _vibrate = true;
  bool _haptic = true;
  String _accent = 'Teal';
  String _lang = 'en';

  final List<Map<String, String>> _languages = [
    {"code": "en", "name": "English", "flag": "🇬🇧"},
    {"code": "bn", "name": "বাংলা", "flag": "🇧🇩"},
    {"code": "hi", "name": "हिंदी", "flag": "🇮🇳"},
    {"code": "zh", "name": "中文", "flag": "🇨🇳"},
    {"code": "ar", "name": "العربية", "flag": "🇸🇦"},
    {"code": "ru", "name": "Русский", "flag": "🇷🇺"},
    {"code": "fr", "name": "Français", "flag": "🇫🇷"},
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _vibrate = p.getBool('vibrate') ?? true;
      _haptic = p.getBool('haptic') ?? true;
      _accent = p.getString('accent') ?? 'Teal';
      _lang = p.getString('langCode') ?? 'en';
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('vibrate', _vibrate);
    await p.setBool('haptic', _haptic);
    await p.setString('accent', _accent);
    await p.setString('langCode', _lang);
    TranslationHelper().setLanguage(_lang);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final t = TranslationHelper.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.text("settings")),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SwitchListTile(
            title: Text(t.text("dark_mode")),
            value: Theme.of(context).brightness == Brightness.dark,
            onChanged: (v) {
              widget.onToggleTheme(v);
              setState(() {});
            },
          ),
          SwitchListTile(
            title: Text(t.text("vibrate")),
            value: _vibrate,
            onChanged: (v) {
              setState(() {
                _vibrate = v;
                _save();
              });
            },
          ),
          SwitchListTile(
            title: Text(t.text("haptic")),
            value: _haptic,
            onChanged: (v) {
              setState(() {
                _haptic = v;
                _save();
              });
            },
          ),
          const SizedBox(height: 12),
          Text(t.text("accent")),
          DropdownButtonFormField<String>(
            value: _accent,
            items: ['Teal', 'Indigo', 'Amber', 'Pink']
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              setState(() {
                _accent = v!;
                _save();
              });
            },
          ),
          const SizedBox(height: 12),
          Text(t.text("language")),
          DropdownButtonFormField<String>(
            value: _lang,
            items: _languages
                .map((lang) => DropdownMenuItem(
                      value: lang["code"],
                      child: Row(
                        children: [
                          Text(lang["flag"]!, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(lang["name"]!),
                        ],
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              setState(() {
                _lang = v!;
                _save();
              });
            },
          ),
          const SizedBox(height: 20),
          FilledButton.tonal(
            onPressed: () async {
              final p = await SharedPreferences.getInstance();
              await p.clear();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${t.text("reset")} ✅")),
                );
              }
              widget.onChanged();
            },
            child: Text(t.text("reset")),
          ),
        ],
      ),
    );
  }
}
