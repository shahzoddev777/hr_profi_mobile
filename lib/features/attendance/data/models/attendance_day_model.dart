import '../../../../core/utils/json.dart';
import '../../domain/entities/attendance_day.dart';

class AttendanceDayModel {
  static AttendanceDay fromJson(Map<String, dynamic> j) => AttendanceDay(
        date: jsonDate(j['date']) ?? DateTime.now(),
        checkIn: jsonDate(j['check_in'] ?? j['came_at']),
        checkOut: jsonDate(j['check_out'] ?? j['left_at']),
        lateMinutes: (pick<num>(j, ['late_minutes', 'late']) ?? 0).toInt(),
        shift: pick<String>(j, ['shift', 'shift_name']),
        absent: j['absent'] == true,
      );
}
