import 'package:flutter/material.dart';

import '../../../../app/session/app_session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/user_role.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _server = TextEditingController();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  bool _showServer = false;

  @override
  void initState() {
    super.initState();
    _server.text = context.session.serverUrl;
  }

  @override
  void dispose() {
    _server.dispose();
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_login.text.trim().isEmpty || _password.text.isEmpty) {
      toast(context, 'Login va parolni kiriting', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await context.session.login(
          server: _server.text.trim(),
          username: _login.text.trim(),
          password: _password.text);
    } catch (e) {
      if (mounted) toast(context, errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _demo(UserRole role) async {
    setState(() => _busy = true);
    try {
      await context.session.loginDemo(role);
    } catch (e) {
      if (mounted) {
        toast(context, errorText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  Widget _brand(BuildContext context, {double titleSize = 30}) {
    final s = SessionScope.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 60,
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Text('HR',
            style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: -1)),
      ),
      const SizedBox(height: 24),
      Text(s.meta.brandName,
          style: TextStyle(
              color: Colors.white,
              fontSize: titleSize,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8)),
      const SizedBox(height: 6),
      Text(s.meta.tagline ?? 'Xodimlar va jamoa boshqaruvi',
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85), fontSize: 15)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final wide = MediaQuery.sizeOf(context).width >= 900;

    if (wide) {
      // Noutbuk: chapda brend paneli, o'ngda markazlashgan kirish formasi.
      return Scaffold(
        backgroundColor: Colors.white,
        body: Row(children: [
          Expanded(
            flex: 5,
            child: HeroHeader(
              color: primary,
              rounded: false,
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(36, 48, 36, 36),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _brand(context, titleSize: 40),
                        const Spacer(),
                        const _Feature(
                            icon: Icons.face_retouching_natural_rounded,
                            text: 'Face ID, QR yoki barmoq izi bilan davomat'),
                        const _Feature(
                            icon: Icons.task_alt_rounded,
                            text: 'Topshiriqlar va chek-listlar'),
                        const _Feature(
                            icon: Icons.account_tree_outlined,
                            text:
                                "HR bo'limi: tuzilma, nizom, kadr hujjatlari"),
                      ]),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: _form(),
                ),
              ),
            ),
          ),
        ]),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(padding: EdgeInsets.zero, children: [
        HeroHeader(
          color: primary,
          child: Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 20),
            child: _brand(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: _form(),
        ),
      ]),
    );
  }

  Widget _form() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Tizimga kirish',
          style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Tokens.ink,
              letterSpacing: -0.4)),
      const SizedBox(height: 6),
      const Text("Login va parolni HR bo'limidan olasiz.",
          style: TextStyle(color: Tokens.inkSoft)),
      const SizedBox(height: 24),
      TextField(
        controller: _login,
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(
            labelText: 'Login', prefixIcon: Icon(Icons.person_outline_rounded)),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _password,
        obscureText: _hide,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Parol',
          prefixIcon: const Icon(Icons.lock_outline_rounded),
          suffixIcon: IconButton(
            icon: Icon(_hide
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _hide = !_hide),
          ),
        ),
      ),
      AnimatedCrossFade(
        duration: const Duration(milliseconds: 200),
        crossFadeState:
            _showServer ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        firstChild: Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _showServer = true),
            icon: const Icon(Icons.dns_outlined, size: 18),
            label: Text(_server.text.replaceFirst('https://', '')),
          ),
        ),
        secondChild: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: TextField(
            controller: _server,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
                labelText: 'Server manzili',
                prefixIcon: Icon(Icons.dns_outlined),
                hintText: 'https://hr-profi.uz'),
          ),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _busy ? null : _submit,
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.4, color: Colors.white))
            : const Text('Kirish'),
      ),
      const SizedBox(height: 28),
      Row(children: const [
        Expanded(child: Divider()),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Demo rejim',
                style: TextStyle(
                    color: Tokens.muted, fontWeight: FontWeight.w600))),
        Expanded(child: Divider()),
      ]),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(
            child: _DemoButton(
                icon: Icons.badge_outlined,
                title: 'Xodim',
                subtitle: 'Farmatsevt',
                onTap: _busy ? null : () => _demo(UserRole.employee))),
        const SizedBox(width: 12),
        Expanded(
            child: _DemoButton(
                icon: Icons.groups_2_outlined,
                title: 'Rahbar',
                subtitle: 'Koordinator',
                onTap: _busy ? null : () => _demo(UserRole.manager))),
      ]),
    ]);
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Feature({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
      );
}

class _DemoButton extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback? onTap;
  const _DemoButton(
      {required this.icon,
      required this.title,
      required this.subtitle,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.primary;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          minimumSize: const Size.fromHeight(64)),
      child: Row(children: [
        IconBadge(icon, color: c, size: 36),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 12,
                    color: Tokens.muted,
                    fontWeight: FontWeight.w500)),
          ]),
        ),
      ]),
    );
  }
}
