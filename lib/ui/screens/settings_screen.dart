import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:zukunft/core/theme/terminal_themes.dart';

class SettingsRepository {
  static const _keyFontSize = 'font_size';
  static const _keyTheme = 'theme';

  Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyFontSize) ?? 14.0;
  }

  Future<void> setFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontSize, size);
  }

  Future<String> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTheme) ?? TerminalThemes.defaultTheme;
  }

  Future<void> setTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTheme, theme);
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _repo = SettingsRepository();
  double _fontSize = 14.0;
  String _selectedTheme = TerminalThemes.defaultTheme;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final fontSize = await _repo.getFontSize();
    final theme = await _repo.getTheme();
    if (mounted) {
      setState(() {
        _fontSize = fontSize;
        _selectedTheme = theme;
        _loaded = true;
      });
    }
  }

  Future<void> _saveFontSize(double size) async {
    await _repo.setFontSize(size);
    setState(() => _fontSize = size);
  }

  Future<void> _saveTheme(String theme) async {
    await _repo.setTheme(theme);
    setState(() => _selectedTheme = theme);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Terminal',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Font Size: ${_fontSize.toInt()}'),
                        Slider(
                          value: _fontSize,
                          min: 8,
                          max: 24,
                          divisions: 16,
                          label: _fontSize.toInt().toString(),
                          onChanged: (v) => _saveFontSize(v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Theme',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 8),
                ...TerminalThemes.themes.entries.map((entry) {
                  return Card(
                    child: RadioListTile<String>(
                      title: Text(entry.key),
                      subtitle: Row(
                        children: [
                          _ColorDot(color: entry.value.background),
                          _ColorDot(color: entry.value.foreground),
                          _ColorDot(color: entry.value.red),
                          _ColorDot(color: entry.value.green),
                          _ColorDot(color: entry.value.blue),
                          _ColorDot(color: entry.value.yellow),
                          _ColorDot(color: entry.value.magenta),
                          _ColorDot(color: entry.value.cyan),
                        ],
                      ),
                      value: entry.key,
                      groupValue: _selectedTheme,
                      onChanged: (v) => _saveTheme(v!),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Text(
                  'About',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const SizedBox(height: 8),
                const Card(
                  child: ListTile(
                    title: Text('Zukunft'),
                    subtitle: Text('v1.0.0 - Android Virtual Terminal'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final Color color;

  const _ColorDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
    );
  }
}
