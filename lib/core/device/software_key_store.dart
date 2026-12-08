import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/core/device/device_binding.dart';
import 'package:path/path.dart' as p;

const _deviceKeyDirectoryName = 'device_key';
const _deviceKeyFileName = 'device_key.json';

class FileSoftwareKeyStore implements SoftwareKeyStore {
  FileSoftwareKeyStore({Future<String> Function()? rootDirectory})
    : _rootDirectory = rootDirectory ?? (() => appPath.homeDirPath);

  final Future<String> Function() _rootDirectory;

  Future<File> _keyFile() async {
    final root = await _rootDirectory();
    return File(p.join(root, _deviceKeyDirectoryName, _deviceKeyFileName));
  }

  @override
  Future<Map<String, String>?> read() async {
    final file = await _keyFile();
    if (!await file.exists()) return null;
    return _decode(await file.readAsString());
  }

  @override
  Future<void> write(Map<String, String> keyJson) async {
    final file = await _keyFile();
    final directory = file.parent;
    await directory.create(recursive: true);
    await _chmod(directory.path, '700');
    final temp = File('${file.path}.tmp');
    if (await temp.exists()) {
      await temp.delete();
    }
    final handle = await temp.open(mode: FileMode.write);
    try {
      await handle.writeFrom(utf8.encode(json.encode({'v': 1, ...keyJson})));
      await handle.flush();
    } finally {
      await handle.close();
    }
    await _chmod(temp.path, '600');
    if (Platform.isWindows && await file.exists()) {
      await file.delete();
    }
    await temp.rename(file.path);
    await _chmod(file.path, '600');
  }

  @override
  Future<void> clear() async {
    final file = await _keyFile();
    if (await file.exists()) {
      await file.delete();
    }
  }

  Map<String, String> _decode(String raw) {
    final Object? decoded;
    try {
      decoded = json.decode(raw);
    } on FormatException {
      throw const FormatException('device key file is not valid JSON');
    }
    if (decoded is! Map) {
      throw const FormatException('device key file is not a JSON object');
    }
    final d = decoded['d'];
    final x = decoded['x'];
    final y = decoded['y'];
    if (d is! String || x is! String || y is! String) {
      throw const FormatException('device key file is missing key material');
    }
    for (final value in [d, x, y]) {
      if (base64Decode(value).length != 32) {
        throw const FormatException('device key material has the wrong size');
      }
    }
    return {'d': d, 'x': x, 'y': y};
  }

  Future<void> _chmod(String path, String mode) async {
    if (Platform.isWindows) return;
    await Process.run('chmod', [mode, path]);
  }
}
