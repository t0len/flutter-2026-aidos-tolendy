import 'dart:convert';
import 'dart:io';

import '../api/json_field.dart';
import 'cache_entry.dart';

class FileCache {
  FileCache(this._directory, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Future<Directory> Function() _directory;
  final DateTime Function() _clock;

  Future<void> write(String key, Object? data) async {
    final file = await _file(key);
    final json = {'savedAt': _clock().toIso8601String(), 'data': data};
    await file.writeAsString(jsonEncode(json));
  }

  Future<CacheEntry?> read(String key) async {
    final file = await _file(key);
    if (!await file.exists()) return null;
    try {
      final json = readObject(jsonDecode(await file.readAsString()), key);
      return CacheEntry(savedAt: readDate(json, 'savedAt'), data: json['data']);
    } on FormatException {
      // A corrupt cache file is treated as no cache at all.
      return null;
    }
  }

  Future<File> _file(String key) async {
    final dir = await _directory();
    return File('${dir.path}${Platform.pathSeparator}cache_$key.json');
  }
}
