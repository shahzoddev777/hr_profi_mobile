import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../../../core/theme/app_theme.dart';

/// Old kamera. Bitta yuz ramkada barqaror tursa, davomat tasdig'i qaytadi.
class FaceVerifyPage extends StatefulWidget {
  final bool demo;
  const FaceVerifyPage({super.key, this.demo = false});

  @override
  State<FaceVerifyPage> createState() => _FaceVerifyPageState();
}

class _FaceVerifyPageState extends State<FaceVerifyPage> {
  CameraController? _camera;

  /// Faqat telefonda kamera ochilganda yaratiladi: veb/desktopda ML Kit
  /// plagini yo'q, `close()` chaqirilsa ilova xato beradi.
  FaceDetector? _detectorOrNull;
  FaceDetector get _detector => _detectorOrNull ??= FaceDetector(
        options: FaceDetectorOptions(
          performanceMode:
              widget.demo ? FaceDetectorMode.fast : FaceDetectorMode.accurate,
          enableClassification: !widget.demo,
          enableTracking: true,
          minFaceSize: 0.15,
        ),
      );
  bool _busy = false;
  int _hits = 0;
  String _status = 'Yuzingizni ramkaga keltiring';
  String? _error;

  int get _neededHits => widget.demo ? 2 : 4;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _open();
  }

  bool get _mobileCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool _closed = false;

  /// Sahifani faqat bir marta yopadi (kadr va demo tugmasi bir vaqtda
  /// kelsa, ostidagi sahifa ham yopilib ketmasin).
  void _finish() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.pop(context, true);
  }

  void _acceptDemo() => _finish();

  Future<void> _open() async {
    if (widget.demo && !_mobileCamera) {
      setState(
          () => _status = 'Demo rejim: pastdagi tugma bilan yuzni tasdiqlang');
      return;
    }
    try {
      final cams = await availableCameras();
      if (!mounted) return;
      if (cams.isEmpty) {
        setState(() => _error = 'Kamera topilmadi');
        return;
      }
      final front = cams.cast<CameraDescription?>().firstWhere(
            (c) => c!.lensDirection == CameraLensDirection.front,
            orElse: () => cams.first,
          )!;
      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup:
            !kIsWeb && defaultTargetPlatform == TargetPlatform.android
                ? ImageFormatGroup.nv21
                : ImageFormatGroup.bgra8888,
      );
      await controller.initialize();
      if (!mounted) {
        // Kamera ochilguncha sahifa yopilgan: kamerani yoqiq qoldirmaymiz.
        await controller.dispose();
        return;
      }
      _camera = controller;
      await controller.startImageStream(_onFrame);
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Kameraga ruxsat berilmadi yoki kamera band');
      }
    }
  }

  Future<void> _onFrame(CameraImage image) async {
    if (_busy || !mounted || _hits >= _neededHits) return;
    final camera = _camera;
    if (camera == null) return;
    _busy = true;
    try {
      final input = _toInput(image, camera.description);
      if (input == null) return;
      final faces = await _detector.processImage(input);
      if (!mounted) return;
      final ok = faces.length == 1 && _clearFace(faces.first, image.width);
      setState(() {
        if (ok) {
          _hits++;
          _status =
              _hits >= _neededHits ? 'Yuz aniqlandi' : 'Yuzni qimirlatmang…';
        } else {
          _hits = 0;
          _status = faces.isEmpty
              ? 'Yuzingizni ramkaga keltiring'
              : faces.length > 1
                  ? 'Ramkada faqat bitta yuz bo‘lsin'
                  : 'Yuzni to‘g‘ri kameraga qarating';
        }
      });
      if (_hits >= _neededHits) {
        await camera.stopImageStream();
        _finish();
      }
    } catch (_) {
      if (mounted) setState(() => _status = 'Yuzni qayta qidiring');
    } finally {
      _busy = false;
    }
  }

  bool _clearFace(Face face, int imageWidth) {
    final yaw = (face.headEulerAngleY ?? 0).abs();
    final pitch = (face.headEulerAngleX ?? 0).abs();
    if (yaw > 18 || pitch > 18) return false;
    if (face.boundingBox.width < imageWidth * 0.22) return false;
    final left = face.leftEyeOpenProbability;
    final right = face.rightEyeOpenProbability;
    if (left != null && right != null && (left < 0.4 || right < 0.4)) {
      return false;
    }
    return true;
  }

  InputImage? _toInput(CameraImage image, CameraDescription camera) {
    final rotation =
        InputImageRotationValue.fromRawValue(camera.sensorOrientation);
    if (rotation == null) return null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final bytes = image.format.group == ImageFormatGroup.nv21 &&
              image.planes.length == 1
          ? image.planes.first.bytes
          : _yuvToNv21(image);
      return InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: image.width,
        ),
      );
    }
    final format = InputImageFormatValue.fromRawValue(image.format.raw) ??
        InputImageFormat.bgra8888;
    return InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _yuvToNv21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final y = image.planes[0];
    final u = image.planes[1];
    final v = image.planes[2];
    final out = Uint8List(width * height + width * height ~/ 2);
    var offset = 0;
    for (var row = 0; row < height; row++) {
      out.setRange(offset, offset + width, y.bytes, row * y.bytesPerRow);
      offset += width;
    }
    final uvH = height ~/ 2;
    final uvW = width ~/ 2;
    final uStride = u.bytesPerPixel ?? 1;
    final vStride = v.bytesPerPixel ?? 1;
    for (var row = 0; row < uvH; row++) {
      for (var col = 0; col < uvW; col++) {
        out[offset++] = v.bytes[row * v.bytesPerRow + col * vStride];
        out[offset++] = u.bytes[row * u.bytesPerRow + col * uStride];
      }
    }
    return out;
  }

  @override
  void dispose() {
    _camera?.dispose();
    _detectorOrNull?.close();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cam = _camera;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        // Umumiy mavzudagi to'q rangli sarlavha qora fonda ko'rinmaydi.
        titleTextStyle: Theme.of(context)
            .appBarTheme
            .titleTextStyle
            ?.copyWith(color: Colors.white),
        title: const Text('Yuzni tasdiqlash'),
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white)),
                  if (widget.demo) ...[
                    const SizedBox(height: 20),
                    FilledButton(
                        onPressed: _acceptDemo,
                        child: const Text('Demo: yuz tasdiqlandi')),
                  ],
                ]),
              ),
            )
          : Stack(fit: StackFit.expand, children: [
              if (cam != null && cam.value.isInitialized)
                CameraPreview(cam)
              else if (widget.demo && !_mobileCamera)
                const Center(
                    child: Icon(Icons.face_retouching_natural,
                        color: Colors.white, size: 120))
              else
                const Center(
                    child: CircularProgressIndicator(color: Colors.white)),
              Center(
                child: Container(
                  width: 260,
                  height: 340,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(180),
                    border: Border.all(
                      color:
                          _hits >= _neededHits ? Tokens.success : Colors.white,
                      width: 3,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 28,
                child: Center(
                  child: ConstrainedBox(
                    // Noutbukda tugma va holat matni ekran bo'ylab cho'zilmasin.
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(14)),
                        child: Text(_status,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                      if (widget.demo) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                              onPressed: _acceptDemo,
                              child: const Text('Demo: yuz tasdiqlandi')),
                        ),
                      ],
                    ]),
                  ),
                ),
              ),
            ]),
    );
  }
}
