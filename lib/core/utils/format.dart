import 'dart:math' as math;

const _months = [
  'yanvar',
  'fevral',
  'mart',
  'aprel',
  'may',
  'iyun',
  'iyul',
  'avgust',
  'sentabr',
  'oktabr',
  'noyabr',
  'dekabr'
];
const _monthsCap = [
  'Yanvar',
  'Fevral',
  'Mart',
  'Aprel',
  'May',
  'Iyun',
  'Iyul',
  'Avgust',
  'Sentabr',
  'Oktabr',
  'Noyabr',
  'Dekabr'
];
const _weekdays = [
  'Dushanba',
  'Seshanba',
  'Chorshanba',
  'Payshanba',
  'Juma',
  'Shanba',
  'Yakshanba'
];
const weekdaysShort = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];

String two(int n) => n.toString().padLeft(2, '0');
String hm(DateTime? d) =>
    d == null ? '--:--' : '${two(d.hour)}:${two(d.minute)}';
String dayMonth(DateTime d) => '${d.day}-${_months[d.month - 1]}';
String monthYear(DateTime d) => '${_monthsCap[d.month - 1]} ${d.year}';
String weekday(DateTime d) => _weekdays[d.weekday - 1];
String fullDate(DateTime d) => '${weekday(d)}, ${dayMonth(d)}';
String dmy(DateTime d) => '${two(d.day)}.${two(d.month)}.${d.year}';

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String relative(DateTime d) {
  final now = DateTime.now();
  final diff = now.difference(d);
  if (diff.isNegative) {
    final ahead = d.difference(now);
    if (sameDay(d, now)) return 'bugun ${hm(d)}';
    if (ahead.inDays < 1 || sameDay(d, now.add(const Duration(days: 1))))
      return 'ertaga ${hm(d)}';
    return '${dayMonth(d)} ${hm(d)}';
  }
  if (diff.inMinutes < 1) return 'hozirgina';
  if (diff.inMinutes < 60) return '${diff.inMinutes} daq oldin';
  if (sameDay(d, now)) return 'bugun ${hm(d)}';
  if (sameDay(d, now.subtract(const Duration(days: 1))))
    return 'kecha ${hm(d)}';
  return '${dayMonth(d)} ${hm(d)}';
}

String duration(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  return h > 0 ? '$h soat $m daq' : '$m daq';
}

String greeting() {
  final h = DateTime.now().hour;
  if (h < 5) return 'Xayrli tun';
  if (h < 12) return 'Xayrli tong';
  if (h < 18) return 'Xayrli kun';
  return 'Xayrli kech';
}

/// Ikki nuqta orasidagi masofa (metr), geofence uchun.
double distanceM(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371000.0;
  double rad(double x) => x * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.asin(math.sqrt(a));
}
