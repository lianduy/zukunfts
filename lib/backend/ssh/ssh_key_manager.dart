import 'dart:io';

import 'package:dartssh2/dartssh2.dart';
import 'package:path_provider/path_provider.dart';

class SshKeyManager {
  Future<Directory> get _keyDir async {
    final appDir = await getApplicationSupportDirectory();
    final dir = Directory('${appDir.path}/ssh_keys');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<String>> listKeys() async {
    final dir = await _keyDir;
    final files = await dir.list().toList();
    return files
        .whereType<File>()
        .where((f) => !f.path.endsWith('.pub'))
        .map((f) => f.path)
        .toList();
  }

  Future<List<SSHKeyPair>> loadKeyPairs(String privateKeyPath,
      {String? passphrase}) async {
    final file = File(privateKeyPath);
    final pem = await file.readAsString();
    return SSHKeyPair.fromPem(pem, passphrase);
  }

  Future<void> importKey(String name, String pemContent) async {
    final dir = await _keyDir;
    final file = File('${dir.path}/$name');
    await file.writeAsString(pemContent);
  }

  Future<void> deleteKey(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
