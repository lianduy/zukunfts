import 'package:equatable/equatable.dart';
import 'package:zukunft/session/models/terminal_session.dart';

class SessionManagerState extends Equatable {
  final List<TerminalSession> sessions;
  final String? activeSessionId;

  const SessionManagerState({
    this.sessions = const [],
    this.activeSessionId,
  });

  TerminalSession? get activeSession {
    if (activeSessionId == null) return null;
    try {
      return sessions.firstWhere((s) => s.id == activeSessionId);
    } catch (_) {
      return null;
    }
  }

  bool get isEmpty => sessions.isEmpty;

  SessionManagerState copyWith({
    List<TerminalSession>? sessions,
    String? activeSessionId,
    bool clearActiveSession = false,
  }) {
    return SessionManagerState(
      sessions: sessions ?? this.sessions,
      activeSessionId:
          clearActiveSession ? null : (activeSessionId ?? this.activeSessionId),
    );
  }

  @override
  List<Object?> get props => [
        sessions.map((s) => s.id).toList(),
        activeSessionId,
      ];
}
