typedef RepositoryMap = Map<String, dynamic>;

int readInt(RepositoryMap map, String key, {int defaultValue = 0}) {
  final val = map[key];
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val) ?? defaultValue;
  return defaultValue;
}

double readDouble(RepositoryMap map, String key, {double defaultValue = 0.0}) {
  final val = map[key];
  if (val is double) return val;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val) ?? defaultValue;
  return defaultValue;
}

String readText(RepositoryMap map, String key, {String defaultValue = ''}) {
  final val = map[key];
  if (val == null) return defaultValue;
  return val.toString();
}

DateTime? readDate(RepositoryMap map, String key) {
  final val = map[key];
  if (val == null) return null;
  if (val is DateTime) return val;
  if (val is String && val.isNotEmpty) {
    return DateTime.tryParse(val);
  }
  return null;
}
