import '../../domain/entities/hr_record.dart';
import '../../domain/entities/hr_section.dart';
import '../../domain/entities/org_unit.dart';

/// HR bo'limi uchun namunaviy ma'lumot (dorixona tarmog'i).
class HrDemoData {
  static DateTime _d(int daysAgo) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day - daysAgo, 10);
  }

  static String _dmy(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  static const structure = OrgUnit(
    id: 1,
    name: 'HR-Profi dorixonalar tarmog\'i',
    head: 'Rustam Karimov',
    headPosition: 'Bosh direktor',
    staffCount: 3,
    children: [
      OrgUnit(
        id: 10,
        name: 'Operatsion boshqarma',
        head: 'Bobur Toshmatov',
        headPosition: 'Hududiy koordinator',
        staffCount: 2,
        children: [
          OrgUnit(
              id: 11,
              name: '7-filial (Chilonzor)',
              head: 'Gulnora Ismoilova',
              headPosition: 'Mudir',
              staffCount: 9),
          OrgUnit(
              id: 12,
              name: '12-filial (Yunusobod)',
              head: 'Otabek Yusupov',
              headPosition: 'Mudir v.b.',
              staffCount: 7),
          OrgUnit(
              id: 13,
              name: '21-filial (Sergeli)',
              head: 'Nodira Saidova',
              headPosition: 'Mudir',
              staffCount: 6),
        ],
      ),
      OrgUnit(
        id: 20,
        name: 'HR bo\'limi',
        head: 'Malika Rahimova',
        headPosition: 'HR menejer',
        staffCount: 3,
        children: [
          OrgUnit(
              id: 21,
              name: 'Rekruting guruhi',
              head: 'Shahnoza Abdullayeva',
              headPosition: 'Rekruter',
              staffCount: 2),
          OrgUnit(
              id: 22,
              name: 'O\'qitish va rivojlanish',
              head: 'Diyor Mirzayev',
              headPosition: 'Trener',
              staffCount: 2),
        ],
      ),
      OrgUnit(
        id: 30,
        name: 'Moliya va buxgalteriya',
        head: 'Feruza Xolmatova',
        headPosition: 'Bosh buxgalter',
        staffCount: 4,
      ),
      OrgUnit(
        id: 40,
        name: 'Ombor va logistika',
        head: 'Akmal Ergashev',
        headPosition: 'Ombor mudiri',
        staffCount: 6,
      ),
    ],
  );

  static const branches = [
    BranchLocation(
      id: 11,
      name: '7-filial (Chilonzor)',
      address: 'Toshkent, Chilonzor tumani, Bunyodkor ko\'chasi, 12',
      lat: 41.2755,
      lng: 69.2040,
      manager: 'Gulnora Ismoilova',
      phone: '+998 71 200 07 07',
      workHours: '08:00 – 22:00',
      staffCount: 9,
      presentToday: 7,
    ),
    BranchLocation(
      id: 12,
      name: '12-filial (Yunusobod)',
      address: 'Toshkent, Yunusobod tumani, Amir Temur ko\'chasi, 108',
      lat: 41.3650,
      lng: 69.2870,
      manager: 'Otabek Yusupov',
      phone: '+998 71 200 12 12',
      workHours: '24/7',
      staffCount: 7,
      presentToday: 5,
    ),
    BranchLocation(
      id: 13,
      name: '21-filial (Sergeli)',
      address: 'Toshkent, Sergeli tumani, Yangi Sergeli ko\'chasi, 5',
      lat: 41.2240,
      lng: 69.2200,
      radiusM: 150,
      manager: 'Nodira Saidova',
      phone: '+998 71 200 21 21',
      workHours: '08:00 – 21:00',
      staffCount: 6,
      presentToday: 6,
    ),
  ];

  static List<HrRecord> records(HrSection s) => switch (s) {
        HrSection.strategy => _strategy(),
        HrSection.policies => _policies(),
        HrSection.duties => _duties(),
        HrSection.orders => _orders(),
        HrSection.contracts => _contracts(),
        HrSection.leaves => _leaves(),
        HrSection.vacancies => _vacancies(),
        HrSection.candidates => _candidates(),
        HrSection.interviews => _interviews(),
        HrSection.newcomers => _newcomers(),
        HrSection.adaptation => _adaptation(),
        HrSection.trainings => _trainings(),
        HrSection.assessments => _assessments(),
      };

  static List<HrRecord> _strategy() {
    final year = DateTime.now().year;
    return [
      HrRecord(
          id: 1,
          title: 'Xodimlar qo\'nimsizligini 15% gacha kamaytirish',
          subtitle: 'Kompaniya maqsadi · $year',
          status: 'Jarayonda',
          tone: HrTone.warning,
          progress: 0.62,
          body:
              'Yangi xodimlar uchun adaptatsiya dasturi, ochiq motivatsiya tizimi va har chorakda so\'rovnoma orqali.',
          fields: {'Mas\'ul': 'Malika Rahimova', 'Muddat': '31.12.$year'}),
      HrRecord(
          id: 2,
          title: 'Davomat intizomi 95% dan yuqori',
          subtitle: 'Operatsion maqsad',
          status: 'Jarayonda',
          tone: HrTone.warning,
          progress: 0.88,
          body:
              'Face ID orqali davomat, kechikishlar bo\'yicha haftalik hisobot, rahbarlar uchun ogohlantirishlar.',
          fields: {'Mas\'ul': 'Bobur Toshmatov', 'Joriy ko\'rsatkich': '91%'}),
      HrRecord(
          id: 3,
          title: 'Barcha farmatsevtlar GPP attestatsiyasidan o\'tsin',
          subtitle: 'Rivojlanish maqsadi',
          status: 'Bajarildi',
          tone: HrTone.success,
          progress: 1,
          fields: {'Mas\'ul': 'Diyor Mirzayev', 'Natija': '22 / 22 xodim'}),
      HrRecord(
          id: 4,
          title: '2 ta yangi filial ochish',
          subtitle: 'Biznes maqsadi',
          status: 'Rejada',
          tone: HrTone.info,
          progress: 0.2,
          body:
              'Har bir yangi filial uchun 6 nafar xodim yollash va o\'qitish rejasi tuziladi.',
          fields: {'Mas\'ul': 'Rustam Karimov', 'Muddat': '30.06.${year + 1}'}),
    ];
  }

  static List<HrRecord> _policies() => [
        HrRecord(
            id: 11,
            title: 'Ichki mehnat tartibi qoidalari',
            subtitle: 'Nizom · 2-tahrir',
            status: 'Amalda',
            tone: HrTone.success,
            date: _d(40),
            body:
                '1. Ish kuni smena jadvaliga ko\'ra boshlanadi.\n2. Kechikish 10 daqiqadan oshsa intizomiy holat hisoblanadi.\n3. Ishdan ketish Face ID yoki ilova orqali belgilanadi.\n4. Forma kiyimi va bejik majburiy.',
            fields: {
              'Tasdiqlagan': 'Bosh direktor',
              'Kuchga kirgan': _dmy(_d(40))
            }),
        HrRecord(
            id: 12,
            title: 'Davomat va kechikishlar nizomi',
            subtitle: 'Nizom',
            status: 'Amalda',
            tone: HrTone.success,
            date: _d(90),
            body:
                'Davomat filial hududida (100 m radius) belgilanadi. Texnik nosozlikda "Davomat muammosi" so\'rovi 8 soat ichida yuboriladi.',
            fields: {'Tasdiqlagan': 'HR bo\'limi'}),
        HrRecord(
            id: 13,
            title: 'Dori vositalarini saqlash qoidalari (GPP)',
            subtitle: 'Qoida',
            status: 'Amalda',
            tone: HrTone.success,
            date: _d(200),
            body:
                'Sovuq zanjiri: +2…+8 °C. Harorat jurnali kuniga 2 marta to\'ldiriladi. Muddati o\'tgan dorilar alohida karantin javonida saqlanadi.'),
        HrRecord(
            id: 14,
            title: 'Korporativ odob-axloq kodeksi',
            subtitle: 'Qoida · yangi tahrir',
            status: 'Kelishuvda',
            tone: HrTone.warning,
            date: _d(3),
            body:
                'Mijozlar bilan muomala, kiyinish qoidalari, ijtimoiy tarmoqlardagi xulq-atvor.'),
      ];

  static List<HrRecord> _duties() => [
        const HrRecord(
            id: 21,
            title: 'Farmatsevt',
            subtitle: 'Filial xodimi',
            status: 'Tasdiqlangan',
            tone: HrTone.success,
            body:
                '• Retsept bo\'yicha dori berish va maslahat\n• Sovuq zanjiri jurnalini yuritish\n• Kassa va vitrinani tartibda saqlash\n• Smena oxirida qoldiqlarni tekshirish',
            fields: {
              'Bo\'ysunadi': 'Filial mudiri',
              'Talab': 'Farmatsevtika ma\'lumoti'
            }),
        const HrRecord(
            id: 22,
            title: 'Katta farmatsevt',
            subtitle: 'Filial xodimi',
            status: 'Tasdiqlangan',
            tone: HrTone.success,
            body:
                '• Farmatsevt vazifalari\n• Stajyorlarni o\'qitish\n• Smena jadvalini tuzishda ishtirok\n• Mudir yo\'qligida filialni boshqarish',
            fields: {
              'Bo\'ysunadi': 'Filial mudiri',
              'Tajriba': 'kamida 2 yil'
            }),
        const HrRecord(
            id: 23,
            title: 'Filial mudiri',
            subtitle: 'Rahbar',
            status: 'Tasdiqlangan',
            tone: HrTone.success,
            body:
                '• Filial xodimlarini boshqarish va davomatini nazorat qilish\n• Davomat muammolarini tasdiqlash\n• Buyurtma va inventarizatsiya\n• Oylik hisobot',
            fields: {'Bo\'ysunadi': 'Hududiy koordinator'}),
        const HrRecord(
            id: 24,
            title: 'Kassir',
            subtitle: 'Filial xodimi',
            status: 'Qayta ko\'rilmoqda',
            tone: HrTone.warning,
            body:
                '• Kassa operatsiyalari\n• Kunlik kassa hisobotini topshirish',
            fields: {'Bo\'ysunadi': 'Filial mudiri'}),
      ];

  static List<HrRecord> _orders() => [
        HrRecord(
            id: 31,
            title: '№ 112-K · Ishga qabul qilish',
            subtitle: 'Sevara Nazarova — Stajyor, 12-filial',
            status: 'Imzolangan',
            tone: HrTone.success,
            date: _d(12)),
        HrRecord(
            id: 32,
            title: '№ 113-K · Mehnat ta\'tili berish',
            subtitle: 'Nodira Saidova — 15 kun',
            status: 'Imzolangan',
            tone: HrTone.success,
            date: _d(8)),
        HrRecord(
            id: 33,
            title: '№ 114-K · Boshqa filialga o\'tkazish',
            subtitle: 'Jasur Aliyev — 7-filialdan 21-filialga',
            status: 'Imzo kutilmoqda',
            tone: HrTone.warning,
            date: _d(1)),
        HrRecord(
            id: 34,
            title: '№ 108-K · Rag\'batlantirish',
            subtitle: 'Gulnora Ismoilova — oylik mukofot',
            status: 'Imzolangan',
            tone: HrTone.success,
            date: _d(30)),
      ];

  static List<HrRecord> _contracts() => [
        HrRecord(
            id: 41,
            title: 'Dilnoza Karimova',
            subtitle: 'Farmatsevt · muddatsiz',
            status: 'Amalda',
            tone: HrTone.success,
            date: _d(420),
            fields: {'Shartnoma №': 'MSh-0457', 'Boshlangan': _dmy(_d(420))}),
        HrRecord(
            id: 42,
            title: 'Sevara Nazarova',
            subtitle: 'Stajyor · 3 oylik sinov muddati',
            status: 'Sinov muddati',
            tone: HrTone.info,
            date: _d(12),
            fields: {
              'Shartnoma №': 'MSh-0512',
              'Sinov tugaydi': _dmy(_d(-78))
            }),
        HrRecord(
            id: 43,
            title: 'Sardor Qodirov',
            subtitle: 'Farmatsevt · 1 yillik',
            status: 'Muddati tugayapti',
            tone: HrTone.danger,
            date: _d(350),
            fields: {'Shartnoma №': 'MSh-0398', 'Tugaydi': _dmy(_d(-15))}),
      ];

  static List<HrRecord> _leaves() => [
        HrRecord(
            id: 51,
            title: 'Nodira Saidova',
            subtitle: 'Mehnat ta\'tili · 15 kun',
            status: 'Ta\'tilda',
            tone: HrTone.info,
            date: _d(5),
            fields: {'Boshlanishi': _dmy(_d(5)), 'Tugashi': _dmy(_d(-10))}),
        HrRecord(
            id: 52,
            title: 'Aziz Rahmonov',
            subtitle: 'Mehnat ta\'tili · 10 kun',
            status: 'Rejada',
            tone: HrTone.warning,
            date: _d(-20),
            fields: {'Boshlanishi': _dmy(_d(-20)), 'Tugashi': _dmy(_d(-30))}),
        HrRecord(
            id: 53,
            title: 'Otabek Yusupov',
            subtitle: 'Kasallik varaqasi · 3 kun',
            status: 'Yopilgan',
            tone: HrTone.success,
            date: _d(18)),
      ];

  static List<HrRecord> _vacancies() => [
        HrRecord(
            id: 61,
            title: 'Farmatsevt',
            subtitle: '21-filial (Sergeli) · 2 o\'rin',
            status: 'Ochiq',
            tone: HrTone.success,
            date: _d(6),
            fields: {
              'Maosh': '6–8 mln so\'m',
              'Nomzodlar': '9',
              'Rekruter': 'Shahnoza Abdullayeva'
            }),
        HrRecord(
            id: 62,
            title: 'Kassir',
            subtitle: '12-filial (Yunusobod) · 1 o\'rin',
            status: 'Ochiq',
            tone: HrTone.success,
            date: _d(2),
            fields: {'Maosh': '4–5 mln so\'m', 'Nomzodlar': '4'}),
        HrRecord(
            id: 63,
            title: 'Katta farmatsevt',
            subtitle: '7-filial (Chilonzor)',
            status: 'Yopilgan',
            tone: HrTone.neutral,
            date: _d(40),
            fields: {'Natija': 'Jasur Aliyev qabul qilindi'}),
      ];

  static List<HrRecord> _candidates() => [
        HrRecord(
            id: 71,
            title: 'Kamola Yo\'ldosheva',
            subtitle: 'Farmatsevt · 3 yil tajriba',
            status: 'Suhbat',
            tone: HrTone.info,
            date: _d(1),
            fields: {
              'Vakansiya': 'Farmatsevt, 21-filial',
              'Telefon': '+998 90 410 22 33'
            }),
        HrRecord(
            id: 72,
            title: 'Bekzod Nurmatov',
            subtitle: 'Farmatsevt · yangi bitiruvchi',
            status: 'Yangi',
            tone: HrTone.neutral,
            date: _d(0),
            fields: {'Vakansiya': 'Farmatsevt, 21-filial'}),
        HrRecord(
            id: 73,
            title: 'Madina Qosimova',
            subtitle: 'Kassir · 1 yil tajriba',
            status: 'Taklif yuborildi',
            tone: HrTone.success,
            date: _d(3),
            fields: {'Vakansiya': 'Kassir, 12-filial'}),
        HrRecord(
            id: 74,
            title: 'Ulug\'bek Saidov',
            subtitle: 'Farmatsevt',
            status: 'Rad etildi',
            tone: HrTone.danger,
            date: _d(9)),
      ];

  static List<HrRecord> _interviews() => [
        HrRecord(
            id: 81,
            title: 'Kamola Yo\'ldosheva',
            subtitle: 'Farmatsevt · 2-bosqich',
            status: 'Bugun',
            tone: HrTone.warning,
            date: DateTime.now(),
            fields: {
              'Vaqt': '15:00',
              'Joy': 'Bosh ofis, 3-xona',
              'Suhbatdosh': 'Malika Rahimova'
            }),
        HrRecord(
            id: 82,
            title: 'Bekzod Nurmatov',
            subtitle: 'Farmatsevt · 1-bosqich',
            status: 'Rejada',
            tone: HrTone.info,
            date: _d(-2),
            fields: {'Vaqt': '11:00', 'Format': 'Onlayn'}),
        HrRecord(
            id: 83,
            title: 'Madina Qosimova',
            subtitle: 'Kassir · yakuniy',
            status: 'O\'tdi',
            tone: HrTone.success,
            date: _d(4),
            fields: {'Baho': '4.6 / 5'}),
      ];

  static List<HrRecord> _newcomers() => [
        HrRecord(
            id: 91,
            title: 'Sevara Nazarova',
            subtitle: 'Stajyor · 12-filial',
            status: 'Adaptatsiyada',
            tone: HrTone.info,
            progress: 0.45,
            date: _d(12),
            fields: {'Murabbiy': 'Jasur Aliyev', 'Boshlagan': _dmy(_d(12))}),
        HrRecord(
            id: 92,
            title: 'Madina Qosimova',
            subtitle: 'Kassir · 12-filial',
            status: 'Hujjatlar yig\'ilmoqda',
            tone: HrTone.warning,
            progress: 0.15,
            date: _d(-5),
            fields: {'Ishga chiqadi': _dmy(_d(-5))}),
      ];

  static List<HrRecord> _adaptation() => [
        const HrRecord(
            id: 101,
            title: '1-kun: Tanishuv',
            subtitle: 'Filial, jamoa, ichki tartib qoidalari',
            status: 'Bajarildi',
            tone: HrTone.success,
            progress: 1),
        const HrRecord(
            id: 102,
            title: '1-hafta: Ish joyida o\'qitish',
            subtitle: 'Kassa, vitrina, sovuq zanjiri',
            status: 'Bajarildi',
            tone: HrTone.success,
            progress: 1),
        const HrRecord(
            id: 103,
            title: '1-oy: Mustaqil smena',
            subtitle: 'Murabbiy nazoratida ishlash',
            status: 'Jarayonda',
            tone: HrTone.warning,
            progress: 0.5),
        const HrRecord(
            id: 104,
            title: '3-oy: Sinov muddati yakuni',
            subtitle: 'GPP testi va rahbar bahosi',
            status: 'Kutilmoqda',
            tone: HrTone.neutral,
            progress: 0),
      ];

  static List<HrRecord> _trainings() => [
        HrRecord(
            id: 111,
            title: 'GPP: Dorixona amaliyoti standartlari',
            subtitle: '6 dars · 20 savollik test',
            status: 'Jarayonda',
            tone: HrTone.warning,
            progress: 0.66,
            date: _d(-3),
            fields: {'Muddat': _dmy(_d(-3)), 'O\'tish bali': '70'}),
        const HrRecord(
            id: 112,
            title: 'Mijozlar bilan muloqot',
            subtitle: '4 dars',
            status: 'Tugatilgan',
            tone: HrTone.success,
            progress: 1,
            fields: {'Natija': '92 ball'}),
        const HrRecord(
            id: 113,
            title: 'Yangi dori vositalari: 2026 yil',
            subtitle: '3 dars · ixtiyoriy',
            status: 'Boshlanmagan',
            tone: HrTone.neutral,
            progress: 0),
      ];

  static List<HrRecord> _assessments() => [
        HrRecord(
            id: 121,
            title: 'Yillik attestatsiya',
            subtitle: 'Barcha farmatsevtlar',
            status: 'Rejada',
            tone: HrTone.info,
            date: _d(-25),
            fields: {'Sana': _dmy(_d(-25)), 'Komissiya': 'HR + koordinator'}),
        HrRecord(
            id: 122,
            title: 'Choraklik KPI bahosi',
            subtitle:
                'Davomat 30% · o\'qish 20% · attestatsiya 30% · intizom 20%',
            status: 'Yakunlangan',
            tone: HrTone.success,
            date: _d(20),
            progress: 0.84,
            fields: {'O\'rtacha baho': '84 / 100'}),
      ];
}
