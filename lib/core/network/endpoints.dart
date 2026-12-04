/// HR-Profi backend yo'llari — ilovadagi BARCHA URL shu yerda.
///
/// "aniq" — hujjatlarda ko'rsatilgan. "TAXMIN" — API ma'lumoti kelgach tuzatiladi.
class Endpoints {
  static const meta = '/api/v1/meta'; // aniq (NEW-CLIENT.md, UPGRADE.md)
  static const health = '/api/health/ready'; // aniq (RUNBOOK.md)

  // Kirish (SECURITY.md: access 15 daq, refresh cookie faqat /api/auth yo'lida)
  static const login =
      '/api/auth/login'; // yo'l aniq, so'rov/javob formati TAXMIN
  static const refresh = '/api/auth/refresh'; // yo'l aniq
  static const logout = '/api/auth/logout'; // TAXMIN
  static const me = '/api/v1/auth/me'; // TAXMIN

  // Xodim: davomat (F32)
  static const attendanceToday = '/api/v1/attendance/me/today'; // TAXMIN
  static const attendanceCheck = '/api/v1/attendance/check'; // TAXMIN
  static const attendanceHistory = '/api/v1/attendance/me'; // TAXMIN
  static const attendanceIssues = '/api/v1/attendance/issues'; // TAXMIN
  static const attendanceIssuesMine =
      '/api/v1/attendance/issues/mine'; // TAXMIN

  // Topshiriqlar (F46)
  static const myTasks = '/api/v1/tasks/mine'; // TAXMIN
  static const tasks = '/api/v1/tasks'; // TAXMIN
  static const assignedTasks = '/api/v1/tasks/assigned'; // TAXMIN
  static String taskStatus(int id) => '/api/v1/tasks/$id/status'; // TAXMIN

  // Bildirishnomalar
  static const notifications = '/api/v1/notifications'; // TAXMIN
  static String notificationRead(int id) =>
      '/api/v1/notifications/$id/read'; // TAXMIN

  // Mening chek-listim (F44)
  static const myChecklists = '/api/v1/checklists/my'; // TAXMIN
  static String checklistSubmit(int id) =>
      '/api/v1/checklists/my/$id/submit'; // TAXMIN

  // Hujjatlar kutubxonasi (F45)
  static const library = '/api/v1/library'; // TAXMIN
  static String libraryAck(int id) =>
      '/api/v1/library/$id/acknowledge'; // TAXMIN

  // Rahbar
  static const teamSummary = '/api/v1/attendance/team/summary'; // TAXMIN
  static const team = '/api/v1/attendance/team'; // TAXMIN
  static const approvalsIssues = '/api/v1/attendance/issues/pending'; // TAXMIN
  static const approvalsLeaves =
      '/api/v1/answers/pending'; // TAXMIN (javob olish, F42)
  static String issueDecide(int id) =>
      '/api/v1/attendance/issues/$id/decide'; // TAXMIN
  static String leaveDecide(int id) => '/api/v1/answers/$id/decide'; // TAXMIN

  // HR bo'limi (yon menyu): tuzilma, filiallar va ro'yxat modullari
  static const orgStructure = '/api/v1/org/structure'; // TAXMIN
  static const branches = '/api/v1/org/branches'; // TAXMIN
  static String hrRecords(String section) => '/api/v1/hr/$section'; // TAXMIN

  // Telefon-kamera (KAMERA-TELEFON.md)
  static const cameraPair = '/api/v1/cameras/phone/pair'; // TAXMIN
  static String cameraFrame(String cameraId) =>
      '/api/v1/cameras/phone/$cameraId/frame'; // TAXMIN
}
