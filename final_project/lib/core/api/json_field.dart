import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'api_exception.dart';

T readField<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('field "$key": expected $T, got ${value.runtimeType}');
}

DateTime readDate(Map<String, dynamic> json, String key) {
  final raw = readField<String>(json, key);
  final date = DateTime.tryParse(raw);
  if (date == null) throw FormatException('field "$key": not a date "$raw"');
  return date;
}

Map<String, dynamic> readObject(Object? value, String what) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('$what: expected an object, got ${value.runtimeType}');
}

List<Map<String, dynamic>> readObjectList(Object? value, String what) {
  if (value is! List) {
    throw FormatException('$what: expected a list, got ${value.runtimeType}');
  }
  return [for (final item in value) readObject(item, what)];
}

T parseResponse<T>(String resource, T Function() parse) {
  try {
    return parse();
  } on FormatException catch (e) {
    if (kDebugMode) log('$resource: ${e.message}', name: 'api');
    throw BadResponseException('$resource: ${e.message}');
  }
}
