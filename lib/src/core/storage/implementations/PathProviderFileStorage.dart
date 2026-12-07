import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../interfaces/FileStorage.dart';

class PathProviderFileStorage implements FileStorage {
  Future<Directory> get _directory async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/novels');
    if (!await directory.exists()) await directory.create(recursive: true);
    return directory;
  }

  Future<File> _file(String key) async {
    final safeKey = key.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final directory = await _directory;
    return File('${directory.path}/$safeKey.txt');
  }

  @override
  Future<bool> contains(String key) async => (await _file(key)).exists();

  @override
  Future<String?> readText(String key) async {
    final file = await _file(key);
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  @override
  Future<void> writeText(String key, String content) async =>
      (await _file(key)).writeAsString(content, flush: true);
}
