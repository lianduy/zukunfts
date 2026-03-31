import 'dart:async';
import 'dart:typed_data';

import 'package:zukunft/backend/local/pty_channel.dart';
import 'package:zukunft/backend/shell_backend.dart';
import 'package:zukunft/core/constants.dart';
import '../../core/utils/debug_log.dart';

class LocalPtyBackend extends ShellBackend {
  final String shellCommand;
  final Map<String, String>? environment;

  final PtyChannel _channel = PtyChannel(); // 使用单例
  int? _processId;
  BackendState _state = BackendState.idle;
  final _outputController = StreamController<Uint8List>.broadcast();
  StreamSubscription<Uint8List>? _outputSub;

  LocalPtyBackend({
    this.shellCommand = kDefaultShellCommand,
    this.environment,
  });

  @override
  Stream<Uint8List> get output => _outputController.stream;

  @override
  BackendState get state => _state;

  @override
  String get title => 'Local Shell';

  @override
  Future<void> start({required int columns, required int rows}) async {
    _state = BackendState.connecting;
    try {
      final env = {
        'TERM': kTermType,
        'HOME': '/data/data/com.zukunft.zukunft/files',
        'COLORTERM': 'truecolor',
        'LANG': 'en_US.UTF-8',
        'PATH': '/sbin:/system/bin:/vendor/bin:/su/bin:/data/local/bin',
        'PS1': ':/\$ ',
        'LINES': '$rows',
        'COLUMNS': '$columns',
        ...?environment,
      };

      _processId = await _channel.create(
        rows: rows,
        columns: columns,
        command: shellCommand,
        environment: env,
      );

      _state = BackendState.connected;

      // Listen to output for this specific process
      _outputSub = _channel.getOutput(_processId!).listen(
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
    } catch (e) {
      _state = BackendState.error;
      onError?.call(e.toString());
      rethrow;
    }
  }

  @override
  void write(Uint8List data) {
    DebugLog.debug('LocalPtyBackend', 'write: ${String.fromCharCodes(data)}');
    if (_processId != null) {
      _channel.write(_processId!, data);
    }
  }

  @override
  void resize(int rows, int columns) {
    DebugLog.debug('LocalPtyBackend', 'resize: $rows x $columns');
    if (_processId != null) {
      _channel.resize(_processId!, rows, columns);
    }
  }

  @override
  Future<void> close() async {
    if (_processId != null) {
      await _channel.close(_processId!);
    }
    await _outputSub?.cancel();
    await _outputController.close();
    _state = BackendState.disconnected;
  }

  @override
  void Function()? onDone;

  @override
  void Function(String error)? onError;
}
