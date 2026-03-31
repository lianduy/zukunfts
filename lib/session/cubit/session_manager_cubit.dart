import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:zukunft/backend/local/local_pty_backend.dart';
import 'package:zukunft/backend/ssh/ssh_connection_config.dart';
import 'package:zukunft/backend/ssh/ssh_shell_backend.dart';
import 'package:zukunft/session/cubit/session_manager_state.dart';
import 'package:zukunft/session/models/session_config.dart';
import 'package:zukunft/session/models/terminal_session.dart';
import 'package:zukunft/ui/screens/settings_screen.dart';

class SessionManagerCubit extends Cubit<SessionManagerState> {
  static const _uuid = Uuid();
  final SettingsRepository _settingsRepo = SettingsRepository();

  SessionManagerCubit() : super(const SessionManagerState());

  Future<SessionConfig> _loadConfig() async {
    final fontSize = await _settingsRepo.getFontSize();
    final themeName = await _settingsRepo.getTheme();
    return SessionConfig(fontSize: fontSize, themeName: themeName);
  }

  Future<void> createLocalSession() async {
    final config = await _loadConfig();
    final session = TerminalSession(
      id: _uuid.v4(),
      backend: LocalPtyBackend(),
      config: config,
    );

    final newSessions = [...state.sessions, session];
    emit(state.copyWith(
      sessions: newSessions,
      activeSessionId: session.id,
    ));

    await session.start();
    emit(state.copyWith(sessions: newSessions));
  }

  Future<void> createSshSession(SshConnectionConfig config) async {
    final sessionConfig = await _loadConfig();
    final session = TerminalSession(
      id: _uuid.v4(),
      backend: SshShellBackend(config: config),
      config: sessionConfig,
    );

    final newSessions = [...state.sessions, session];
    emit(state.copyWith(
      sessions: newSessions,
      activeSessionId: session.id,
    ));

    await session.start();
    emit(state.copyWith(sessions: newSessions));
  }

  void switchToSession(String sessionId) {
    emit(state.copyWith(activeSessionId: sessionId));
  }

  Future<void> closeSession(String sessionId) async {
    final session = state.sessions.firstWhere((s) => s.id == sessionId);
    await session.close();

    final newSessions = state.sessions.where((s) => s.id != sessionId).toList();

    String? newActiveId = state.activeSessionId;
    if (newActiveId == sessionId) {
      newActiveId = newSessions.isNotEmpty ? newSessions.last.id : null;
    }

    emit(SessionManagerState(
      sessions: newSessions,
      activeSessionId: newActiveId,
    ));
  }

  Future<void> closeAllSessions() async {
    for (final session in state.sessions) {
      await session.close();
    }
    emit(const SessionManagerState());
  }
}
