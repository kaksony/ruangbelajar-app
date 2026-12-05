// Kartu promo bergambar (ilustrasi digambar dengan kode: gradasi, lingkaran, kilau, ikon melayang)
// dan carousel yang bergeser otomatis. Dipakai di layar pembuka & banner Beranda.
//
// Sengaja TIDAK memakai gambar/aset atau ikon baru → perubahan cukup dikirim lewat patch Shorebird.
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../menu_data.dart';
import '../theme.dart';

/// Ikon pendamping yang melayang di sekitar ikon utama (sudah dipakai di aplikasi → aman untuk patch).
const _satellites = [Icons.auto_awesome_rounded, Icons.emoji_events_rounded, Icons.menu_book_rounded];

class PromoCard extends StatefulWidget {
  const PromoCard({super.key, required this.m, this.kicker = 'Ruang Belajar', this.big = false, this.onTap});
  final M m;
  final String kicker;

  /// true = kartu besar layar pembuka (judul lebih besar, ilustrasi di bawah judul).
  final bool big;
  final VoidCallback? onTap;

  @override
  State<PromoCard> createState() => _PromoCardState();
}

class _PromoCardState extends State<PromoCard> with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(seconds: 4))
    ..repeat();

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final c = m.color;
    final dark = Color.lerp(c, kNavy, 0.55)!;
    final light = Color.lerp(c, Colors.white, 0.35)!;
    final r = BorderRadius.circular(widget.big ? 30 : 22);

    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      _Ribbon(widget.kicker, color: kGold, fg: kNavy),
      const SizedBox(height: 8),
      Text(m.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: widget.big ? 26 : 17,
            height: 1.12,
            shadows: [Shadow(color: dark.withValues(alpha: 0.5), blurRadius: 12, offset: const Offset(0, 3))],
          )),
      if (m.sub.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(m.sub,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: widget.big ? 14.5 : 12.5, height: 1.25)),
      ],
      SizedBox(height: widget.big ? 14 : 10),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: widget.big ? 8 : 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: dark.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Buka sekarang',
              style: TextStyle(color: dark, fontWeight: FontWeight.w900, fontSize: widget.big ? 13.5 : 12)),
          const SizedBox(width: 4),
          Icon(Icons.arrow_forward_rounded, color: dark, size: widget.big ? 18 : 15),
        ]),
      ),
    ]);

    return Pressable(
      onTap: widget.onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: [BoxShadow(color: dark.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        child: ClipRRect(
          borderRadius: r,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [dark, c, light],
                stops: const [0, 0.55, 1],
              ),
            ),
            child: LayoutBuilder(builder: (context, box) {
              final art = math.min(box.maxHeight * (widget.big ? 0.42 : 0.78), box.maxWidth * 0.42);
              return Stack(children: [
                Positioned.fill(child: CustomPaint(painter: _DecorPainter(seed: m.title.hashCode, tint: light))),
                // Ilustrasi: ikon utama besar + ikon kecil yang melayang naik-turun.
                Positioned(
                  right: widget.big ? box.maxWidth * 0.08 : 10,
                  bottom: widget.big ? box.maxHeight * 0.06 : (box.maxHeight - art) / 2,
                  width: art * 1.35,
                  height: art * 1.2,
                  child: AnimatedBuilder(
                    animation: _float,
                    builder: (context, _) => _Illustration(icon: m.icon, color: c, size: art, t: _float.value),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(widget.big ? 22 : 16),
                  child: Align(
                    alignment: widget.big ? Alignment.topLeft : Alignment.centerLeft,
                    // Lebar teks tetap; bila kartu pendek (HP miring) teks mengecil sendiri, tidak terpotong.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: widget.big ? Alignment.topLeft : Alignment.centerLeft,
                      child: SizedBox(
                        width: math.max(0, box.maxWidth * (widget.big ? 0.9 : 0.62) - (widget.big ? 44 : 32)),
                        child: text,
                      ),
                    ),
                  ),
                ),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

class _Ribbon extends StatelessWidget {
  const _Ribbon(this.text, {required this.color, required this.fg});
  final String text;
  final Color color;
  final Color fg;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -0.03,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6, offset: const Offset(0, 3))],
          ),
          child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w900, fontSize: 11.5, letterSpacing: 0.3)),
        ),
      );
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.icon, required this.color, required this.size, required this.t});
  final IconData icon;
  final Color color;
  final double size;
  final double t;

  @override
  Widget build(BuildContext context) {
    final a = t * 2 * math.pi;
    double bob(double phase) => math.sin(a + phase) * size * 0.04;
    final s = size * 0.36;
    return Stack(clipBehavior: Clip.none, children: [
      // Cahaya lembut di belakang ikon utama.
      Positioned(
        left: size * 0.05,
        top: size * 0.05,
        width: size * 1.15,
        height: size * 1.15,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [Colors.white.withValues(alpha: 0.45), Colors.white.withValues(alpha: 0)]),
          ),
        ),
      ),
      Positioned(
        left: size * 0.2,
        top: size * 0.12 + bob(0),
        child: GlassIcon(icon: icon, color: color, size: size * 0.85),
      ),
      Positioned(
        left: 0,
        top: size * 0.02 + bob(1.6),
        child: Transform.rotate(angle: -0.2, child: GlassIcon(icon: _satellites[0], color: kGold, size: s)),
      ),
      Positioned(
        right: 0,
        top: size * 0.3 + bob(3.1),
        child: Transform.rotate(angle: 0.18, child: GlassIcon(icon: _satellites[1], color: kCoral, size: s * 0.9)),
      ),
      Positioned(
        left: size * 0.05,
        bottom: bob(4.4),
        child: GlassIcon(icon: _satellites[2], color: kMint, size: s * 0.8),
      ),
    ]);
  }
}

/// Hiasan latar: lingkaran tembus pandang, cincin, titik-titik, dan kilau bintang.
class _DecorPainter extends CustomPainter {
  _DecorPainter({required this.seed, required this.tint});
  final int seed;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final w = size.width, h = size.height;
    final fill = Paint()..color = Colors.white.withValues(alpha: 0.10);
    canvas.drawCircle(Offset(w * 0.92, h * 0.08), h * 0.55, fill);
    canvas.drawCircle(Offset(w * 0.05, h * 1.05), h * 0.45, fill);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawCircle(Offset(w * 0.78, h * 0.62), h * 0.42, ring);
    // Titik-titik pola.
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.22);
    for (var i = 0; i < 5; i++) {
      for (var j = 0; j < 3; j++) {
        canvas.drawCircle(Offset(w * 0.06 + i * 11, h * 0.86 - j * 11), 1.8, dot);
      }
    }
    // Kilau bintang 4 sudut.
    final star = Paint()..color = Colors.white.withValues(alpha: 0.75);
    for (var i = 0; i < 4; i++) {
      final p = Offset(w * (0.45 + rnd.nextDouble() * 0.5), h * (0.08 + rnd.nextDouble() * 0.8));
      final r = 3.0 + rnd.nextDouble() * 4;
      final path = Path()
        ..moveTo(p.dx, p.dy - r * 2)
        ..quadraticBezierTo(p.dx, p.dy, p.dx + r * 2, p.dy)
        ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + r * 2)
        ..quadraticBezierTo(p.dx, p.dy, p.dx - r * 2, p.dy)
        ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - r * 2);
      canvas.drawPath(path, star);
    }
  }

  @override
  bool shouldRepaint(_DecorPainter old) => old.seed != seed || old.tint != tint;
}

/// Carousel kartu promo: bergeser otomatis tiap 5 detik, titik penanda di bawah.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key, required this.slides, required this.onTap, this.big = false, this.kickers = const []});
  final List<M> slides;
  final void Function(M m) onTap;
  final bool big;
  final List<String> kickers;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final _pc = PageController();
  Timer? _t;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5), (_) {
      final n = widget.slides.length;
      if (!_pc.hasClients || n < 2) return;
      _pc.animateToPage((_page + 1) % n, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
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
    final n = widget.slides.length;
    return Column(children: [
      Expanded(
        child: PageView.builder(
          controller: _pc,
          itemCount: n,
          onPageChanged: (p) => setState(() => _page = p),
          itemBuilder: (c, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
            child: PromoCard(
              m: widget.slides[i],
              big: widget.big,
              kicker: i < widget.kickers.length ? widget.kickers[i] : 'Ruang Belajar',
              onTap: () => widget.onTap(widget.slides[i]),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < n; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: _page == i ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: _page == i ? (widget.big ? Colors.white : kBlue) : (widget.big ? Colors.white54 : kNavy.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(9),
            ),
          ),
      ]),
    ]);
  }
}
