// Layar pembuka: logo, kata mutiara bergulir, akses cepat tanpa login, dan tombol Login besar.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../menu_data.dart';
import '../session.dart';
import '../theme.dart';
import '../update_ui.dart';
import 'home_shell.dart';
import 'login_page.dart';
import 'menu_page.dart';

/// Akses cepat sebelum login (tidak butuh data mahasiswa).
const _quick = <M>[
  M('Ujian', icon: Icons.edit_note_rounded, color: kPurple, url: '$kUjian/login.php'),
  M('Nilai Live', icon: Icons.leaderboard_rounded, color: kGold, url: '$kUjian/live_score.php'),
  M('Bahan Ajar', icon: Icons.menu_book_rounded, color: kBlue, url: '$kWeb/rangkuman/bahan_ajar.php'),
  M('Arena', icon: Icons.sports_esports_rounded, color: kCoral, url: '$kWeb/arena/arena/index.html'),
  M('Kelas Live', icon: Icons.videocam_rounded, color: kMint, url: '$kWeb/sonymeet'),
];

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
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 6, top: 4),
                  child: SettingsButton(color: kNavy.withValues(alpha: 0.85)),
                ),
              ),
              const Spacer(),
              FadeSlideIn(
                child: Column(children: [
                  Glass(
                    radius: 34,
                    padding: const EdgeInsets.all(18),
                    child: const Icon(Icons.school_rounded, size: 58, color: kNavy),
                  ),
                  const SizedBox(height: 16),
                  const Text('Ruang Belajar',
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5,
                          shadows: [Shadow(color: Color(0x552F6BFF), blurRadius: 18, offset: Offset(0, 4))])),
                  const Text('by Kak Sony · ITB Tuban',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                ]),
              ),
              const SizedBox(height: 28),
              FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: SizedBox(
                  height: 44,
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
              const SizedBox(height: 10),
              const Text('Selamat datang di Media Ruang Belajar',
                  style: TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
              const Spacer(flex: 2),
              FadeSlideIn(
                delay: const Duration(milliseconds: 220),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Glass(
                    blur: true,
                    radius: 30,
                    padding: const EdgeInsets.fromLTRB(6, 14, 6, 10),
                    child: Row(children: [
                      for (final q in _quick)
                        Expanded(
                          child: Pressable(
                            onTap: () => openMenu(context, q),
                            child: Column(children: [
                              GlassIcon(icon: q.icon, color: q.color, size: 50),
                              const SizedBox(height: 6),
                              Text(q.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: kNavy)),
                            ]),
                          ),
                        ),
                    ]),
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
