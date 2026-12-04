import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../app/session/app_session.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/common_widgets.dart';
import '../domain/entities/attendance_day.dart';
import 'workplace_location.dart';

/// Keldim / Ketdim: aniq GPS, filial radiusi, keyin server.
Future<AttendanceDay?> markAttendance(
  BuildContext context, {
  required bool checkIn,
  WorkplaceLocation? already,
}) async {
  final s = context.session;
  final u = s.user!;
  WorkplaceLocation loc;
  try {
    loc = already ?? await readWorkplaceLocation(u);
  } catch (_) {
    if (context.mounted && !s.isDemo) {
      toast(context, "Joylashuvni aniqlab bo'lmadi. Qayta urinib ko'ring.",
          error: true);
    }
    if (!s.isDemo) return null;
    loc = WorkplaceLocation(
        serviceEnabled: false,
        permission: LocationPermission.denied,
        position: null,
        distanceMeters: null,
        radiusMeters: u.branchRadiusM,
        hasBranch: false);
  }
  if (!context.mounted) return null;

  if (!s.isDemo && (!loc.serviceEnabled || !loc.granted)) {
    if (loc.deniedForever) await Geolocator.openAppSettings();
    if (context.mounted) {
      toast(context, loc.statusText, error: true);
    }
    return null;
  } else if (!s.isDemo && loc.position == null) {
    toast(context, loc.statusText, error: true);
    return null;
  } else if (!s.isDemo && loc.hasBranch && loc.position != null && !loc.inside) {
    final d = loc.distanceMeters!.round();
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: const Icon(Icons.location_off_outlined, size: 36),
        title: const Text('Filial hududidan tashqaridasiz'),
        content: Text(
            'Siz filialdan $d m uzoqdasiz (ruxsat: ${loc.radiusMeters.round()} m, aniqlik ±${loc.position!.accuracy.round()} m). '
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
  final pos = loc.position;

  if (!checkIn) {
    if (!context.mounted) return null;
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
