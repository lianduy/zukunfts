import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:zukunft/session/cubit/session_manager_cubit.dart';
import 'package:zukunft/session/cubit/session_manager_state.dart';
import 'package:zukunft/ui/screens/connection/new_connection_screen.dart';
import 'package:zukunft/ui/screens/connection/saved_connections_screen.dart';
import 'package:zukunft/ui/screens/settings_screen.dart';
import 'package:zukunft/ui/widgets/session_drawer.dart';
import 'package:zukunft/ui/widgets/terminal_page.dart';
import 'package:zukunft/ui/widgets/virtual_keyboard_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionManagerCubit, SessionManagerState>(
      builder: (context, state) {
        final activeSession = state.activeSession;

        return Scaffold(
          appBar: AppBar(
            title: Text(activeSession?.title ?? 'Zukunft'),
            actions: [
              if (state.sessions.isNotEmpty)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.add),
                  onSelected: (value) {
                    if (value == 'local') {
                      context.read<SessionManagerCubit>().createLocalSession();
                    } else if (value == 'ssh') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<SessionManagerCubit>(),
                            child: const NewConnectionScreen(),
                          ),
                        ),
                      );
                    } else if (value == 'saved') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<SessionManagerCubit>(),
                            child: const SavedConnectionsScreen(),
                          ),
                        ),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'local',
                      child: ListTile(
                        leading: Icon(Icons.terminal),
                        title: Text('Local Shell'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'ssh',
                      child: ListTile(
                        leading: Icon(Icons.cloud),
                        title: Text('SSH Connection'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'saved',
                      child: ListTile(
                        leading: Icon(Icons.bookmark),
                        title: Text('Saved Connections'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          drawer: SessionDrawer(
            onNewLocal: () {
              context.read<SessionManagerCubit>().createLocalSession();
            },
            onNewSsh: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<SessionManagerCubit>(),
                    child: const NewConnectionScreen(),
                  ),
                ),
              );
            },
            onSavedConnections: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<SessionManagerCubit>(),
                    child: const SavedConnectionsScreen(),
                  ),
                ),
              );
            },
            onSettings: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
          body: state.isEmpty
              ? _buildEmptyState(context)
              : Column(
                  children: [
                    // Session tabs
                    if (state.sessions.length > 1)
                      _buildSessionTabs(context, state),
                    // Terminal view
                    Expanded(
                      child: IndexedStack(
                        index: state.sessions.indexWhere(
                          (s) => s.id == state.activeSessionId,
                        ),
                        children: state.sessions
                            .map((session) => TerminalPage(session: session))
                            .toList(),
                      ),
                    ),
                    // Virtual keyboard bar
                    if (activeSession != null)
                      VirtualKeyboardBar(terminal: activeSession.terminal),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.terminal,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Welcome to Zukunft',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Create a new session to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton.icon(
                onPressed: () {
                  context.read<SessionManagerCubit>().createLocalSession();
                },
                icon: const Icon(Icons.terminal),
                label: const Text('Local Shell'),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<SessionManagerCubit>(),
                        child: const NewConnectionScreen(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.cloud),
                label: const Text('SSH'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSessionTabs(BuildContext context, SessionManagerState state) {
    return Container(
      height: 36,
      color: Theme.of(context).colorScheme.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.sessions.length,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        itemBuilder: (context, index) {
          final session = state.sessions[index];
          final isActive = session.id == state.activeSessionId;
          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: GestureDetector(
              onTap: () {
                context.read<SessionManagerCubit>().switchToSession(session.id);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isActive
                      ? Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.2)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      session.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isActive ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {
                        context
                            .read<SessionManagerCubit>()
                            .closeSession(session.id);
                      },
                      child: const Icon(Icons.close, size: 14),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
