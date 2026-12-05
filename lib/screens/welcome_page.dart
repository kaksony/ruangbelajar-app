// Layar pembuka: logo, ilustrasi promo bergeser, kata mutiara, akses cepat tanpa login, dan tombol Login besar.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../menu_data.dart';
import '../menu_store.dart';
import '../session.dart';
import '../theme.dart';
import '../update_ui.dart';
import 'home_shell.dart';
import 'login_page.dart';
import 'menu_page.dart';
import 'phone_duo.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  int _motto = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      if (mounted) setState(() => _motto = (_motto + 1) % motto.length);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _login() {
    final s = Session.instance.student;
    Navigator.of(context).push(smoothRoute(s != null ? const HomeShell() : const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    final s = Session.instance.student;
    return Scaffold(
      body: LiquidBackground(
        child: Stack(children: [
          SafeArea(
            child: Column(children: [
              // Kepala: logo + nama aplikasi (kiri), Pengaturan (kanan).
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 4, 0),
                child: Row(children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 5))],
                    ),
                    child: const Icon(Icons.school_rounded, color: kBlue, size: 26),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Ruang Belajar',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1,
                              shadows: [Shadow(color: Color(0x552F6BFF), blurRadius: 12, offset: Offset(0, 3))])),
                      Text('by Kak Sony · ITB Tuban',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12.5)),
                    ]),
                  ),
                  SettingsButton(color: Colors.white),
                ]),
              ),
              const SizedBox(height: 12),
              // Ilustrasi promo besar yang bergeser otomatis (isi dari menu.json bagian "banner").
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: FadeSlideIn(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        // Banner utama: HP lipat buka-tutup dengan animasi logo DOSENMARSONO & halaman web Kak Sony.
                        child: ListenableBuilder(
                          listenable: MenuStore.instance,
                          builder: (context, _) => Container(
                            key: const Key('phone-duo'),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF16233F), Color(0xFF233E7A), Color(0xFF3B6FE0)],
                              ),
                              boxShadow: [BoxShadow(color: kNavy.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 12))],
                            ),
                            child: PhoneDuoBanner(items: MenuStore.instance.webMenu.children, onTap: _login),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: SizedBox(
                  height: 40,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (c, a) => FadeTransition(
                      opacity: a,
                      child: ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(a), child: c),
                    ),
                    child: Glass(
                      key: ValueKey(_motto),
                      radius: 22,
                      tint: kGold,
                      opacity: 0.6,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      child: Text(motto[_motto],
                          style: const TextStyle(fontWeight: FontWeight.w900, color: kNavy, letterSpacing: 1)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 220),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Glass(
                    blur: true,
                    radius: 30,
                    padding: const EdgeInsets.fromLTRB(6, 14, 6, 10),
                    child: ListenableBuilder(
                      listenable: MenuStore.instance, // akses cepat mengikuti menu.json (bagian "akses")
                      builder: (context, _) => Row(children: [
                      for (final q in MenuStore.instance.akses.take(6))
                        Expanded(
                          child: Pressable(
                            onTap: () => openMenu(context, q),
                            child: Column(children: [
                              GlassIcon(icon: q.icon, color: q.color, size: 50),
                              const SizedBox(height: 6),
                              Text(q.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: kNavy)),
                            ]),
                          ),
                        ),
                    ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                delay: const Duration(milliseconds: 300),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Pressable(
                    onTap: _login,
                    child: Container(
                      key: const Key('login-button'),
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(29),
                        gradient: const LinearGradient(colors: [kNavy, Color(0xFF233F9C)]),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                        boxShadow: [
                          BoxShadow(color: kNavy.withValues(alpha: 0.4), blurRadius: 22, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Text(s != null ? 'Masuk sebagai ${s.firstName}' : 'Login',
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ]),
          ),
          UpdateIsland(onOpen: () => showSettingsSheet(context)),
        ]),
      ),
    );
  }
}
