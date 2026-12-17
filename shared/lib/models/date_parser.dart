DateTime parseDateTime(dynamic value, {DateTime? fallback}) {
  if (value == null) return fallback ?? DateTime.now();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? (fallback ?? DateTime.now());
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  try {
    final dynamic dt = value.toDate();
    if (dt is DateTime) return dt;
  } catch (_) {}
  return fallback ?? DateTime.now();
}
