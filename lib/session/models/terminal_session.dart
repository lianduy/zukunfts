import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:xterm/xterm.dart';

import 'package:zukunft/backend/shell_backend.dart';
import 'package:zukunft/session/models/session_config.dart';
import '../../core/utils/debug_log.dart';

enum SessionState { connecting, connected, disconnected, error }

class TerminalSession {
  final String id;
  final ShellBackend backend;
  final Terminal terminal;
  final TerminalController controller;
  final SessionConfig config;

  String _title;
  SessionState _state = SessionState.connecting;
  StreamSubscription<Uint8List>? _outputSub;

  TerminalSession({
    required this.id,
    required this.backend,
    SessionConfig? config,
  })  : config = config ?? const SessionConfig(),
        terminal = Terminal(maxLines: 10000),
        controller = TerminalController(),
        _title = backend.title;

  String get title => _title;
  SessionState get state => _state;

  Future<void> start() async {
    _state = SessionState.connecting;
    terminal.write('Starting shell...\r\n');

    terminal.onOutput = (data) {
      DebugLog.debug('Terminal', '-> Backend: $data');
      backend.write(Uint8List.fromList(utf8.encode(data)));
    };

    terminal.onResize = (width, height, pixelWidth, pixelHeight) {
      backend.resize(height, width);
    };

    terminal.onTitleChange = (newTitle) {
      _title = newTitle;
    };

    backend.onDone = () {
      _state = SessionState.disconnected;
      terminal.write('\r\n[Session closed]\r\n');
    };

    backend.onError = (error) {
      _state = SessionState.error;
      terminal.write('\r\n[Error: $error]\r\n');
    };

    try {
      await backend.start(
          columns: terminal.viewWidth, rows: terminal.viewHeight);
      _state = SessionState.connected;
      terminal.write('Connected.\r\n');

      _outputSub = backend.output.listen(
        (data) {
          final text = utf8.decode(data, allowMalformed: true);
          DebugLog.debug('Terminal', '<- Backend: ${text.length} bytes');
          terminal.write(text);
        },
        onError: (e) {
          DebugLog.error(e, tag: 'Terminal output');
        },
      );
    } catch (e) {
      _state = SessionState.error;
      terminal.write('\r\nConnection failed: $e\r\n');
      DebugLog.error(e, tag: 'Start error');
    }
  }

  Future<void> close() async {
    await _outputSub?.cancel();
    await backend.close();
    _state = SessionState.disconnected;
  }
}
