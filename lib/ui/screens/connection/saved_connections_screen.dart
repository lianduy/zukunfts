import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:zukunft/backend/ssh/ssh_connection_config.dart';
import 'package:zukunft/session/cubit/session_manager_cubit.dart';
import 'package:zukunft/session/repository/session_repository.dart';

class SavedConnectionsScreen extends StatefulWidget {
  const SavedConnectionsScreen({super.key});

  @override
  State<SavedConnectionsScreen> createState() => _SavedConnectionsScreenState();
}

class _SavedConnectionsScreenState extends State<SavedConnectionsScreen> {
  final _repo = SessionRepository();
  List<SshConnectionConfig>? _connections;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _repo.loadSavedConnections();
    setState(() => _connections = list);
  }

  Future<void> _connectTo(SshConnectionConfig config) async {
    // Ask for password since we don't persist it
    final password = await _showPasswordDialog(config);
    if (password == null || !mounted) return;

    final fullConfig = SshConnectionConfig(
      id: config.id,
      label: config.label,
      host: config.host,
      port: config.port,
      username: config.username,
      password: password,
      authMethod: config.authMethod,
      privateKeyPath: config.privateKeyPath,
    );

    try {
      await context.read<SessionManagerCubit>().createSshSession(fullConfig);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection failed: $e')),
        );
      }
    }
  }

  Future<String?> _showPasswordDialog(SshConnectionConfig config) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Password for ${config.label}'),
          content: TextField(
            controller: controller,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text('Connect'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _delete(SshConnectionConfig config) async {
    await _repo.deleteConnection(config.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Connections')),
      body: _connections == null
          ? const Center(child: CircularProgressIndicator())
          : _connections!.isEmpty
              ? const Center(child: Text('No saved connections'))
              : ListView.builder(
                  itemCount: _connections!.length,
                  itemBuilder: (context, index) {
                    final config = _connections![index];
                    return ListTile(
                      leading: const Icon(Icons.cloud),
                      title: Text(config.label),
                      subtitle: Text(
                          '${config.username}@${config.host}:${config.port}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(config),
                      ),
                      onTap: () => _connectTo(config),
                    );
                  },
                ),
    );
  }
}
