// Intro sinematik "liquid glass" Ruang Belajar (6,4 detik), digambar penuh dengan kode (tanpa video).
// Alur: ikon diketuk > intro > layar awal (WelcomePage). Hanya saat cold start; ketuk layar setelah 1 detik = lewati.
// Satu AnimationController memegang seluruh garis waktu; semua lapisan dihitung dari waktu `t` (detik).
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const String kLogoAsset = 'assets/logo_ruang_belajar.webp';
const double _kTotal = 6.4; // detik
const Color _kDasar = Color(0xFF050A1F);

// Warna neon: pink, ungu, biru, cyan, jingga.
const List<Color> _kNeon = [
  Color(0xFFFF4FA3),
  Color(0xFF9B5CFF),
  Color(0xFF3D7BFF),
  Color(0xFF28E0F0),
  Color(0xFFFF9A3C),
  Color(0xFFFF4FA3),
];

double _s(double t, double a, double b, [Curve c = Curves.linear]) => c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
double _lerp(double a, double b, double x) => a + (b - a) * x;

/// Membungkus layar awal: memutar intro sekali per proses, lalu menampilkan [home].
class IntroGate extends StatefulWidget {
  const IntroGate({super.key, required this.home});
  final Widget home;

  /// Intro hanya di cold start: tidak diulang saat kembali dari background, rotasi, atau navigasi.
  static bool _sudahDiputar = false;

  /// Hanya untuk uji: paksa intro berjalan walau di lingkungan tes.
  @visibleForTesting
  static bool paksaDiTes = false;

  @visibleForTesting
  static void ulang() => _sudahDiputar = false;

  @override
  State<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends State<IntroGate> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 6400));
  late final AnimationController _lewati =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  final GlobalKey _kunciHome = GlobalKey();
  bool _selesai = false;
  bool _ringkas = false; // animasi perangkat dimatikan
  bool _mulai = false;

  static bool get _dalamTes => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    _selesai = IntroGate._sudahDiputar || (_dalamTes && !IntroGate.paksaDiTes);
    IntroGate._sudahDiputar = true;
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _selesai = true);
    });
    _lewati.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _selesai = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selesai || _mulai) return;
    _mulai = true;
    precacheImage(const AssetImage(kLogoAsset), context);
    _ringkas = MediaQuery.of(context).disableAnimations;
    if (_ringkas) _c.duration = const Duration(milliseconds: 1100);
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    _lewati.dispose();
    super.dispose();
  }

  void _ketuk() {
    if (_selesai || _lewati.isAnimating || _lewati.value > 0) return;
    final detik = _c.value * (_ringkas ? 1.1 : _kTotal);
    if (detik < 1.0 && !_ringkas) return; // 1 detik pertama tidak bisa dilewati
    _lewati.forward();
  }

  @override
  Widget build(BuildContext context) {
    final homeSiap = _selesai || _c.value * _kTotal >= 5.9 || (_ringkas && _c.value >= 0.5);
    return Stack(children: [
      Positioned.fill(
        child: homeSiap
            ? KeyedSubtree(key: _kunciHome, child: widget.home)
            : const ColoredBox(key: ValueKey('dasar'), color: _kDasar),
      ),
      if (!_selesai)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _ketuk,
            child: AnimatedBuilder(
              animation: Listenable.merge([_c, _lewati]),
              builder: (context, _) {
                // Home dimuat bersamaan: dipasang sedikit sebelum crossfade supaya animasi masuknya terlihat.
                if (!homeSiap && (_c.value * _kTotal >= 5.9 || (_ringkas && _c.value >= 0.5))) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() {});
                  });
                }
                final fadeLewati = 1 - Curves.easeIn.transform(_lewati.value);
                final child = _ringkas
                    ? _IntroRingkas(v: _c.value)
                    : _IntroScene(t: _c.value * _kTotal);
                return Opacity(opacity: fadeLewati.clamp(0.0, 1.0), child: child);
              },
            ),
          ),
        ),
    ]);
  }
}

/// Versi singkat saat animasi perangkat dimatikan: logo muncul sebentar lalu lanjut.
class _IntroRingkas extends StatelessWidget {
  const _IntroRingkas({required this.v});
  final double v;
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final op = (_s(v, 0, 0.3) * (1 - _s(v, 0.7, 1.0))).clamp(0.0, 1.0);
    return ColoredBox(
      color: Color.fromRGBO(5, 10, 31, 1 - _s(v, 0.5, 1.0)),
      child: Center(child: Opacity(opacity: op, child: Image.asset(kLogoAsset, width: w * 0.5))),
    );
  }
}

class _IntroScene extends StatelessWidget {
  const _IntroScene({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width, h = size.height;

    // ---- Posisi dasar ----
    final barH = 66.0;
    final p1 = _s(t, 0.5, 0.8, Curves.easeOutBack); // lingkaran kaca muncul
    final p2 = _s(t, 0.8, 1.3, Curves.easeInOutCubic); // melebar jadi pill
    final barW = _lerp(barH, w * 0.88, p2);
    final star = Offset(w * 0.94 - 33, h / 2); // pusat bintang di ujung kanan bar
    final bintangMuncul = _s(t, 2.5, 2.85, Curves.easeOutBack);

    // ---- Kamera ----
    final z1 = _s(t, 2.5, 3.0, Curves.easeInOutCubic);
    final z2 = _s(t, 3.5, 4.1, Curves.easeInCubic);
    final skala = (1 + 0.6 * z1) * (1 + (8 / 1.6 - 1) * z2);
    final fokus = Offset.lerp(Offset.lerp(star, Offset(w * 0.6, h / 2), z1)!, Offset(w / 2, h / 2), z2)!;
    final kamera = Matrix4.identity()
      ..translateByDouble(fokus.dx, fokus.dy, 0, 1)
      ..scaleByDouble(skala, skala, 1, 1)
      ..translateByDouble(-star.dx, -star.dy, 0, 1);
    final zoomAwal = _lerp(1.08, 1.0, _s(t, 0, 1.3, Curves.easeOut));
    final sigmaGerak = 12.0 * _s(t, 3.5, 4.0, Curves.easeIn) * (1 - _s(t, 4.0, 4.2));

    // ---- Lapisan ----
    final opSenja = _s(t, 0, 0.5) * (1 - _s(t, 3.95, 4.25));
    final opDaun = _s(t, 3.9, 4.3) * (1 - _s(t, 5.2, 5.9));
    final opGlow = _s(t, 3.9, 4.4);
    final kilat = (_s(t, 3.55, 3.95, Curves.easeIn) * (1 - _s(t, 3.95, 4.45))).clamp(0.0, 1.0);
    final opAkhir = 1 - _s(t, 6.0, 6.4, Curves.easeIn); // crossfade ke Home

    Widget senja = Opacity(
      opacity: opSenja,
      child: Transform.scale(
        scale: zoomAwal,
        child: Transform(
          transform: kamera,
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(clipBehavior: Clip.none, children: [
              const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _SenjaPainter()))),
              if (p1 > 0) _bar(t, w, h, barH, barW, p1, p2, star, bintangMuncul),
              _kursor(t, star),
              _riak(t, star),
            ]),
          ),
        ),
      ),
    );
    if (sigmaGerak > 0.4) {
      senja = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: sigmaGerak, sigmaY: sigmaGerak, tileMode: TileMode.decal),
        child: senja,
      );
    }

    return Opacity(
      opacity: opAkhir.clamp(0.0, 1.0),
      child: Stack(fit: StackFit.expand, children: [
        const ColoredBox(color: _kDasar),
        if (opGlow > 0) Opacity(opacity: opGlow, child: CustomPaint(painter: _GlowAkhirPainter(t))),
        if (opDaun > 0)
          Opacity(
            opacity: opDaun,
            child: Transform.scale(
              scale: _lerp(1.15, 1.0, _s(t, 4.0, 5.4, Curves.easeOut)),
              child: const RepaintBoundary(child: _Daun()),
            ),
          ),
        senja,
        if (kilat > 0) ColoredBox(color: Color.fromRGBO(255, 245, 255, kilat)),
        if (t >= 3.9) _kacaDanLogo(t, w, h),
      ]),
    );
  }

  // ---------- Search bar kaca ----------
  Widget _bar(double t, double w, double h, double barH, double barW, double p1, double p2, Offset star, double bintang) {
    final left = w / 2 - barW / 2;
    final top = h / 2 - barH / 2;
    final tampil = 'Ruang Belajar';
    final n = ((t - 1.3) / 0.085).floor().clamp(0, tampil.length);
    final kedip = (t * 1000 ~/ 420).isEven;
    final kursor = t >= 1.3 && t < 3.4 && (n < tampil.length || kedip);
    final teks = tampil.substring(0, n) + (kursor ? '|' : '');
    final neon = _s(t, 2.5, 2.8) * (1 - _s(t, 3.85, 4.1));
    final isi = _s(t, 1.0, 1.3);

    // Tekan bintang: mengecil lalu membesar.
    double tekan = 1.0;
    if (t >= 3.3 && t < 3.42) {
      tekan = _lerp(1.0, 0.72, _s(t, 3.3, 3.42, Curves.easeOut));
    } else if (t >= 3.42) {
      tekan = _lerp(0.72, 1.0, _s(t, 3.42, 3.6, Curves.easeOutBack));
    }
    final ukuranBintang = 46.0 * bintang * tekan;

    return Positioned(
      left: left,
      top: top,
      width: barW,
      height: barH,
      child: Transform.scale(
        scale: p1.clamp(0.0, 1.2),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(barH / 2),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(barH / 2),
                    border: Border.all(color: const Color(0x8CFFFFFF), width: 1.3),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x38FFFFFF), Color(0x10FFFFFF)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Kilau di tepi atas.
          Positioned(
            left: barH * 0.45,
            right: barH * 0.45,
            top: 3,
            height: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(colors: [Color(0x00FFFFFF), Color(0x99FFFFFF), Color(0x00FFFFFF)]),
              ),
            ),
          ),
          // Kaca pembesar: di tengah saat masih lingkaran, bergeser ke kiri saat melebar.
          Positioned(
            left: _lerp((barW - 28) / 2, 24, p2),
            top: (barH - 28) / 2,
            width: 28,
            height: 28,
            child: const CustomPaint(painter: _LupaPainter()),
          ),
          if (isi > 0)
            Positioned(
              left: 70,
              right: 70,
              top: 0,
              bottom: 0,
              child: Opacity(
                opacity: isi,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    teks,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      shadows: [Shadow(color: Color(0x66000000), blurRadius: 8)],
                    ),
                  ),
                ),
              ),
            ),
          if (neon > 0)
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _NeonPainter(angle: t * 2 * math.pi * 0.9, alpha: neon))),
            ),
          if (bintang > 0)
            Positioned(
              left: barW - 10 - 23 - ukuranBintang / 2,
              top: barH / 2 - ukuranBintang / 2,
              width: ukuranBintang,
              height: ukuranBintang,
              child: const CustomPaint(painter: _BintangPainter()),
            ),
        ]),
      ),
    );
  }

  // ---------- Kursor panah ----------
  Widget _kursor(double t, Offset star) {
    final gerak = _s(t, 3.0, 3.3, Curves.easeOutCubic);
    final hilang = 1 - _s(t, 3.55, 3.8);
    if (t < 3.0 || hilang <= 0) return const SizedBox.shrink();
    final dari = Offset(star.dx + 190, star.dy + 330);
    final tujuan = Offset(star.dx + 6, star.dy + 8);
    final p = Offset.lerp(dari, tujuan, gerak)!;
    final tekan = t >= 3.3 && t < 3.45 ? 0.85 : 1.0;
    return Positioned(
      left: p.dx,
      top: p.dy,
      child: Opacity(
        opacity: hilang * _s(t, 3.0, 3.1),
        child: Transform.scale(
          scale: tekan,
          alignment: Alignment.topLeft,
          child: const SizedBox(width: 44, height: 44, child: CustomPaint(painter: _KursorPainter())),
        ),
      ),
    );
  }

  // ---------- Riak cahaya saat bintang ditekan ----------
  Widget _riak(double t, Offset star) {
    if (t < 3.35 || t > 4.0) return const SizedBox.shrink();
    final p = _s(t, 3.35, 3.95, Curves.easeOut);
    return Positioned(
      left: star.dx - 120,
      top: star.dy - 120,
      width: 240,
      height: 240,
      child: IgnorePointer(child: CustomPaint(painter: _RiakPainter(p))),
    );
  }

  // ---------- Kaca pelangi + logo (tahap 7 & 8) ----------
  Widget _kacaDanLogo(double t, double w, double h) {
    final besar = 0.5 * w;
    final d = besar * _s(t, 4.1, 5.0, Curves.easeOutCubic);
    final lebur = _s(t, 5.2, 5.8, Curves.easeIn); // kaca melebur
    final alphaKaca = 1 - lebur;
    final skalaKaca = 1 + 0.3 * lebur;

    final ukuranLogo = _lerp(d * 0.66, w * 0.55, _s(t, 5.2, 6.0, Curves.easeOutBack));
    final logoOp = _s(t, 4.1, 4.6);
    final sigma = 16.0 * (1 - _s(t, 4.2, 5.1, Curves.easeOut));
    final skalaAkhir = 1 + 0.06 * _s(t, 6.0, 6.4);

    Widget logo = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ukuranLogo * 0.26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3D7BFF).withValues(alpha: 0.45 * _s(t, 5.2, 6.0)),
            blurRadius: 50,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Image.asset(kLogoAsset, width: ukuranLogo, height: ukuranLogo, filterQuality: FilterQuality.medium),
    );
    if (sigma > 0.3) {
      logo = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.decal),
        child: logo,
      );
    }

    return Stack(fit: StackFit.expand, children: [
      if (d > 1 && alphaKaca > 0)
        Center(
          child: Opacity(
            opacity: alphaKaca.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: skalaKaca,
              child: SizedBox(
                width: d,
                height: d,
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: CustomPaint(painter: _KacaBulatPainter(t)),
                  ),
                ),
              ),
            ),
          ),
        ),
      Center(
        child: Opacity(
          opacity: logoOp,
          child: Transform.scale(scale: skalaAkhir, child: logo),
        ),
      ),
    ]);
  }
}

// =====================================================================================
// Pelukis (CustomPainter)
// =====================================================================================

/// Pemandangan senja: langit biru ke jingga, pegunungan, danau berpendar.
class _SenjaPainter extends CustomPainter {
  const _SenjaPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final hz = h * 0.56;
    // Langit
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, hz + 2),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, hz), const [
          Color(0xFF1B3358),
          Color(0xFF38598B),
          Color(0xFF7C76A6),
          Color(0xFFD98B78),
        ], const [0, 0.42, 0.75, 1]),
    );
    // Pendar matahari terbenam
    canvas.drawRect(
      Rect.fromLTWH(0, hz * 0.55, w, hz * 0.5),
      Paint()
        ..shader = ui.Gradient.radial(Offset(w * 0.72, hz), w * 0.7, const [Color(0x88FFB38A), Color(0x00FFB38A)]),
    );
    // Awan tipis
    final awan = Paint()..color = const Color(0x33FF9CB0);
    for (final c in const [Offset(0.18, 0.18), Offset(0.62, 0.12), Offset(0.82, 0.3), Offset(0.35, 0.36)]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(w * c.dx, hz * c.dy * 2), width: w * 0.26, height: 9), awan);
    }
    // Pegunungan jauh (kanan)
    final jauh = Path()..moveTo(w * 0.28, hz);
    final r = math.Random(11);
    var x = w * 0.28;
    while (x < w) {
      x += w * (0.05 + r.nextDouble() * 0.05);
      jauh.lineTo(x, hz - h * (0.03 + r.nextDouble() * 0.09) * (0.5 + (x / w)));
    }
    jauh
      ..lineTo(w, hz)
      ..close();
    canvas.drawPath(jauh, Paint()..color = const Color(0xFF6A5A86));
    // Pegunungan dekat (kanan), tersorot jingga
    final dekat = Path()
      ..moveTo(w * 0.5, hz)
      ..lineTo(w * 0.62, hz - h * 0.05)
      ..lineTo(w * 0.72, hz - h * 0.085)
      ..lineTo(w * 0.8, hz - h * 0.06)
      ..lineTo(w * 0.9, hz - h * 0.1)
      ..lineTo(w, hz - h * 0.07)
      ..lineTo(w, hz)
      ..close();
    canvas.drawPath(
      dekat,
      Paint()
        ..shader = ui.Gradient.linear(Offset(w * 0.8, hz - h * 0.1), Offset(w * 0.8, hz), const [
          Color(0xFF8E4A5E),
          Color(0xFF4A3358),
        ]),
    );
    // Danau
    final danau = Rect.fromLTWH(0, hz, w, h - hz);
    canvas.drawRect(
      danau,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, hz), Offset(0, h), const [
          Color(0xFF5A5B86),
          Color(0xFF2A3560),
          Color(0xFF111A3A),
        ], const [0, 0.35, 1]),
    );
    // Pantulan & riak air
    final riak = Paint()..strokeCap = StrokeCap.round;
    final rr = math.Random(5);
    for (var i = 0; i < 46; i++) {
      final y = hz + 6 + rr.nextDouble() * (h - hz - 20);
      final len = w * (0.06 + rr.nextDouble() * 0.16);
      final xx = rr.nextDouble() * w;
      riak
        ..strokeWidth = 1.4
        ..color = (rr.nextBool() ? const Color(0xFFFFB0A0) : const Color(0xFF8FA0E0)).withValues(alpha: 0.08 + 0.1 * (1 - (y - hz) / (h - hz)));
      canvas.drawLine(Offset(xx, y), Offset(xx + len, y), riak);
    }
    // Tanjung berbatu (kiri) tersorot jingga
    final batu = Path()
      ..moveTo(0, hz + h * 0.06)
      ..lineTo(0, hz - h * 0.1)
      ..quadraticBezierTo(w * 0.07, hz - h * 0.115, w * 0.14, hz - h * 0.05)
      ..quadraticBezierTo(w * 0.28, hz + h * 0.01, w * 0.46, hz + h * 0.035)
      ..quadraticBezierTo(w * 0.3, hz + h * 0.07, 0, hz + h * 0.07)
      ..close();
    canvas.drawPath(
      batu,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, hz - h * 0.1), Offset(0, hz + h * 0.07), const [
          Color(0xFF3A2428),
          Color(0xFF9A5448),
          Color(0xFF3A2024),
        ], const [0, 0.7, 1]),
    );
    // Vinyet halus
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = ui.Gradient.radial(Offset(w / 2, h / 2), h * 0.75, const [Color(0x00000000), Color(0x66000820)], const [0.6, 1]),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Dedaunan hijau yang diburamkan (latar tahap 7).
class _Daun extends StatelessWidget {
  const _Daun();
  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5, tileMode: TileMode.clamp),
      child: const CustomPaint(painter: _DaunPainter(), size: Size.infinite),
    );
  }
}

class _DaunPainter extends CustomPainter {
  const _DaunPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), const [Color(0xFF244A2A), Color(0xFF0E2214), Color(0xFF07120A)], const [0, 0.55, 1]),
    );
    final r = math.Random(21);
    // Cahaya tembus di sela daun
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(w * (0.15 + r.nextDouble() * 0.7), h * (0.2 + r.nextDouble() * 0.6)),
        w * (0.1 + r.nextDouble() * 0.16),
        Paint()..color = const Color(0xFF9CD27A).withValues(alpha: 0.10 + r.nextDouble() * 0.1),
      );
    }
    const hijau = [Color(0xFF2F6B35), Color(0xFF3F8A3F), Color(0xFF1E4D27), Color(0xFF58A24A), Color(0xFF143A1C)];
    for (var i = 0; i < 150; i++) {
      // Lebih rapat di tepi atas & samping, longgar di tengah (tempat kaca).
      final edge = r.nextDouble();
      final dx = (edge < 0.5 ? r.nextDouble() * 0.5 : 0.5 + r.nextDouble() * 0.5) * w;
      final dy = (r.nextDouble() < 0.6 ? r.nextDouble() * 0.45 : r.nextDouble()) * h;
      final panjang = w * (0.07 + r.nextDouble() * 0.12);
      canvas
        ..save()
        ..translate(dx, dy)
        ..rotate(r.nextDouble() * math.pi * 2);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: panjang, height: panjang * 0.42),
        Paint()..color = hijau[r.nextInt(hijau.length)].withValues(alpha: 0.55 + r.nextDouble() * 0.4),
      );
      canvas.restore();
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = ui.Gradient.radial(Offset(w / 2, h / 2), h * 0.7, const [Color(0x00000000), Color(0x99000000)], const [0.45, 1]),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Latar akhir: biru gelap dengan pendar ungu-merah yang berdenyut pelan.
class _GlowAkhirPainter extends CustomPainter {
  const _GlowAkhirPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), const [Color(0xFF07123A), Color(0xFF050A1F)]),
    );
    final den = 0.5 + 0.5 * math.sin(t * 2.2);
    void pendar(Offset c, double rad, Color col, double a) {
      canvas.drawCircle(
        c,
        rad,
        Paint()..shader = ui.Gradient.radial(c, rad, [col.withValues(alpha: a), col.withValues(alpha: 0)]),
      );
    }

    pendar(Offset(w * 0.18, h * 0.12), w * 0.75, const Color(0xFFB0203C), 0.32 + 0.06 * den);
    pendar(Offset(w * 0.88, h * 0.85), w * 0.8, const Color(0xFF7B3CFF), 0.34 + 0.06 * (1 - den));
    pendar(Offset(w * 0.5, h * 0.5), w * 0.55, const Color(0xFF2F6BFF), 0.22);
  }

  @override
  bool shouldRepaint(covariant _GlowAkhirPainter old) => old.t != t;
}

class _LupaPainter extends CustomPainter {
  const _LupaPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    final r = size.width * 0.36;
    final c = Offset(size.width * 0.42, size.height * 0.42);
    canvas.drawCircle(c, r, p);
    canvas.drawLine(c + Offset(r * 0.72, r * 0.72), Offset(size.width * 0.92, size.height * 0.92), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

Path _bintangJalur(Offset c, double r) {
  const k = 0.2;
  return Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + r * k, c.dy - r * k, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + r * k, c.dy + r * k, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - r * k, c.dy + r * k, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - r * k, c.dy - r * k, c.dx, c.dy - r)
    ..close();
}

/// Bintang empat sudut bergradien (desain sendiri).
class _BintangPainter extends CustomPainter {
  const _BintangPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final jalur = _bintangJalur(c, r * 0.92);
    canvas.drawPath(
      jalur,
      Paint()
        ..color = const Color(0xFFFF7AC8).withValues(alpha: 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawPath(
      jalur,
      Paint()
        ..shader = ui.Gradient.linear(Offset(c.dx - r, c.dy - r), Offset(c.dx + r, c.dy + r), const [
          Color(0xFFFF6FB5),
          Color(0xFFFFA05A),
          Color(0xFFB36BFF),
          Color(0xFF55A8FF),
        ], const [0, 0.35, 0.7, 1]),
    );
    canvas.drawPath(
      _bintangJalur(c, r * 0.42),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Tepi bar menyala neon yang berputar.
class _NeonPainter extends CustomPainter {
  const _NeonPainter({required this.angle, required this.alpha});
  final double angle, alpha;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(size.height / 2));
    final shader = SweepGradient(colors: _kNeon, transform: GradientRotation(angle)).createShader(rect);
    canvas.saveLayer(rect.inflate(24), Paint()..color = Color.fromRGBO(0, 0, 0, alpha.clamp(0.0, 1.0)));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NeonPainter old) => old.angle != angle || old.alpha != alpha;
}

class _KursorPainter extends CustomPainter {
  const _KursorPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final jalur = Path()
      ..moveTo(0, 0)
      ..lineTo(s * 0.92, s * 0.40)
      ..lineTo(s * 0.50, s * 0.52)
      ..lineTo(s * 0.40, s * 0.94)
      ..close();
    canvas.drawPath(
      jalur,
      Paint()
        ..color = const Color(0xFFFF7AC8).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      jalur,
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(s, s), const [Color(0xFF2B2E8F), Color(0xFF14164D)]),
    );
    canvas.drawPath(
      jalur,
      Paint()
        ..color = const Color(0xFFFFB6E4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _RiakPainter extends CustomPainter {
  const _RiakPainter(this.p);
  final double p;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 2; i++) {
      final q = (p - i * 0.18).clamp(0.0, 1.0);
      if (q <= 0) continue;
      canvas.drawCircle(
        c,
        14 + q * 100,
        Paint()
          ..color = Color.lerp(const Color(0xFFFFFFFF), const Color(0xFFFF7AC8), i * 0.6)!.withValues(alpha: (1 - q) * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - q) + 1
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
    canvas.drawCircle(
      c,
      40 * (1 - p) + 10,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: (1 - p) * 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
  }

  @override
  bool shouldRepaint(covariant _RiakPainter old) => old.p != p;
}

/// Lingkaran kaca berkilau pelangi (di atas latar yang sudah diburamkan oleh BackdropFilter).
class _KacaBulatPainter extends CustomPainter {
  const _KacaBulatPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    // Dasar kaca
    canvas.drawCircle(c, r, Paint()..color = const Color(0x22FFFFFF));
    // Pelangi berputar
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = SweepGradient(
          colors: const [
            Color(0x66FF6FB5),
            Color(0x66FFB36B),
            Color(0x6670E0FF),
            Color(0x669B5CFF),
            Color(0x66FF6FB5),
          ],
          transform: GradientRotation(t * 1.6),
        ).createShader(rect),
    );
    // Kilau cahaya kiri-atas
    canvas.drawCircle(
      c,
      r,
      Paint()..shader = ui.Gradient.radial(Offset(r * 0.6, r * 0.5), r * 0.9, const [Color(0x66FFFFFF), Color(0x00FFFFFF)]),
    );
    // Tepi kaca
    canvas.drawCircle(
      c,
      r - 1.2,
      Paint()
        ..shader = SweepGradient(
          colors: const [Color(0xCCFFFFFF), Color(0x33FFFFFF), Color(0xCCFFFFFF), Color(0x33FFFFFF), Color(0xCCFFFFFF)],
          transform: GradientRotation(t * 0.8),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _KacaBulatPainter old) => old.t != t;
}
