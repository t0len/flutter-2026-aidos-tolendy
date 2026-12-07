import 'dart:io';

import 'package:dormcart/core/storage/file_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('cache_test'));
  tearDown(() => dir.delete(recursive: true));

  test('writes the data with its time and reads both back', () async {
    final savedAt = DateTime.utc(2026, 12, 1, 10, 30);
    final cache = FileCache(() async => dir, clock: () => savedAt);

    await cache.write('k', {'a': 1});
    final entry = await cache.read('k');

    expect(entry?.data, {'a': 1});
    expect(entry?.savedAt, savedAt);
  });

  test('no file → null, a corrupt file → null', () async {
    final cache = FileCache(() async => dir);
    expect(await cache.read('missing'), isNull);

    await File('${dir.path}${Platform.pathSeparator}cache_bad.json')
        .writeAsString('{oops');
    expect(await cache.read('bad'), isNull);
  });
}
