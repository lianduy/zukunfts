import 'dart:async';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';
import 'package:zukunft/backend/shell_backend.dart';
import 'package:zukunft/backend/ssh/ssh_connection_config.dart';
import 'package:zukunft/core/constants.dart';

class SshShellBackend extends ShellBackend {
  final SshConnectionConfig config;

  SSHClient? _client;
  SSHSession? _session;
  BackendState _state = BackendState.idle;
  final _outputController = StreamController<Uint8List>.broadcast();

  SshShellBackend({required this.config});

  @override
  Stream<Uint8List> get output => _outputController.stream;

  @override
  BackendState get state => _state;

  @override
  String get title => '${config.username}@${config.host}';

  @override
  Future<void> start({required int columns, required int rows}) async {
    _state = BackendState.connecting;
    try {
      final socket = await SSHSocket.connect(config.host, config.port);

      _client = SSHClient(
        socket,
        username: config.username,
        onPasswordRequest: () => config.password,
        identities: config.authMethod == SshAuthMethod.publicKey &&
                config.privateKeyPath != null
            ? _loadIdentities()
            : null,
      );

      await _client!.authenticated;

      _session = await _client!.shell(
        pty: SSHPtyConfig(
          type: kTermType,
          width: columns,
          height: rows,
        ),
      );

      _state = BackendState.connected;

      _session!.stdout.listen(
        (data) {
          _outputController.add(data);
        },
        onDone: () {
          _state = BackendState.disconnected;
          onDone?.call();
        },
        onError: (error) {
          _state = BackendState.error;
          onError?.call(error.toString());
        },
      );

      _session!.stderr.listen(
        (data) {
          _outputController.add(data);
        },
      );
    } catch (e) {
      _state = BackendState.error;
      onError?.call(e.toString());
      rethrow;
    }
  }

  @override
  void write(Uint8List data) {
    _session?.write(data);
  }

  @override
  void resize(int rows, int columns) {
    _session?.resizeTerminal(columns, rows);
  }

  @override
  Future<void> close() async {
    _session?.close();
    _client?.close();
    _state = BackendState.disconnected;
    await _outputController.close();
  }

  List<SSHKeyPair>? _loadIdentities() {
    // Key loading will be implemented with ssh_key_manager
    return null;
  }

  @override
  void Function()? onDone;

  @override
  void Function(String error)? onError;
}
