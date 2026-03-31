import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:zukunft/session/cubit/session_manager_cubit.dart';
import 'package:zukunft/session/cubit/session_manager_state.dart';
import 'package:zukunft/session/models/terminal_session.dart';

class SessionDrawer extends StatelessWidget {
  final VoidCallback onNewLocal;
  final VoidCallback onNewSsh;
  final VoidCallback onSavedConnections;
  final VoidCallback onSettings;

  const SessionDrawer({
    super.key,
    required this.onNewLocal,
    required this.onNewSsh,
    required this.onSavedConnections,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionManagerCubit, SessionManagerState>(
      builder: (context, state) {
        return Drawer(
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  width: double.infinity,
                  child: Text(
                    'Zukunft',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: state.sessions.isEmpty
                      ? Center(
                          child: Text(
                            'No active sessions',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey,
                                ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: state.sessions.length,
                          itemBuilder: (context, index) {
                            final session = state.sessions[index];
                            final isActive =
                                session.id == state.activeSessionId;
                            return _SessionTile(
                              session: session,
                              isActive: isActive,
                              onTap: () {
                                context
                                    .read<SessionManagerCubit>()
                                    .switchToSession(session.id);
                                Navigator.pop(context);
                              },
                              onClose: () {
                                context
                                    .read<SessionManagerCubit>()
                                    .closeSession(session.id);
                              },
                            );
                          },
                        ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.terminal),
                  title: const Text('New Local Shell'),
                  onTap: () {
                    Navigator.pop(context);
                    onNewLocal();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.cloud),
                  title: const Text('New SSH Connection'),
                  onTap: () {
                    Navigator.pop(context);
                    onNewSsh();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bookmark),
                  title: const Text('Saved Connections'),
                  onTap: () {
                    Navigator.pop(context);
                    onSavedConnections();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                  onTap: () {
                    Navigator.pop(context);
                    onSettings();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SessionTile extends StatelessWidget {
  final TerminalSession session;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _SessionTile({
    required this.session,
    required this.isActive,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final stateIcon = switch (session.state) {
      SessionState.connecting => Icons.sync,
      SessionState.connected => Icons.circle,
      SessionState.disconnected => Icons.circle_outlined,
      SessionState.error => Icons.error_outline,
    };

    final stateColor = switch (session.state) {
      SessionState.connecting => Colors.orange,
      SessionState.connected => Colors.green,
      SessionState.disconnected => Colors.grey,
      SessionState.error => Colors.red,
    };

    return ListTile(
      selected: isActive,
      selectedTileColor:
          Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
      leading: Icon(stateIcon, color: stateColor, size: 12),
      title: Text(
        session.title,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.close, size: 18),
        onPressed: onClose,
      ),
      onTap: onTap,
    );
  }
}
