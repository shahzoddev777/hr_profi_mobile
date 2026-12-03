/// `GET /api/v1/meta` — mijoz brendi va yoqilgan modullar (client.yaml).
class ClientMeta {
  final String client;
  final String brandName;
  final String? tagline;
  final int primaryArgb;
  final int accentArgb;
  final String? version;
  final String? plan;

  /// null — cheklov yo'q (CLIENT-YAML.md: "yozilmagan modul yoqilgan").
  final Set<String>? enabledModules;
  final Set<String> disabledModules;

  const ClientMeta({
    required this.client,
    required this.brandName,
    this.tagline,
    this.primaryArgb = 0xFF0F766E,
    this.accentArgb = 0xFFF97316,
    this.version,
    this.plan,
    this.enabledModules,
    this.disabledModules = const {},
  });

  bool has(String module) {
    if (disabledModules.contains(module)) return false;
    return enabledModules == null || enabledModules!.contains(module);
  }
}
