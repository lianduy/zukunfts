import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:xterm/xterm.dart';

import 'package:zukunft/core/theme/terminal_themes.dart' as app_themes;
import 'package:zukunft/session/models/terminal_session.dart';
import 'package:zukunft/ui/screens/settings_screen.dart';

class TerminalPage extends StatefulWidget {
  final TerminalSession session;

  const TerminalPage({super.key, required this.session});

  @override
  State<TerminalPage> createState() => _TerminalPageState();
}

class _TerminalPageState extends State<TerminalPage> {
  final SettingsRepository _settingsRepo = SettingsRepository();
  final FocusNode _focusNode = FocusNode();
  double _fontSize = 14.0;
  String _themeName = 'monokai';

  @override
  void initState() {
    super.initState();
    _loadSettings();
    // Request focus after first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _requestFocus() {
    // Focus the terminal to enable keyboard input
    _focusNode.requestFocus();
  }

  Future<void> _loadSettings() async {
    final fontSize = await _settingsRepo.getFontSize();
    final themeName = await _settingsRepo.getTheme();
    if (mounted) {
      setState(() {
        _fontSize = fontSize;
        _themeName = themeName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 每次渲染时重新加载设置，实现实时更新
    return FutureBuilder<List<Object>>(
      future: Future.wait([
        _settingsRepo.getFontSize(),
        _settingsRepo.getTheme(),
      ]),
      builder: (context, snapshot) {
        final fontSize = snapshot.data?[0] as double? ?? _fontSize;
        final themeName = snapshot.data?[1] as String? ?? _themeName;

        final theme = app_themes.TerminalThemes.get(themeName);
        final fontFamily = GoogleFonts.jetBrainsMono().fontFamily!;

        return GestureDetector(
          onTap: _requestFocus,
          child: TerminalView(
            widget.session.terminal,
            controller: widget.session.controller,
            theme: theme,
            textStyle: TerminalStyle(
              fontSize: fontSize,
              fontFamily: fontFamily,
            ),
            deleteDetection: true,
            autofocus: false,
            padding: const EdgeInsets.all(4),
            focusNode: _focusNode,
          ),
        );
      },
    );
  }
}
