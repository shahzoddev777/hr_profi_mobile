import 'dart:typed_data';

import '../entities/camera_pairing.dart';

abstract class CameraRepository {
  Future<CameraPairing> pair(String code);
  Future<void> sendFrame(String cameraId, Uint8List jpeg);
}
