import 'dart:typed_data';

import '../../domain/entities/camera_pairing.dart';
import '../../domain/repositories/camera_repository.dart';
import '../datasources/camera_data_source.dart';

class CameraRepositoryImpl implements CameraRepository {
  final CameraDataSource _source;
  CameraRepositoryImpl(this._source);

  @override
  Future<CameraPairing> pair(String code) => _source.pair(code);

  @override
  Future<void> sendFrame(String cameraId, Uint8List jpeg) =>
      _source.sendFrame(cameraId, jpeg);
}
