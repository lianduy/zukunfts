import 'dart:convert';

enum SshAuthMethod { password, publicKey }

class SshConnectionConfig {
  final String id;
  final String label;
  final String host;
  final int port;
  final String username;
  final SshAuthMethod authMethod;
  final String? password;
  final String? privateKeyPath;
  final String? passphrase;

  const SshConnectionConfig({
    required this.id,
    required this.label,
    required this.host,
    this.port = 22,
    required this.username,
    this.authMethod = SshAuthMethod.password,
    this.password,
    this.privateKeyPath,
    this.passphrase,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'host': host,
        'port': port,
        'username': username,
        'authMethod': authMethod.index,
        'privateKeyPath': privateKeyPath,
      };

  factory SshConnectionConfig.fromJson(Map<String, dynamic> json) {
    return SshConnectionConfig(
      id: json['id'] as String,
      label: json['label'] as String,
      host: json['host'] as String,
      port: json['port'] as int? ?? 22,
      username: json['username'] as String,
      authMethod: SshAuthMethod.values[json['authMethod'] as int? ?? 0],
      privateKeyPath: json['privateKeyPath'] as String?,
    );
  }

  String encode() => jsonEncode(toJson());

  factory SshConnectionConfig.decode(String source) {
    return SshConnectionConfig.fromJson(
        jsonDecode(source) as Map<String, dynamic>);
  }
}
