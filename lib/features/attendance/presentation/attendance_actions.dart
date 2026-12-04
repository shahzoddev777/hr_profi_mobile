import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../app/session/app_session.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common_widgets.dart';
import '../domain/entities/attendance_day.dart';

/// Keldim / Ketdim: joylashuvni oladi, filial radiusini (F32: 100 m) tekshiradi, serverga yuboradi.
Future<AttendanceDay?> markAttendance(BuildContext context,
    {required bool checkIn}) async {
  final s = context.session;
  final u = s.user!;
  Position? pos;
  var why = "Joylashuvni aniqlab bo'lmadi. Qayta urinib ko'ring.";
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      why = "Telefonda GPS (joylashuv) o'chiq. Uni yoqing.";
    } else {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        why = "Joylashuvga ruxsat berilmagan. Sozlamalardan ruxsat bering.";
      } else if (perm == LocationPermission.denied) {
        why = "Davomat uchun joylashuvga ruxsat kerak.";
      } else {
        pos = await Geolocator.getCurrentPosition(
                locationSettings:
                    const LocationSettings(accuracy: LocationAccuracy.high))
            .timeout(const Duration(seconds: 12));
      }
    }
  } catch (_) {}

  if (!context.mounted) return null;
  final demo = s.isDemo;

  if (pos == null && !demo) {
    toast(context, why, error: true);
    return null;
  }
  if (pos != null && u.branchLat != null && u.branchLng != null && !demo) {
    final d =
        distanceM(pos.latitude, pos.longitude, u.branchLat!, u.branchLng!);
    if (d > u.branchRadiusM) {
      await showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          icon: const Icon(Icons.location_off_outlined, size: 36),
          title: const Text('Filial hududidan tashqaridasiz'),
          content: Text(
              'Siz filialdan ${d.round()} m uzoqdasiz (ruxsat: ${u.branchRadiusM.round()} m). '
              "Agar filialda bo'lsangiz, \"Davomat muammosi\" so'rovini yuboring."),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Tushunarli'))
          ],
        ),
      );
      return null;
    }
  }

  if (!checkIn) {
    // F32: ketishni tasdiqlash dialogi
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Ishdan ketishni belgilaysizmi?'),
        content: const Text(
            'Smena tugaganini tasdiqlang. Keyin bugungi davomatni o\'zgartirib bo\'lmaydi.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Bekor')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Ha, ketdim')),
        ],
      ),
    );
    if (ok != true) return null;
  }

  try {
    if (!context.mounted) return null;
    final r = await context.attendance
        .check(checkIn: checkIn, lat: pos?.latitude, lng: pos?.longitude);
    if (context.mounted) {
      toast(
          context,
          checkIn
              ? 'Keldingiz: ${hm(r.checkIn)}${r.isLate ? ' · ${r.lateMinutes} daq kechikish' : ''}'
              : 'Ketdingiz: ${hm(r.checkOut)}');
    }
    return r;
  } catch (e) {
    if (context.mounted) toast(context, errorText(e), error: true);
    return null;
  }
}
