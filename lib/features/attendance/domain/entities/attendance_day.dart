class AttendanceDay {
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int lateMinutes;
  final String? shift;
  final bool absent;

  const AttendanceDay({
    required this.date,
    this.checkIn,
    this.checkOut,
    this.lateMinutes = 0,
    this.shift,
    this.absent = false,
  });

  bool get isLate => lateMinutes > 0;
  bool get atWork => checkIn != null && checkOut == null;

  Duration get worked {
    if (checkIn == null) return Duration.zero;
    return (checkOut ?? DateTime.now()).difference(checkIn!);
  }
}
