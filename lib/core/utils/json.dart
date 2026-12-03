T? pick<T>(Map<String, dynamic> j, List<String> keys) {
  for (final k in keys) {
    final v = j[k];
    if (v is T) return v;
  }
  return null;
}

DateTime? jsonDate(dynamic v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

Map<String, dynamic> asJsonMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

int parseHexArgb(String? hex, int fallback) {
  if (hex == null) return fallback;
  final h = hex.replaceFirst('#', '');
  if (h.length != 6) return fallback;
  final v = int.tryParse(h, radix: 16);
  return v == null ? fallback : (0xFF000000 | v);
}
