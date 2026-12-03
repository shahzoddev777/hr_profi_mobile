import '../../../../core/utils/json.dart';
import '../../domain/entities/client_meta.dart';

class ClientMetaModel {
  static ClientMeta fromJson(Map<String, dynamic> j) {
    final brand = asJsonMap(j['brand']);
    Set<String>? enabled;
    final disabled = <String>{};
    final m = j['modules'];
    if (m is Map) {
      m.forEach((k, v) {
        if (v == false) disabled.add('$k');
      });
    } else if (m is List) {
      enabled = m.map((e) => '$e').toSet();
    }
    return ClientMeta(
      client: pick<String>(j, ['client', 'name']) ?? 'hr-profi',
      brandName: pick<String>(brand, ['name']) ?? 'HR-Profi',
      tagline: pick<String>(brand, ['tagline']),
      primaryArgb: parseHexArgb(pick<String>(brand, ['primary']), 0xFF0F766E),
      accentArgb: parseHexArgb(pick<String>(brand, ['accent']), 0xFFF97316),
      version: pick<String>(j, ['version']),
      plan: pick<String>(j, ['plan']),
      enabledModules: enabled,
      disabledModules: disabled,
    );
  }
}
