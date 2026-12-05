// Kerangka utama setelah login: header kaca (profil, pengumuman, pengaturan, keluar),
// 4 tab + tombol tengah "Presensi", dan pop-up update di tepi atas layar.
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../layout.dart';
import '../menu_store.dart';
import '../session.dart';
import '../theme.dart';
import '../update.dart';
import '../update_ui.dart';
import 'menu_page.dart';
import 'news_page.dart';
import 'tabs.dart';
import 'welcome_page.dart';

const kHeaderH = 74.0;
const kNavH = 74.0;
const kRailW = 84.0;

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final _visited = <int>{0}; // tab dibangun saat pertama dibuka (hemat memori & baterai)

  static const _items = [
    (Icons.home_rounded, 'Beranda'),
    (Icons.auto_stories_rounded, 'Belajar'),
    (Icons.sports_esports_rounded, 'Arena'),
    (Icons.person_pin_rounded, 'Dosen'),
  ];

  void _go(int i) => setState(() {
        _tab = i;
        _visited.add(i);
      });

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu login lagi dengan NIM saat membuka aplikasi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (ok != true) return;
    await Session.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(smoothRoute(const WelcomePage()), (_) => false);
  }

  void _presensi() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: kNavy.withValues(alpha: 0.25),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: SafeArea(
          child: Glass(
            blur: true,
            radius: 32,
            opacity: 0.72,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('Presensi Cepat', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: kNavy)),
              const Text('Pilih kelas yang sedang Anda ikuti', style: TextStyle(color: kMuted)),
              const SizedBox(height: 12),
              for (final m in MenuStore.instance.presensiCepat)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Pressable(
                    onTap: () {
                      Navigator.pop(ctx);
                      openMenu(context, m);
                    },
                    child: IgnorePointer(child: MenuTile(m: m)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    // Layar lebar (tablet / HP miring): navigasi di samping kiri, isi di tengah.
    final wide = width >= kWideBreakpoint;
    final left = pad.left + (wide ? kRailW + 20 : 0);
    final side = sidePad(width - left - pad.right);
    final insets = EdgeInsets.fromLTRB(
      left + side,
      pad.top + kHeaderH + 6,
      pad.right + side,
      pad.bottom + (wide ? 24 : kNavH + 40),
    );
    return ListenableBuilder(
      listenable: MenuStore.instance, // menu dari web berubah → tampilan ikut berubah
      builder: (context, _) => _scaffold(pad, wide, insets),
    );
  }

  Widget _scaffold(EdgeInsets pad, bool wide, EdgeInsets insets) {
    final tabs = [
      BerandaTab(insets: insets, onTab: _go),
      BelajarTab(insets: insets),
      ArenaTab(insets: insets),
      DosenTab(insets: insets),
    ];
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0); // tombol kembali di tab lain → ke Beranda dulu
      },
      child: Scaffold(
        body: LiquidBackground(
          child: Stack(children: [
            for (var i = 0; i < tabs.length; i++)
              if (_visited.contains(i))
                Offstage(
                  offstage: _tab != i,
                  child: TickerMode(
                    enabled: _tab == i,
                    child: AnimatedOpacity(
                      opacity: _tab == i ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: tabs[i],
                    ),
                  ),
                ),
            Positioned(top: 0, left: 0, right: 0, child: _Header(onLogout: _logout)),
            if (wide)
              Positioned(
                left: pad.left + 10,
                top: pad.top + kHeaderH + 10,
                bottom: pad.bottom + 10,
                width: kRailW,
                child: _NavRail(tab: _tab, onTap: _go, onCenter: _presensi, items: _items),
              )
            else
              Positioned(left: 14, right: 14, bottom: pad.bottom + 10, child: _NavBar(tab: _tab, onTap: _go, onCenter: _presensi, items: _items)),
            UpdateIsland(onOpen: () => showSettingsSheet(context, onLogout: _logout)),
          ]),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onLogout});
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final s = Session.instance.student;
    return Glass(
      blur: true,
      radius: 0,
      opacity: 0.35,
      tint: const Color(0xFF3F7BFF),
      shadow: false,
      padding: EdgeInsets.fromLTRB(16, top + 8, 4, 10),
      child: SizedBox(
        height: kHeaderH - 18,
        child: Row(children: [
          Pressable(
            onTap: () => showSettingsSheet(context, onLogout: onLogout),
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.9),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(s?.initials ?? '?',
                  style: const TextStyle(color: kNavy, fontWeight: FontWeight.w900, fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text((s?.nama ?? 'Mahasiswa').toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16.5, height: 1.2)),
              Text(s?.isDosen ?? false ? 'Dosen · ITB Tuban  ›' : '${s?.nim ?? ''} · ${s?.kelas ?? ''}  ›',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92), fontWeight: FontWeight.w600, fontSize: 12.5, height: 1.2)),
            ]),
          ),
          ListenableBuilder(
            listenable: NewsController.instance,
            builder: (c, _) => IconButton(
              tooltip: 'Pengumuman',
              icon: RedDot(
                show: NewsController.instance.hasUnread,
                child: const Icon(Icons.mark_email_unread_outlined, color: Colors.white, size: 26),
              ),
              onPressed: () => Navigator.of(context).push(smoothRoute(const NewsPage())),
            ),
          ),
          SettingsButton(onLogout: onLogout),
        ]),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.tab, required this.onTap, required this.onCenter, required this.items});
  final int tab;
  final ValueChanged<int> onTap;
  final VoidCallback onCenter;
  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    Widget item(int i) {
      final sel = tab == i;
      return Expanded(
        child: Pressable(
          onTap: () => onTap(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: sel ? Colors.white.withValues(alpha: 0.75) : Colors.transparent,
              border: Border.all(color: sel ? Colors.white : Colors.transparent),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              AnimatedScale(
                scale: sel ? 1.12 : 1,
                duration: const Duration(milliseconds: 280),
                child: Icon(items[i].$1, color: sel ? kBlue : kNavy.withValues(alpha: 0.65), size: 25),
              ),
              const SizedBox(height: 2),
              // Satu baris & mengecil sendiri bila huruf HP diperbesar (tidak terpotong).
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(items[i].$2,
                    maxLines: 1,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                        color: sel ? kBlue : kNavy.withValues(alpha: 0.7))),
              ),
            ]),
          ),
        ),
      );
    }

    return SizedBox(
      height: kNavH + 22,
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
        Glass(
          blur: true,
          radius: 32,
          opacity: 0.55,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: SizedBox(
            height: kNavH,
            child: Row(children: [item(0), item(1), const SizedBox(width: 74), item(2), item(3)]),
          ),
        ),
        // Tombol tengah: Presensi cepat
        Positioned(
          top: 0,
          child: Pressable(
            onTap: onCenter,
            child: Column(children: [
              Container(
                key: const Key('presensi-button'),
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF5B9DFF), kBlue, kNavy],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [BoxShadow(color: kBlue.withValues(alpha: 0.45), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.how_to_reg_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 2),
              const Text('Presensi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kNavy)),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Navigasi samping untuk layar lebar (tablet, HP miring, Chromebook).
class _NavRail extends StatelessWidget {
  const _NavRail({required this.tab, required this.onTap, required this.onCenter, required this.items});
  final int tab;
  final ValueChanged<int> onTap;
  final VoidCallback onCenter;
  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    Widget item(int i) {
      final sel = tab == i;
      return Pressable(
        onTap: () => onTap(i),
        child: Tooltip(
          message: items[i].$2,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: sel ? Colors.white.withValues(alpha: 0.75) : Colors.transparent,
              border: Border.all(color: sel ? Colors.white : Colors.transparent),
            ),
            child: Column(children: [
              Icon(items[i].$1, color: sel ? kBlue : kNavy.withValues(alpha: 0.65), size: 25),
              const SizedBox(height: 2),
              Text(items[i].$2,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                      color: sel ? kBlue : kNavy.withValues(alpha: 0.7))),
            ]),
          ),
        ),
      );
    }

    return Glass(
      blur: true,
      radius: 32,
      opacity: 0.55,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        child: Column(children: [
          Pressable(
            onTap: onCenter,
            child: Column(children: [
              Container(
                key: const Key('presensi-button'),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF5B9DFF), kBlue, kNavy],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(Icons.how_to_reg_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 2),
              const Text('Presensi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kNavy)),
            ]),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < items.length; i++) item(i),
        ]),
      ),
    );
  }
}

/// Dipakai main.dart untuk memeriksa pembaruan saat aplikasi kembali dibuka.
void onAppResumed() {
  UpdateController.instance.onResume();
  NewsController.instance.refresh();
  MenuStore.instance.refresh();
}
