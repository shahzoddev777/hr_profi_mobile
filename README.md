# HR-Profi mobil ilovasi (Flutter)

HR-Profi (vaksinaHR) platformasining mobil ilovasi. Bitta ilovada ikki xil profil bor, kirgan foydalanuvchining roliga qarab ochiladi:

| Xodim | Rahbar (koordinator / mudir / HR) |
|---|---|
| Asosiy: bugungi davomat, Keldim/Ketdim, statistika, chek-list, topshiriqlar | Panel: davomat %, Ishda / Kechikkan / Kelmagan / Tasdiq kutmoqda, diqqat talab qiluvchilar, haftalik grafik, topshiriqlar holati |
| Davomat: oy kalendari, tarix, "Davomat muammosi" so'rovi (F32 zanjiri) | Jamoa: qidiruv, holat bo'yicha filtr, filiallar kesimi, xodim kartasi (yig'ma baho, kechikishlar) |
| Topshiriqlar: Yangi → Qabul → Jarayonda → Tekshiruvda (F46) | Tasdiqlash: davomat muammolari va javob olish so'rovlari (8 soat qoidasi, F42) |
| Chek-list: kunlik va haftalik ro'yxat (bildirishnomalar bosh sahifadagi qo'ng'iroqchada) | Bergan topshiriqlarim + yangi topshiriq (bir nechta mas'ul, butun filial) |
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

Clean Architecture: ekran use case chaqiradi, use case repository interfeysini chaqiradi, data qatlami API yoki demo manbani ulaydi.

```
lib/
  app/                    # composition root: sessiya, DI, shell
  core/                   # tarmoq, xato, format, umumiy UI
  data/demo/              # namunaviy xotira (feature lar baham ko'radi)
  features/<feature>/
    domain/entities
    domain/repositories   # interfeys
    domain/usecases
    data/models           # fromJson
    data/datasources      # API va demo
    data/repositories     # interfeysni amalga oshiradi
    presentation/pages
```

Feature lar: auth, attendance, approvals, tasks, notifications, checklists, library, team, camera, home.

## API ulash (API ma'lumoti kelgach)

Hujjatlardan aniq bo'lganlari: `GET /api/v1/meta`, `GET /api/health/ready`, `/api/auth/login`, `/api/auth/refresh`, `X-Requested-With` sarlavhasi, xato kodlari (`module_disabled`, `license_expired`, `seat_limit`, `too_many_attempts`, `rate_limited`).
Qolgan yo'llar `lib/core/network/endpoints.dart` da **TAXMIN** deb belgilangan. Ularni moslash uchun endpoint, shu feature dagi data source va `fromJson` o'zgaradi, ekranlar o'zgarmaydi.

Rol: `UserProfileModel.fromJson` foydalanuvchini `roles` / `permissions` bo'yicha rahbar yoki xodim deb belgilaydi. Bu qoida ham API ma'lumotiga qarab aniqlashtiriladi.

## Productiondan oldin

- Tokenlarni `shared_preferences` o'rniga `flutter_secure_storage` da saqlash.
- Brend logosi (F47) va ilova ikonkalari.
- Push-bildirishnomalar (FCM) — backendda qo'llab-quvvatlash kerak.
