import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class SshKnownHosts {
  Map<String, String>? _hosts;

  Future<File> get _file async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/known_hosts.json');
  }

  Future<Map<String, String>> _load() async {
    if (_hosts != null) return _hosts!;
    final file = await _file;
    if (await file.exists()) {
      final content = await file.readAsString();
      _hosts = Map<String, String>.from(jsonDecode(content) as Map);
    } else {
      _hosts = {};
    }
    return _hosts!;
  }

  Future<void> _save() async {
    final file = await _file;
    await file.writeAsString(jsonEncode(_hosts));
  }

  Future<bool> isKnown(String host, int port, String fingerprint) async {
    final hosts = await _load();
    final key = '$host:$port';
    return hosts[key] == fingerprint;
  }

  Future<bool> hasHost(String host, int port) async {
    final hosts = await _load();
    return hosts.containsKey('$host:$port');
  }

  Future<void> addHost(String host, int port, String fingerprint) async {
    final hosts = await _load();
    hosts['$host:$port'] = fingerprint;
    await _save();
  }

  Future<void> removeHost(String host, int port) async {
    final hosts = await _load();
    hosts.remove('$host:$port');
    await _save();
  }
}
