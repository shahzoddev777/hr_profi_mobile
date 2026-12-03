List<Map<String, dynamic>> asList(dynamic d) {
  final l = d is Map
      ? (d['items'] ?? d['results'] ?? d['data'] ?? const [])
      : (d ?? const []);
  return (l as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

Map<String, dynamic> asMap(dynamic d) => Map<String, dynamic>.from(d as Map);
