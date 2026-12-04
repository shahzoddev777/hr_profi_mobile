/// Backend xatosi. Hujjatlardagi kodlar: module_disabled, license_expired (403),
/// seat_limit, batch_in_use (409), too_many_attempts, rate_limited (429).
class ApiException implements Exception {
  final int status;
  final String? code;
  final String message;
  ApiException(this.status, this.code, this.message);

  String get userMessage {
    switch (code) {
      case 'module_disabled':
        return "Bu modul sizning tarifingizda yoqilmagan.";
      case 'license_expired':
        return 'Litsenziya muddati tugagan. Administratorga murojaat qiling.';
      case 'seat_limit':
        return 'Foydalanuvchilar soni chegarasiga yetildi.';
      case 'too_many_attempts':
        return "Juda ko'p urinish. Birozdan keyin qayta urinib ko'ring.";
      case 'rate_limited':
        return "So'rovlar juda ko'p. Bir daqiqadan keyin urinib ko'ring.";
    }
    if (status == 401) {
      return "Login yoki parol noto'g'ri, yoki sessiya tugagan.";
    }
    if (status == 0) return "Serverga ulanib bo'lmadi. Internetni tekshiring.";
    return message;
  }

  @override
  String toString() => 'ApiException($status, $code, $message)';
}
