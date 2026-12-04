/// HR modulidagi bitta yozuv: hujjat, buyruq, vakansiya, kurs, maqsad va h.k.
/// Barcha ro'yxat modullari shu umumiy shaklda keladi.
class HrRecord {
  final int id;
  final String title;
  final String? subtitle;

  /// Holat matni ("Faol", "Kutilmoqda", "Yopilgan"...) — filtr chiplari shundan quriladi.
  final String? status;
  final HrTone tone;
  final DateTime? date;

  /// 0..1 — maqsad yoki kurs bajarilishi. null bo'lsa ko'rsatilmaydi.
  final double? progress;
  final String? body;

  /// Qo'shimcha maydonlar: "Mas'ul" → "Malika Rahimova", "Muddat" → "31.12.2026".
  final Map<String, String> fields;

  const HrRecord({
    required this.id,
    required this.title,
    this.subtitle,
    this.status,
    this.tone = HrTone.neutral,
    this.date,
    this.progress,
    this.body,
    this.fields = const {},
  });
}

/// Holat rangi (UI qatlami rangga aylantiradi).
enum HrTone { neutral, success, warning, danger, info }
