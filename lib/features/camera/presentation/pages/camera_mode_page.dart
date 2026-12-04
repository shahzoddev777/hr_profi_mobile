import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/camera_pairing.dart';

/// KAMERA-TELEFON.md: telefon filialda kuzatuv kamerasi bo'ladi.
/// Brauzer o'rniga ilova: ekran o'chmaydi (wakelock), Chrome uxlab qolish muammosi yo'q.
class CameraModeScreen extends StatefulWidget {
  const CameraModeScreen({super.key});

  @override
  State<CameraModeScreen> createState() => _CameraModeScreenState();
}

class _CameraModeScreenState extends State<CameraModeScreen> {
  CameraPairing? _pairing;
  bool _scanning = false;
  final _code = TextEditingController();
  bool _pairingBusy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _pair(String code) async {
    // QR ichida havola bo'ladi: oxirgi qismini kod sifatida olamiz.
    final parts = code.trim().split('/').where((e) => e.isNotEmpty);
    if (parts.isEmpty) {
      toast(context, 'Havola yoki kodni kiriting', error: true);
      return;
    }
    if (_pairingBusy) return;
    _pairingBusy = true;
    try {
      final p = await context.phoneCamera.pair(parts.last);
      if (mounted) setState(() => _pairing = p);
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      _pairingBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_pairing != null) {
      return _LiveCamera(
          pairing: _pairing!, onStop: () => setState(() => _pairing = null));
    }
    if (_scanning) {
      return Scaffold(
        appBar: AppBar(title: const Text('QR kodni skanerlang')),
        body: MobileScanner(
          onDetect: (cap) {
            final v = cap.barcodes.firstOrNull?.rawValue;
            // Skaner bir QR ni ketma-ket bir necha marta topadi: faqat birinchisi.
            if (v == null || !_scanning) return;
            setState(() => _scanning = false);
            _pair(v);
          },
        ),
      );
    }
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Kamera rejimi')),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBadge(Icons.videocam_outlined,
                        color: primary, size: 52),
                    const SizedBox(height: 16),
                    const Text('Telefonni filial kamerasiga aylantiring',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Tokens.ink,
                            letterSpacing: -0.3)),
                    const SizedBox(height: 8),
                    const Text(
                        "Kompyuterda: Filiallar tarmog'i → Kameralar → Kamera qo'shish → 📱 Telefon. Ekrandagi QR kodni skanerlang."),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                        onPressed: () => setState(() => _scanning = true),
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        label: const Text('QR kodni skanerlash')),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _code,
                      decoration: InputDecoration(
                        labelText: 'yoki havola / kodni kiriting',
                        suffixIcon: IconButton(
                            icon: const Icon(Icons.arrow_forward_rounded),
                            onPressed: () => _pair(_code.text)),
                      ),
                    ),
                  ]),
            ),
            const SectionTitle('Eslatmalar'),
            const AppCard(
              child: Column(children: [
                MenuTile(
                    icon: Icons.battery_charging_full_rounded,
                    color: Tokens.success,
                    title: 'Zaryadga ulang',
                    subtitle: 'Telefon doim zaryadda tursin',
                    trailing: SizedBox()),
                MenuTile(
                    icon: Icons.light_mode_outlined,
                    color: Tokens.warning,
                    title: "Ekran o'chmaydi",
                    subtitle:
                        'Ilova yorqinlikni pasaytirib, ekranni yoniq tutadi',
                    trailing: SizedBox()),
                MenuTile(
                    icon: Icons.privacy_tip_outlined,
                    color: Tokens.info,
                    title: 'Xodimlar ogohlantirilgan bo\'lsin',
                    subtitle: 'Videokuzatuv ichki tartib qoidalarida',
                    trailing: SizedBox()),
              ]),
            ),
          ]),
    );
  }
}

class _LiveCamera extends StatefulWidget {
  final CameraPairing pairing;
  final VoidCallback onStop;
  const _LiveCamera({required this.pairing, required this.onStop});

  @override
  State<_LiveCamera> createState() => _LiveCameraState();
}

class _LiveCameraState extends State<_LiveCamera> {
  CameraController? _ctrl;
  List<CameraDescription> _cams = [];
  int _camIndex = 0;
  Timer? _timer;
  int _sent = 0;
  String? _error;
  bool _sending = false;

  /// Hujjat: jonli ko'rishda har 1,5 soniyada yangilanadi.
  static const interval = Duration(milliseconds: 1500);

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _start();
  }

  Future<void> _start() async {
    try {
      _cams = await availableCameras();
      if (_cams.isEmpty) throw 'Kamera topilmadi';
      await _open(_cams
          .indexWhere((c) => c.lensDirection == CameraLensDirection.back)
          .clamp(0, _cams.length - 1));
      _timer = Timer.periodic(interval, (_) => _tick());
    } catch (e) {
      if (mounted) {
        setState(
            () => _error = 'Kameraga ruxsat berilmadi yoki kamera band: $e');
      }
    }
  }

  Future<void> _open(int i) async {
    final old = _ctrl;
    _ctrl = null;
    if (mounted) setState(() {});
    await old?.dispose();
    _camIndex = i;
    final c =
        CameraController(_cams[i], ResolutionPreset.medium, enableAudio: false);
    await c.initialize();
    if (!mounted) {
      await c.dispose(); // sahifa yopilgan — kamerani bo'shatamiz
      return;
    }
    setState(() => _ctrl = c);
  }

  Future<void> _tick() async {
    final c = _ctrl;
    if (c == null || !c.value.isInitialized || _sending) return;
    _sending = true;
    final repo = context.phoneCamera;
    try {
      final shot = await c.takePicture();
      await repo.sendFrame(widget.pairing.cameraId, await shot.readAsBytes());
      if (mounted) setState(() => _sent++);
    } catch (_) {
    } finally {
      _sending = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl?.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(children: [
          Positioned.fill(
            child: _ctrl?.value.isInitialized == true
                ? CameraPreview(_ctrl!)
                : Center(
                    child: Text(_error ?? 'Kamera yoqilmoqda…',
                        style: const TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center)),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                        color: Tokens.danger, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Kamera ulangan · ${widget.pairing.name}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis),
                ),
                Text('$_sent kadr',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Row(children: [
              if (_cams.length > 1)
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white38)),
                    onPressed: _ctrl == null
                        ? null
                        : () => _open((_camIndex + 1) % _cams.length)
                            .catchError((Object e) {
                          if (mounted) {
                            setState(() => _error = 'Kamera almashmadi: $e');
                          }
                        }),
                    icon: const Icon(Icons.cameraswitch_outlined),
                    label: const Text('Almashtirish'),
                  ),
                ),
              if (_cams.length > 1) const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Tokens.danger),
                  onPressed: widget.onStop,
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text("To'xtatish"),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
