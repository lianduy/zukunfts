import 'package:shared_preferences/shared_preferences.dart';
import 'package:zukunft/backend/ssh/ssh_connection_config.dart';

class SessionRepository {
  static const _key = 'saved_connections';

  Future<List<SshConnectionConfig>> loadSavedConnections() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map((e) => SshConnectionConfig.decode(e)).toList();
  }

  Future<void> saveConnection(SshConnectionConfig config) async {
    final connections = await loadSavedConnections();
    // 根据 host 和 port 去重：如果存在相同 host:port 的连接则更新，否则添加新连接
    final index = connections.indexWhere(
      (c) => c.host == config.host && c.port == config.port,
    );
    if (index >= 0) {
      // 保留原有 id，更新其他字段
      connections[index] = SshConnectionConfig(
        id: connections[index].id,
        label: config.label,
        host: config.host,
        port: config.port,
        username: config.username,
        authMethod: config.authMethod,
        password: config.password,
        privateKeyPath: config.privateKeyPath,
        passphrase: config.passphrase,
      );
    } else {
      connections.add(config);
    }
    await _persist(connections);
  }

  Future<void> deleteConnection(String id) async {
    final connections = await loadSavedConnections();
    connections.removeWhere((c) => c.id == id);
    await _persist(connections);
  }

  Future<void> _persist(List<SshConnectionConfig> connections) async {
    final prefs = await SharedPreferences.getInstance();
    final list = connections.map((c) => c.encode()).toList();
    await prefs.setStringList(_key, list);
  }
}
