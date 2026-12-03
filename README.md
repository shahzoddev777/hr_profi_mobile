# HR-Profi mobil ilovasi (Flutter)

HR-Profi (vaksinaHR) platformasining mobil ilovasi. Bitta ilovada ikki xil profil bor, kirgan foydalanuvchining roliga qarab ochiladi:

| Xodim | Rahbar (koordinator / mudir / HR) |
|---|---|
| Asosiy: bugungi davomat, Keldim/Ketdim, statistika, chek-list, topshiriqlar | Panel: davomat %, Ishda / Kechikkan / Kelmagan / Tasdiq kutmoqda, diqqat talab qiluvchilar, haftalik grafik, topshiriqlar holati |
| Davomat: oy kalendari, tarix, "Davomat muammosi" so'rovi (F32 zanjiri) | Jamoa: qidiruv, holat bo'yicha filtr, filiallar kesimi, xodim kartasi (yig'ma baho, kechikishlar) |
| Topshiriqlar: Yangi → Qabul → Jarayonda → Tekshiruvda (F46) | Tasdiqlash: davomat muammolari va javob olish so'rovlari (8 soat qoidasi, F42) |
| Bildirishnomalar | Bergan topshiriqlarim + yangi topshiriq (bir nechta mas'ul, butun filial) |
| Profil: chek-listim (F44), hujjatlar kutubxonasi "tanishdim" (F45) | Profil: boshqaradigan filiallar, kamera rejimi (KAMERA-TELEFON.md) |

## Ishga tushirish

```bash
flutter pub get
flutter run                       # telefon yoki emulyator
flutter build apk --release       # Android
flutter build web --no-web-resources-cdn
```

Kirish ekranida **Demo rejim → Xodim / Rahbar** tugmalari backendsiz ishlaydi. Webda `?demo=employee` va `?demo=manager` ham shu ishni qiladi.

## Tuzilma

```
lib/
  core/
    endpoints.dart        # BARCHA API yo'llari (TAXMIN deb belgilanganlari tuzatiladi)
    api_client.dart       # HTTP: X-Requested-With (CSRF), 15 daq token + refresh cookie, xato kodlari
    api_repository.dart   # haqiqiy backend
    demo_repository.dart  # namunaviy ma'lumot
    repository.dart       # interfeys: ekranlar faqat shuni biladi
    models.dart           # fromJson lar (maydon nomlari API bo'yicha moslanadi)
    session.dart          # kim kirgan, qaysi profil, badge lar
  ui/                     # dizayn tizimi: tema (Inter shrifti), kartalar, KPI, pill, ring, grafik
  screens/
    auth/ employee/ manager/ shared/
```

## API ulash (API ma'lumoti kelgach)

Hujjatlardan aniq bo'lganlari: `GET /api/v1/meta`, `GET /api/health/ready`, `/api/auth/login`, `/api/auth/refresh`, `X-Requested-With` sarlavhasi, xato kodlari (`module_disabled`, `license_expired`, `seat_limit`, `too_many_attempts`, `rate_limited`).
Qolgan yo'llar `endpoints.dart` da **TAXMIN** deb belgilangan. Ularni moslash uchun faqat `endpoints.dart`, `api_repository.dart` va `models.dart` dagi `fromJson` lar o'zgaradi, ekranlar o'zgarmaydi.

Rol: `UserProfile.fromJson` foydalanuvchini `roles` / `permissions` bo'yicha rahbar yoki xodim deb belgilaydi. Bu qoida ham API ma'lumotiga qarab aniqlashtiriladi.

## Productiondan oldin

- Tokenlarni `shared_preferences` o'rniga `flutter_secure_storage` da saqlash.
- Brend logosi (F47) va ilova ikonkalari.
- Push-bildirishnomalar (FCM) — backendda qo'llab-quvvatlash kerak.
