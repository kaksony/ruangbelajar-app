// Isi keempat tab: Beranda, Belajar, Arena, Dosen.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../menu_data.dart';
import '../session.dart';
import '../theme.dart';
import 'dosen_pages.dart';
import 'menu_page.dart';

String _greeting(DateTime now) {
  final h = now.hour;
  if (h < 11) return 'Selamat pagi';
  if (h < 15) return 'Selamat siang';
  if (h < 18) return 'Selamat sore';
  return 'Selamat malam';
}

Widget _section(String title, {String? action, VoidCallback? onAction}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kNavy))),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Row(children: [
              Text(action, style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800)),
              const Icon(Icons.arrow_forward_rounded, color: kBlue, size: 18),
            ]),
          ),
      ]),
    );

// ───────────────────────── BERANDA ─────────────────────────

class BerandaTab extends StatelessWidget {
  const BerandaTab({super.key, required this.insets, required this.onTab});
  final EdgeInsets insets;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final s = Session.instance.student;
    var i = 0;
    Widget step(Widget w) => FadeSlideIn(delay: Duration(milliseconds: 70 * i++), child: w);
    return ListView(
      padding: insets,
      children: [
        step(Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
          child: Text('${_greeting(DateTime.now())}, ${s?.firstName ?? 'Mahasiswa'}! Siap belajar hari ini?',
              style: const TextStyle(color: kNavy, fontWeight: FontWeight.w700)),
        )),
        if (s?.isDosen ?? false) ...[
          step(_WideCard(m: areaDosen, onTap: () => openMenu(context, areaDosen))),
          const SizedBox(height: 16),
        ],
        step(const _KuliahCard()),
        const SizedBox(height: 16),
        step(const _FavoritCard()),
        const SizedBox(height: 16),
        step(const _SpecialBanner()),
        const SizedBox(height: 16),
        step(_Carousel(title: '${layanan.children.length} Layanan Akademik', items: layanan.children)),
        const SizedBox(height: 16),
        step(_Carousel(title: 'Arena Ice Breaking', items: arena.children)),
        const SizedBox(height: 16),
        step(_Carousel(title: '${works.children.length} Karya Dosen', items: works.children)),
        const SizedBox(height: 16),
        step(_WideCard(m: bandel, onTap: () => openMenu(context, bandel))),
        const SizedBox(height: 12),
        step(_WideCard(m: pakta, onTap: () => openMenu(context, pakta))),
      ],
    );
  }
}

/// Kartu utama ala "Rekening": tab Materi / Tugas / Ujian / Nilai / Presensi.
class _KuliahCard extends StatefulWidget {
  const _KuliahCard();
  @override
  State<_KuliahCard> createState() => _KuliahCardState();
}

class _KuliahCardState extends State<_KuliahCard> {
  int _i = 0;

  static final _tabs = <(IconData, String, Color, M)>[
    (Icons.menu_book_rounded, 'Materi', kBlue, bahanAjar.children.first),
    (Icons.assignment_rounded, 'Tugas', kCoral, tugas),
    (Icons.edit_note_rounded, 'Ujian', kPurple, ujian),
    (Icons.leaderboard_rounded, 'Nilai', kGold, liveScore),
    (Icons.how_to_reg_rounded, 'Presensi', kMint, presensi),
  ];

  @override
  Widget build(BuildContext context) {
    final t = _tabs[_i];
    return Glass(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Expanded(
            child: Text('Ruang Kuliah', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kNavy)),
          ),
          Text('TA 2026/2027', style: TextStyle(color: kBlue.withValues(alpha: 0.9), fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          for (var k = 0; k < _tabs.length; k++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _i = k),
                child: Column(children: [
                  AnimatedScale(
                    scale: _i == k ? 1.15 : 1,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(_tabs[k].$1, color: _tabs[k].$3, size: 28),
                  ),
                  const SizedBox(height: 4),
                  Text(_tabs[k].$2,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: _i == k ? FontWeight.w900 : FontWeight.w600,
                          color: _i == k ? kNavy : kMuted)),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    height: 3.5,
                    width: _i == k ? 44 : 0,
                    decoration: BoxDecoration(color: kGold, borderRadius: BorderRadius.circular(4)),
                  ),
                ]),
              ),
            ),
        ]),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(position: Tween(begin: const Offset(0.05, 0), end: Offset.zero).animate(a), child: c),
          ),
          child: Pressable(
            key: ValueKey(_i),
            onTap: () => openMenu(context, t.$4),
            child: Glass(
              radius: 20,
              opacity: 0.6,
              shadow: false,
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.$4.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kNavy)),
                    Text(
                      t.$4.isGroup ? '${t.$4.children.length} menu · ${t.$4.sub}' : t.$4.sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kMuted),
                    ),
                  ]),
                ),
                GlassIcon(icon: t.$1, color: t.$3, size: 48),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Pressable(
          onTap: () => openMenu(context, webMenu),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: -16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: kBlue.withValues(alpha: 0.08)),
            child: const Row(children: [
              Icon(Icons.grid_view_rounded, color: kBlue, size: 20),
              SizedBox(width: 10),
              Expanded(child: Text('Lihat Semua Menu', style: TextStyle(color: kNavy, fontWeight: FontWeight.w800))),
              Icon(Icons.arrow_forward_rounded, color: kNavy),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _FavoritCard extends StatelessWidget {
  const _FavoritCard();

  @override
  Widget build(BuildContext context) {
    final items = [...favorit, webMenu];
    return Glass(
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: _section('Menu Favorit'),
        ),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 0.72,
          children: [
            for (final m in items)
              Pressable(
                onTap: () => openMenu(context, m),
                child: Column(children: [
                  GlassIcon(icon: identical(m, webMenu) ? Icons.apps_rounded : m.icon, color: m.color, size: 52),
                  const SizedBox(height: 6),
                  Text(identical(m, webMenu) ? 'Lihat Semua' : m.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 11.5, height: 1.15, fontWeight: FontWeight.w700, color: kNavy)),
                ]),
              ),
          ],
        ),
      ]),
    );
  }
}

/// Banner bergeser otomatis ("Spesial Untuk Anda").
class _SpecialBanner extends StatefulWidget {
  const _SpecialBanner();
  @override
  State<_SpecialBanner> createState() => _SpecialBannerState();
}

class _SpecialBannerState extends State<_SpecialBanner> {
  final _pc = PageController(viewportFraction: 1);
  Timer? _t;
  int _page = 0;

  static final _banners = <(String, String, List<Color>, M)>[
    ('Kelas Live kapan & di mana saja', 'Gabung kelas lewat Sony Meet', [kNavy, kBlue], zoom),
    ('Jagalah pikiranmu, lisanmu, hatimu', 'Pesan Kak Sony untuk generasi Z', [Color(0xFF7C3AED), kBlue], webMenu.children[1]),
    ('Ujian CAT & Panggung Juara', 'Cek skor live di leaderboard', [Color(0xFFB45309), kGold], liveScore),
    ('Belajar sambil main', 'Arena Ice Breaking: ARE YOU READY?', [Color(0xFF0F766E), kMint], arena),
  ];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pc.hasClients) return;
      final next = (_page + 1) % _banners.length;
      _pc.animateToPage(next, duration: const Duration(milliseconds: 600), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Glass(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(children: [
        _section('Spesial Untuk Anda'),
        SizedBox(
          height: 120,
          child: PageView.builder(
            controller: _pc,
            itemCount: _banners.length,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (c, i) {
              final b = _banners[i];
              return Pressable(
                onTap: () => openMenu(context, b.$4),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(colors: b.$3, begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                  child: Stack(children: [
                    Positioned(
                      right: -10,
                      bottom: -16,
                      child: Icon(b.$4.icon, size: 110, color: Colors.white.withValues(alpha: 0.16)),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.$1,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16.5)),
                      const SizedBox(height: 2),
                      Text(b.$2, style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: Text('Buka sekarang →',
                            style: TextStyle(color: b.$3.first, fontWeight: FontWeight.w800, fontSize: 12)),
                      ),
                    ]),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < _banners.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _page == i ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: _page == i ? kBlue : kNavy.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(9),
              ),
            ),
        ]),
      ]),
    );
  }
}

/// Deretan kartu geser horizontal dengan indikator posisi.
class _Carousel extends StatefulWidget {
  const _Carousel({required this.title, required this.items});
  final String title;
  final List<M> items;
  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  final _sc = ScrollController();
  double _f = 0;

  @override
  void initState() {
    super.initState();
    _sc.addListener(() {
      final max = _sc.position.maxScrollExtent;
      final f = max <= 0 ? 0.0 : (_sc.offset / max).clamp(0.0, 1.0);
      if ((f - _f).abs() > 0.01) setState(() => _f = f);
    });
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Glass(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _section(widget.title)),
        SizedBox(
          height: 168,
          child: ListView.separated(
            controller: _sc,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (c, i) {
              final m = widget.items[i];
              return Pressable(
                onTap: () => openMenu(context, m),
                child: Opacity(
                  opacity: m.soon ? 0.6 : 1,
                  child: Container(
                    width: 148,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white.withValues(alpha: 0.62),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Stack(children: [
                      Positioned(
                        right: -18,
                        top: -18,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: m.color.withValues(alpha: 0.12)),
                        ),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Icon(m.icon, color: m.color, size: 34),
                        const SizedBox(height: 10),
                        Text(m.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w900, color: kNavy, height: 1.15)),
                        const SizedBox(height: 4),
                        Text(m.soon ? 'Segera hadir' : m.sub,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11.5, color: kMuted, height: 1.2)),
                      ]),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Container(
            width: 64,
            height: 4,
            decoration: BoxDecoration(color: kNavy.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
            alignment: Alignment(-1 + 2 * _f, 0),
            child: Container(
              width: 28,
              height: 4,
              decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(4)),
            ),
          ),
        ),
      ]),
    );
  }
}

class _WideCard extends StatelessWidget {
  const _WideCard({required this.m, required this.onTap});
  final M m;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Glass(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(m.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: kNavy)),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: kNavy, size: 20),
                ]),
                const SizedBox(height: 2),
                Text(m.sub, style: const TextStyle(color: kMuted)),
              ]),
            ),
            GlassIcon(icon: m.icon, color: m.color, size: 58),
          ]),
        ),
      );
}

// ───────────────────────── BELAJAR ─────────────────────────

class BelajarTab extends StatelessWidget {
  const BelajarTab({super.key, required this.insets});
  final EdgeInsets insets;

  static const _big = [bahanAjar, tugas, ujian, aiCourse, semesterPendek, bimbingan, presensi, zoom];

  @override
  Widget build(BuildContext context) {
    final aktif = bahanAjar.children.first;
    return ListView(padding: insets, children: [
      FadeSlideIn(child: _section('Belajar')),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
        children: [
          for (var i = 0; i < _big.length; i++)
            FadeSlideIn(
              delay: Duration(milliseconds: 50 * i),
              child: Pressable(
                onTap: () => openMenu(context, _big[i]),
                child: Glass(
                  radius: 24,
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    GlassIcon(icon: _big[i].icon, color: _big[i].color, size: 44),
                    const Spacer(),
                    Text(_big[i].title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900, color: kNavy, fontSize: 15)),
                    Text(_big[i].sub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, color: kMuted, height: 1.2)),
                  ]),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 20),
      _section('Materi ${aktif.title}', action: 'Semua', onAction: () => openMenu(context, bahanAjar)),
      for (final m in aktif.children)
        Padding(padding: const EdgeInsets.only(bottom: 10), child: MenuTile(m: m)),
    ]);
  }
}

// ───────────────────────── ARENA ─────────────────────────

class ArenaTab extends StatelessWidget {
  const ArenaTab({super.key, required this.insets});
  final EdgeInsets insets;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: insets, children: [
      FadeSlideIn(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFFB300)]),
            boxShadow: [BoxShadow(color: kCoral.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: const Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('ARE YOU READY?', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text('Arena Ice Breaking — belajar sambil bermain bersama teman sekelas.',
                    style: TextStyle(color: Colors.white)),
              ]),
            ),
            Icon(Icons.sports_esports_rounded, color: Colors.white, size: 64),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      for (var i = 0; i < arena.children.length; i++)
        FadeSlideIn(
          delay: Duration(milliseconds: 50 * (i + 1)),
          child: Padding(padding: const EdgeInsets.only(bottom: 10), child: MenuTile(m: arena.children[i])),
        ),
      const SizedBox(height: 10),
      _section('Hiburan & Kelas'),
      const MenuTile(m: bandel),
      const SizedBox(height: 10),
      const MenuTile(m: pakta),
    ]);
  }
}

// ───────────────────────── DOSEN ─────────────────────────

class DosenTab extends StatelessWidget {
  const DosenTab({super.key, required this.insets});
  final EdgeInsets insets;

  static const _menu = [
    M('About Me', sub: 'Keahlian, minat riset & skills', icon: Icons.person_rounded, color: kMint, route: 'about'),
    M('History', sub: 'Pendidikan & pengalaman', icon: Icons.history_edu_rounded, color: kGold, route: 'history'),
    works,
    M('Reflection', sub: 'Kata mahasiswa', icon: Icons.format_quote_rounded, color: kPurple, route: 'reflection'),
    M('Kontak', sub: 'Email & Instagram', icon: Icons.mail_rounded, color: kCoral, route: 'contact'),
  ];

  @override
  Widget build(BuildContext context) {
    final dosen = Session.instance.student?.isDosen ?? false;
    return ListView(padding: insets, children: [
      const FadeSlideIn(child: ProfileCard()),
      const SizedBox(height: 16),
      if (dosen) ...[
        const FadeSlideIn(child: MenuTile(m: areaDosen)),
        const SizedBox(height: 10),
      ],
      for (var i = 0; i < _menu.length; i++)
        FadeSlideIn(
          delay: Duration(milliseconds: 50 * (i + 1)),
          child: Padding(padding: const EdgeInsets.only(bottom: 10), child: MenuTile(m: _menu[i])),
        ),
    ]);
  }
}
