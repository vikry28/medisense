library;

String? asString(Object? value) {
  if (value == null) return null;
  return value.toString();
}

int? asInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? asDouble(Object? value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

bool asBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) return value.toLowerCase() == 'true';
  return fallback;
}

DateTime? asDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value.toUtc();
  final parsed = DateTime.tryParse(value.toString());
  return parsed?.toUtc();
}

DateTime asDateRequired(Object? value, String field) {
  final parsed = asDate(value);
  if (parsed == null) {
    throw FormatException('Missing or invalid timestamp for "$field".');
  }
  return parsed;
}

List<int> asIntList(Object? value) {
  if (value is List) {
    return value
        .map((dynamic item) => asInt(item) ?? 0)
        .toList(growable: false);
  }
  return const <int>[];
}

Map<String, dynamic> asJsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map(
      (Object? key, Object? item) => MapEntry(key.toString(), item),
    );
  }
  return <String, dynamic>{};
}
