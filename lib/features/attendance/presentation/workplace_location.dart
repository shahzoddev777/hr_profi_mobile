import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../auth/domain/entities/user_profile.dart';
import '../../../core/utils/format.dart';

class WorkplaceLocation {
  final bool serviceEnabled;
  final LocationPermission permission;
  final Position? position;
  final double? distanceMeters;
  final double radiusMeters;
  final bool hasBranch;
  final String? error;

  const WorkplaceLocation({
    required this.serviceEnabled,
    required this.permission,
    required this.position,
    required this.distanceMeters,
    required this.radiusMeters,
    required this.hasBranch,
    this.error,
  });

  bool get granted =>
      permission == LocationPermission.always ||
      permission == LocationPermission.whileInUse;

  bool get deniedForever => permission == LocationPermission.deniedForever;

  bool get inside =>
      position != null &&
      hasBranch &&
      distanceMeters != null &&
      distanceMeters! <= radiusMeters;

  /// GPS bor va filial radiusi ichida. Koordinata yo'q bo'lsa, geofence qo'llanmaydi.
  bool get canCheckIn =>
      position != null && serviceEnabled && granted && (!hasBranch || inside);

  String get statusText {
    if (!serviceEnabled) return "Joylashuv xizmati o'chiq. GPS ni yoqing.";
    if (!granted) {
      return "Lokatsiyaga ruxsat berilmadi — tugmani bosing va Ruxsatni tanlang.";
    }
    if (position == null) {
      return error ?? "Joylashuvni aniqlab bo'lmadi. Qayta urinib ko'ring.";
    }
    final acc = position!.accuracy.round();
    if (!hasBranch) {
      return "GPS aniqlandi (±$acc m). Filial koordinatasi yo'q.";
    }
    final d = distanceMeters!.round();
    final r = radiusMeters.round();
    if (inside) return "Filial hududidasiz · $d m · radius $r m · aniqlik ±$acc m";
    return "Filialdan $d m uzoqdasiz (ruxsat $r m, aniqlik ±$acc m)";
  }
}

LocationSettings _settings() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return AndroidSettings(
      accuracy: LocationAccuracy.best,
      forceLocationManager: false,
      timeLimit: const Duration(seconds: 15),
    );
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    return AppleSettings(
      accuracy: LocationAccuracy.best,
      activityType: ActivityType.otherNavigation,
      pauseLocationUpdatesAutomatically: false,
      timeLimit: const Duration(seconds: 15),
    );
  }
  return const LocationSettings(
    accuracy: LocationAccuracy.best,
    timeLimit: Duration(seconds: 15),
  );
}

/// Eng aniq GPS nuqtasini oladi va filial radiusiga solishtiradi.
Future<WorkplaceLocation> readWorkplaceLocation(UserProfile user) async {
  final radius = user.branchRadiusM;
  final hasBranch = user.branchLat != null && user.branchLng != null;
  final service = await Geolocator.isLocationServiceEnabled();
  var perm = await Geolocator.checkPermission();
  if (service && perm == LocationPermission.denied) {
    perm = await Geolocator.requestPermission();
  }
  if (!service ||
      perm == LocationPermission.denied ||
      perm == LocationPermission.deniedForever) {
    return WorkplaceLocation(
      serviceEnabled: service,
      permission: perm,
      position: null,
      distanceMeters: null,
      radiusMeters: radius,
      hasBranch: hasBranch,
    );
  }

  Position? best;
  String? error;
  try {
    for (var i = 0; i < 2; i++) {
      final p = await Geolocator.getCurrentPosition(locationSettings: _settings());
      if (best == null || p.accuracy < best.accuracy) best = p;
      if (p.accuracy <= 25) break;
    }
  } catch (e) {
    error = "Joylashuvni aniqlab bo'lmadi. GPS ni ochiq joyda qayta yoqing.";
  }

  double? dist;
  if (best != null && hasBranch) {
    dist = distanceM(best.latitude, best.longitude, user.branchLat!, user.branchLng!);
  }
  return WorkplaceLocation(
    serviceEnabled: service,
    permission: perm,
    position: best,
    distanceMeters: dist,
    radiusMeters: radius,
    hasBranch: hasBranch,
    error: error,
  );
}
