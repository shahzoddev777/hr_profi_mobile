/// Yon menyudagi "HR bo'limi" modullari.
///
/// [apiKey] — backenddagi ro'yxat yo'lining oxirgi qismi (Endpoints.hrRecords).
/// [managerOnly] — faqat rahbar (koordinator / mudir / HR) ko'radi.
enum HrSection {
  strategy('strategy', 'Strategiya va maqsadlar'),
  policies('policies', 'Nizom va qoidalar'),
  duties('duties', 'Lavozim majburiyatlari'),

  // Kadr hujjatlari
  orders('orders', 'Buyruqlar'),
  contracts('contracts', 'Mehnat shartnomalari'),
  leaves('leaves', "Ta'tillar"),

  // Rekruting
  vacancies('vacancies', 'Vakansiyalar', managerOnly: true),
  candidates('candidates', 'Nomzodlar', managerOnly: true),
  interviews('interviews', 'Suhbatlar', managerOnly: true),

  // Preboarding
  newcomers('newcomers', 'Yangi xodimlar', managerOnly: true),
  adaptation('adaptation', 'Adaptatsiya rejasi'),

  // Rivojlanish
  trainings('trainings', "O'quv kurslari"),
  assessments('assessments', 'Attestatsiya');

  final String apiKey;
  final String title;
  final bool managerOnly;
  const HrSection(this.apiKey, this.title, {this.managerOnly = false});
}
