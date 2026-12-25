import 'dart:convert';

/// Decodes [source] as a JSON object.
Map<String, Object?> decodeObject(String source) =>
    asObject(jsonDecode(source), 'document');

/// Checks that [value] is a JSON object.
Map<String, Object?> asObject(Object? value, String what) {
  if (value is Map<String, Object?>) return value;
  throw FormatException('$what must be an object');
}

/// Reads the field [key] as a [T].
T read<T>(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('"$key" is missing or has the wrong type');
}

/// Rejects documents written in a format this version does not know.
void checkVersion(Map<String, Object?> json) {
  if (json['version'] != 1) {
    throw const FormatException('unsupported or missing "version"');
  }
}
