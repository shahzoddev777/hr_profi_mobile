import 'dart:typed_data';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/camera_pairing.dart';

abstract class CameraDataSource {
  Future<CameraPairing> pair(String code);
  Future<void> sendFrame(String cameraId, Uint8List jpeg);
}

class CameraApiDataSource implements CameraDataSource {
  final ApiClient api;
  CameraApiDataSource(this.api);

  @override
  Future<CameraPairing> pair(String code) async {
    final j = asMap(await api.post(Endpoints.cameraPair, {'code': code}));
    return CameraPairing(
        cameraId: '${j['id'] ?? j['camera_id']}',
        name: '${j['name'] ?? 'Telefon kamera'}');
  }

  @override
  Future<void> sendFrame(String cameraId, Uint8List jpeg) async {
    await api.postJpeg(Endpoints.cameraFrame(cameraId), jpeg);
  }
}

class CameraDemoDataSource implements CameraDataSource {
  final DemoStore store;
  CameraDemoDataSource(this.store);

  @override
  Future<CameraPairing> pair(String code) => store.pairCamera(code);

  @override
  Future<void> sendFrame(String cameraId, Uint8List jpeg) =>
      store.sendFrame(cameraId, jpeg);
}
