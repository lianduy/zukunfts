import 'dart:async';
import 'dart:typed_data';

enum BackendState { idle, connecting, connected, disconnected, error }

abstract class ShellBackend {
  Stream<Uint8List> get output;
  BackendState get state;
  String get title;

  Future<void> start({required int columns, required int rows});
  void write(Uint8List data);
  void resize(int rows, int columns);
  Future<void> close();

  abstract void Function()? onDone;
  abstract void Function(String error)? onError;
}
