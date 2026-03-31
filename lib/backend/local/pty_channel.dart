import 'dart:async';

import 'package:flutter/services.dart';
import '../../core/utils/debug_log.dart';

class PtyChannel {
  static final PtyChannel _instance = PtyChannel._internal();
  factory PtyChannel() => _instance;
  PtyChannel._internal();

  static const _methodChannel = MethodChannel('com.zukunft.app/pty');

  final Map<int, StreamController<Uint8List>> _outputControllers = {};
  StreamSubscription? _eventSubscription;
  bool _initialized = false;

  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    DebugLog.debug('PtyChannel', 'initializing EventChannel');

    const eventChannel = EventChannel('com.zukunft.app/pty/output');
    _eventSubscription = eventChannel.receiveBroadcastStream().listen(
      (data) {
        DebugLog.debug(
            'PtyChannel', 'received: $data (type: ${data.runtimeType})');
        if (data is List) {
          final bytes = Uint8List.fromList(data.cast<int>());
          DebugLog.debug('PtyChannel', 'bytes: ${String.fromCharCodes(bytes)}');
          // Broadcast to all active sessions
          for (final controller in _outputControllers.values) {
            if (!controller.isClosed) {
              controller.add(bytes);
            }
          }
        } else if (data is Map) {
          // Handle exit event
          final id = data['id'] as int?;
          if (id != null) {
            _outputControllers[id]?.close();
            _outputControllers.remove(id);
          }
        }
      },
      onError: (error) {
        DebugLog.error(error, tag: 'EventChannel');
      },
      onDone: () {
        DebugLog.debug('EventChannel', 'done');
      },
    );
  }

  Future<int> create({
    required int rows,
    required int columns,
    required String command,
    Map<String, String>? environment,
  }) async {
    _ensureInitialized();
    DebugLog.debug('PtyChannel', 'create: $command, rows=$rows, cols=$columns');

    final result = await _methodChannel.invokeMethod<int>('create', {
      'rows': rows,
      'columns': columns,
      'command': command,
      'environment': environment ?? {},
    });
    final id = result!;
    DebugLog.debug('PtyChannel', 'created process id: $id');
    _outputControllers[id] = StreamController<Uint8List>.broadcast();
    return id;
  }

  Stream<Uint8List> getOutput(int id) {
    return _outputControllers[id]?.stream ?? const Stream.empty();
  }

  Future<void> write(int id, Uint8List data) async {
    DebugLog.debug(
        'PtyChannel', 'write: id=$id, data=${String.fromCharCodes(data)}');
    try {
      await _methodChannel.invokeMethod('write', {
        'id': id,
        'data': data,
      });
      DebugLog.debug('PtyChannel', 'write success');
    } catch (e) {
      DebugLog.error(e, tag: 'PtyChannel write');
    }
  }

  Future<void> resize(int id, int rows, int columns) async {
    await _methodChannel.invokeMethod('resize', {
      'id': id,
      'rows': rows,
      'columns': columns,
    });
  }

  Future<void> close(int id) async {
    await _methodChannel.invokeMethod('close', {
      'id': id,
    });
    _outputControllers[id]?.close();
    _outputControllers.remove(id);
  }

  void dispose() {
    _eventSubscription?.cancel();
    for (final controller in _outputControllers.values) {
      controller.close();
    }
    _outputControllers.clear();
    _initialized = false;
  }
}
