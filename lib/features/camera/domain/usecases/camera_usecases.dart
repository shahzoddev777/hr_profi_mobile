import 'dart:typed_data';

import '../../../../core/usecase/usecase.dart';
import '../entities/camera_pairing.dart';
import '../repositories/camera_repository.dart';

class SendFrameParams {
  final String cameraId;
  final Uint8List jpeg;
  const SendFrameParams(this.cameraId, this.jpeg);
}

class PairCamera implements UseCase<CameraPairing, String> {
  final CameraRepository _repo;
  PairCamera(this._repo);
  @override
  Future<CameraPairing> call(String code) => _repo.pair(code);
}

class SendCameraFrame implements UseCase<void, SendFrameParams> {
  final CameraRepository _repo;
  SendCameraFrame(this._repo);
  @override
  Future<void> call(SendFrameParams params) =>
      _repo.sendFrame(params.cameraId, params.jpeg);
}

class CameraUseCases {
  final PairCamera _pair;
  final SendCameraFrame _send;

  CameraUseCases(CameraRepository repo)
      : _pair = PairCamera(repo),
        _send = SendCameraFrame(repo);

  Future<CameraPairing> pair(String code) => _pair(code);
  Future<void> sendFrame(String cameraId, Uint8List jpeg) =>
      _send(SendFrameParams(cameraId, jpeg));
}
