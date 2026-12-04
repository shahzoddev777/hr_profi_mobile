import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/attendance_day.dart';
import '../attendance_actions.dart';
import '../face_verify_page.dart';
import '../workplace_location.dart';
import 'attendance_issue_page.dart';

enum _Method { face, qr, finger }

class _AttBundle {
  final AttendanceDay? today;
  final List<AttendanceDay> history;
  const _AttBundle(this.today, this.history);
}

/// Ish joyini Face ID, QR yoki barmoq izi bilan tasdiqlash.
class VerifyWorkplacePage extends StatefulWidget {
  final bool active;
  const VerifyWorkplacePage({super.key, this.active = true});

  @override
  State<VerifyWorkplacePage> createState() => _VerifyWorkplacePageState();
}

class _VerifyWorkplacePageState extends State<VerifyWorkplacePage> {
  _Method _method = _Method.face;
  int _range = 0; // 0 kun, 1 hafta, 2 oy
  WorkplaceLocation? _loc;
  bool _locating = true;
  bool _busy = false;
  _AttBundle? _data;

  bool get _faceOnDevice =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    // Brauzerda yuz va barmoq izi faqat demo'da ishlaydi: haqiqiy
    // akkauntda QR'ni oldindan tanlab qo'yamiz.
    if (!_faceOnDevice && !context.session.isDemo) _method = _Method.qr;
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(covariant VerifyWorkplacePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _start();
  }

  void _start() {
    _refreshLocation();
    _loadAttendance();
  }

  Future<void> _refreshLocation() async {
    final user = context.session.user;
    if (user == null) return;
    setState(() => _locating = true);
    WorkplaceLocation? loc;
    try {
      loc = await readWorkplaceLocation(user);
    } catch (_) {
      // Xato bo'lsa ham "aniqlanmoqda" holatida qotib qolmasin.
      loc = WorkplaceLocation(
        serviceEnabled: true,
        permission: LocationPermission.unableToDetermine,
        position: null,
        distanceMeters: null,
        radiusMeters: user.branchRadiusM,
        hasBranch: user.branchLat != null && user.branchLng != null,
        error: "Joylashuvni aniqlab bo'lmadi. Qayta urinib ko'ring.",
      );
    }
    if (mounted) {
      setState(() {
        _loc = loc;
        _locating = false;
      });
    }
  }

  Future<void> _loadAttendance() async {
    final attendance = context.attendance;
    try {
      final today = await attendance.today();
      final history = await attendance.history();
      if (mounted) setState(() => _data = _AttBundle(today, history));
    } catch (_) {}
  }

  Future<void> _askPermission() async {
    final loc = _loc;
    if (loc != null && !loc.serviceEnabled) {
      await Geolocator.openLocationSettings();
    } else if (loc != null && loc.deniedForever) {
      await Geolocator.openAppSettings();
    } else {
      await _refreshLocation();
      return;
    }
    await _refreshLocation();
  }

  Future<void> _continue() async {
    final demo = context.session.isDemo;
    final loc = _loc;
    if (!demo) {
      if (loc == null || !loc.granted || !loc.serviceEnabled) {
        await _askPermission();
        return;
      }
      if (!loc.canCheckIn) {
        toast(context, loc.statusText, error: true);
        return;
      }
    }
    final today = _data?.today;
    if (today?.checkOut != null) {
      toast(context, 'Bugungi smena allaqachon yakunlangan');
      return;
    }
    setState(() => _busy = true);
    var proved = false;
    try {
      proved = await _prove(demo);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!proved || !mounted) return;
    WorkplaceLocation? fresh = loc;
    if (!demo) {
      fresh = await readWorkplaceLocation(context.session.user!);
      if (!mounted) return;
      setState(() => _loc = fresh);
      if (!fresh.canCheckIn) {
        toast(context, fresh.statusText, error: true);
        return;
      }
    }
    final atWork = today?.atWork == true;
    final saved =
        await markAttendance(context, checkIn: !atWork, already: fresh);
    if (saved != null) await _loadAttendance();
  }

  Future<bool> _prove(bool demo) async {
    switch (_method) {
      case _Method.face:
        if (!_faceOnDevice && !demo) {
          toast(context, 'Yuzni aniqlash telefonda ishlaydi', error: true);
          return false;
        }
        final ok = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => FaceVerifyPage(demo: demo)),
        );
        return ok == true;
      case _Method.qr:
        if (demo) return true;
        final code = await Navigator.push<String>(
          context,
          MaterialPageRoute(builder: (_) => const _QrScanPage()),
        );
        if (code == null || code.trim().isEmpty) return false;
        return true;
      case _Method.finger:
        if (demo) return true;
        return _finger();
    }
  }

  Future<bool> _finger() async {
    if (kIsWeb) {
      toast(context,
          "Barmoq izi telefonda ishlaydi. Brauzerda qo'llab-quvvatlanmaydi.",
          error: true);
      return false;
    }
    final auth = LocalAuthentication();
    try {
      final supported = await auth.isDeviceSupported();
      final types = await auth.getAvailableBiometrics();
      if (!supported || types.isEmpty) {
        if (mounted) {
          toast(context,
              "Barmoq izi yoqilmagan. Avval qurilmada ro'yxatdan o'tkazing.",
              error: true);
        }
        return false;
      }
      return await auth.authenticate(
        localizedReason:
            'Davomatni tasdiqlash uchun barmoq izingizni tekshiring',
        options:
            const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } catch (e) {
      if (mounted) toast(context, "Barmoq izi tasdiqlanmadi", error: true);
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final demo = context.session.isDemo;
    final loc = _loc;
    final shell = Scaffold.maybeOf(context);
    final needsPermission =
        !demo && (loc == null || !loc.granted || !loc.serviceEnabled);
    final today = _data?.today;
    final done = today?.checkOut != null;
    final label = needsPermission
        ? 'Joylashuvga ruxsat'
        : done
            ? 'Smena yakunlangan'
            : switch (_method) {
                _Method.face => today?.atWork == true
                    ? 'Yuz bilan ketish'
                    : 'Yuzni tasdiqlash',
                _Method.qr => 'QR kodni skaner qilish',
                _Method.finger => 'Barmoq izi bilan tasdiqlash',
              };

    return Scaffold(
      appBar: AppBar(
        // Web'da bu birinchi sahifa: telefonda yon menyuni shu yerdan
        // ochish mumkin bo'lsin (keng ekranda menyu doim ochiq).
        leading: shell != null && shell.hasDrawer
            ? IconButton(
                tooltip: 'Menyu',
                icon: const Icon(Icons.menu_rounded),
                onPressed: shell.openDrawer)
            : null,
        title: const Text('Ish joyini tasdiqlash'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _refreshLocation();
          await _loadAttendance();
        },
        child: LayoutBuilder(builder: (context, c) {
          final controls = <Widget>[
            Text(
              'Ish joyingizni tasdiqlang — Face ID, QR yoki barmoq izi',
              style: const TextStyle(
                  color: Tokens.inkSoft, fontWeight: FontWeight.w600),
            ),
            if (demo) ...[
              const SizedBox(height: 8),
              const Text(
                'Demo rejim: yuz tasdiqlangach davomat yoziladi, filial radiusi talab qilinmaydi.',
                style: TextStyle(color: Tokens.muted, fontSize: 13),
              ),
            ],
            const SizedBox(height: 14),
            if (needsPermission && !_locating)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(14)),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_off_outlined,
                          color: Tokens.danger),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Ruxsat olinmadi',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: Tokens.danger)),
                              const SizedBox(height: 4),
                              Text(loc?.statusText ?? "Joylashuv so'ralmoqda",
                                  style: const TextStyle(color: Tokens.ink)),
                            ]),
                      ),
                    ]),
              )
            else
              AppCard(
                child: Row(children: [
                  IconBadge(
                    loc?.inside == true
                        ? Icons.my_location_rounded
                        : Icons.location_searching_rounded,
                    color:
                        loc?.inside == true ? Tokens.success : Tokens.warning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _locating
                          ? 'Joylashuv aniqlanmoqda…'
                          : (loc?.statusText ?? ''),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: Tokens.ink),
                    ),
                  ),
                ]),
              ),
            const SizedBox(height: 14),
            Row(children: [
              _MethodTile(
                selected: _method == _Method.face,
                icon: Icons.face_retouching_natural_rounded,
                title: 'Face ID',
                subtitle: 'Yuz orqali tasdiqlash',
                onTap: () => setState(() => _method = _Method.face),
              ),
              const SizedBox(width: 8),
              _MethodTile(
                selected: _method == _Method.qr,
                icon: Icons.qr_code_scanner_rounded,
                title: 'QR Scanner',
                subtitle: 'QR kodni skaner qiling',
                onTap: () => setState(() => _method = _Method.qr),
              ),
              const SizedBox(width: 8),
              _MethodTile(
                selected: _method == _Method.finger,
                icon: Icons.fingerprint_rounded,
                title: 'Barmoq izi',
                subtitle: "Qurilmada tasdiqlang",
                onTap: () => setState(() => _method = _Method.finger),
              ),
            ]),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy || done ? null : _continue,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white))
                  : Text(label),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final ok = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AttendanceIssueForm()),
                );
                if (ok == true) await _loadAttendance();
              },
              icon: const Icon(Icons.report_problem_outlined),
              label: const Text("Muammo bo'lsa yozing"),
            ),
          ];
          final history = AppCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bugungi davomatim',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Tokens.ink,
                                fontSize: 16)),
                        Text('Davomat tarixi',
                            style: TextStyle(fontSize: 12.5)),
                      ]),
                ),
                _RangeSwitch(
                    index: _range,
                    color: primary,
                    onChanged: (i) => setState(() => _range = i)),
              ]),
              const SizedBox(height: 8),
              if (_data == null)
                const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()))
              else
                ..._rows(),
            ]),
          );
          const padding = EdgeInsets.fromLTRB(16, 8, 16, 28);
          if (c.maxWidth >= 760) {
            // Noutbuk: chapda tasdiqlash, o'ngda davomat tarixi.
            return ListView(padding: padding, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: controls),
                ),
                const SizedBox(width: 20),
                Expanded(child: history),
              ]),
            ]);
          }
          return ListView(
              padding: padding,
              children: [...controls, const SizedBox(height: 18), history]);
        }),
      ),
    );
  }

  List<Widget> _rows() {
    final now = DateTime.now();
    final today = _data!.today;
    final all = [
      if (today != null) today,
      ..._data!.history
          .where((e) => today == null || !sameDay(e.date, today.date))
    ];
    final filtered = all.where((e) {
      if (_range == 0) return sameDay(e.date, now);
      if (_range == 1) {
        final day = DateTime(e.date.year, e.date.month, e.date.day);
        return now.difference(day).inDays < 7;
      }
      return e.date.year == now.year && e.date.month == now.month;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    if (filtered.isEmpty) {
      return const [
        Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text("Bu davrda davomat yo'q"))
      ];
    }
    return [
      for (var i = 0; i < filtered.length; i++) ...[
        if (i > 0) const Divider(),
        _HistoryTile(day: filtered[i]),
      ],
    ];
  }
}

class _MethodTile extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _MethodTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: Material(
        color: selected ? primary.withValues(alpha: 0.12) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: selected ? primary : Tokens.line,
                  width: selected ? 1.6 : 1),
            ),
            child: Column(children: [
              Stack(clipBehavior: Clip.none, children: [
                Icon(icon, color: primary, size: 28),
                if (selected)
                  Positioned(
                    right: -10,
                    top: -8,
                    child: Icon(Icons.check_circle_rounded,
                        size: 16, color: primary),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: Tokens.ink)),
              const SizedBox(height: 2),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 10.5, color: Tokens.muted, height: 1.2)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RangeSwitch extends StatelessWidget {
  final int index;
  final Color color;
  final ValueChanged<int> onChanged;
  const _RangeSwitch(
      {required this.index, required this.color, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = ['Kun', 'Hafta', 'Oy'];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: Tokens.canvas, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < labels.length; i++)
          GestureDetector(
            onTap: () => onChanged(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: index == i ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: index == i ? Colors.white : Tokens.inkSoft,
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final AttendanceDay day;
  const _HistoryTile({required this.day});

  @override
  Widget build(BuildContext context) {
    final openShift =
        day.checkIn != null && day.checkOut == null && !day.absent;
    final rightTime = day.absent
        ? '—'
        : '${hm(day.checkIn)}  ·  ${day.checkOut == null ? '—' : hm(day.checkOut)}';
    final detail = day.absent
        ? 'Kelmagan'
        : openShift
            ? '${duration(day.worked)} ishda${day.isLate ? ' · +${day.lateMinutes} daq kech' : ''}'
            : '${duration(day.worked)}${day.isLate ? ' · +${day.lateMinutes} daq kech' : ' · Kelgan'}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '${day.date.day}-${_month(day.date)}${sameDay(day.date, DateTime.now()) ? '  bugun' : ''}',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: Tokens.ink),
            ),
            Text(
                '${weekday(day.date)}${day.shift == null ? '' : ' · ${day.shift}'}',
                style: const TextStyle(fontSize: 12.5, color: Tokens.muted)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(rightTime,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: Tokens.ink)),
          Text(detail,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: day.isLate ? Tokens.warning : Tokens.success)),
        ]),
      ]),
    );
  }

  String _month(DateTime d) {
    const m = [
      'Yanvar',
      'Fevral',
      'Mart',
      'Aprel',
      'May',
      'Iyun',
      'Iyul',
      'Avgust',
      'Sentabr',
      'Oktabr',
      'Noyabr',
      'Dekabr'
    ];
    return m[d.month - 1];
  }
}

class _QrScanPage extends StatefulWidget {
  const _QrScanPage();

  @override
  State<_QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<_QrScanPage> {
  /// Skaner bir kodni ketma-ket bir necha marta beradi: faqat birinchisi
  /// sahifani yopadi, aks holda ostidagi sahifa ham yopilib ketadi.
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR kodni skanerlang')),
      body: MobileScanner(
        onDetect: (cap) {
          if (_done) return;
          final v = cap.barcodes.firstOrNull?.rawValue;
          if (v == null || v.trim().isEmpty) return;
          _done = true;
          Navigator.pop(context, v);
        },
      ),
    );
  }
}
