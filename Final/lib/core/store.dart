import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class SessionStore {
  Future<String?> read();
  Future<void> save(String? token);
}

class SecureSession implements SessionStore {
  final _storage = const FlutterSecureStorage();
  @override
  Future<String?> read() => _storage.read(key: 'club.session');
  @override
  Future<void> save(String? token) => token == null
      ? _storage.delete(key: 'club.session')
      : _storage.write(key: 'club.session', value: token);
}

class Preferences {
  final _prefs = SharedPreferencesAsync();
  Future<String?> read(String key) => _prefs.getString(key);
  Future<void> save(String key, String value) => _prefs.setString(key, value);
}

class JsonCache {
  JsonCache({
    this.directory = getApplicationDocumentsDirectory,
    this.fileName = 'catalogue.json',
  });
  final String fileName;
  final Future<Directory> Function() directory;
  Future<File> get _file async => File('${(await directory()).path}/$fileName');
  Future<Object?> read() async {
    final file = await _file;
    if (await file.exists()) return jsonDecode(await file.readAsString());
    return null;
  }

  Future<void> write(Map<String, Object?> data) async {
    final file = await _file;
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(data), flush: true);
    await temp.rename(file.path);
  }
}
