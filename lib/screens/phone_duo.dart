// Banner "HP lipat" (duo) ala iPhone duo — mekanik lipat mengikuti contoh Jetpack Compose (MainActivity.kt):
//
// - SATU nilai kemajuan p (0 = tertutup, 1 = terbuka) mengatur semuanya: putaran layar, geser ke tengah,
//   bayangan lipatan, blur gerak, dan kemiringan 3D → selalu sinkron, tidak ada gerakan yang "lepas".
// - Layar KANAN diam (tempat engsel). Layar KIRI berayun 180° pada engsel di tepi kanannya seperti sampul buku;
//   saat tertutup ia menumpuk di atas layar kanan dan sisi belakangnya dibalik lagi agar isinya terbaca.
// - Perangkat bergeser ke tengah saat membuka, dengan sedikit kemiringan 3D yang hilang saat rata.
// - Kurva lipat = CubicBezier(0.5, 0, 0.15, 1), 1,3 detik (sama dengan FoldEasing di contoh).
// - Isi layar TIDAK dibangun ulang tiap frame: logo digambar ulang lewat CustomPainter(repaint: animasi),
//   daftar web hanya digeser (Transform). Yang berubah per frame hanya matriks transformasi → halus 60/120 fps.
//
// Isi layar (tidak diubah): kiri = animasi logo DOSENMARSONO (garis neon: tablet → kartu → HP → laptop → jam →
// ketik nama → kapsul kuning), kanan = halaman web Kak Sony. Semua digambar dengan kode → cukup lewat patch.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../menu_data.dart';

const _lime = Color(0xFF8BF35B);
const _teal = Color(0xFF3CCFD0);
const _yellow = Color(0xFFFFC61A);
const _night = Color(0xFF0D1320);
const _ink = Color(0xFF1F2A33);
const _edge = Color(0x33FFFFFF);
const _brand = 'DOSENMARSONO';

/// Lama satu putaran penuh (tertutup → buka → isi berjalan → tutup).
const kDuoCycle = Duration(seconds: 16);

/// Kurva lipat (sama dengan FoldEasing di contoh Compose).
const _foldEase = Cubic(0.5, 0.0, 0.15, 1.0);

/// Lama buka / tutup: 1,3 detik dari putaran 16 detik.
const _foldSpan = 1.3 / 16;

/// Kemiringan 3D perangkat saat tertutup (hilang saat rata).
const _tiltY = 9 * math.pi / 180;
const _tiltX = 3 * math.pi / 180;

/// Blur gerak maksimum di tengah ayunan (piksel logis).
const _maxBlur = 4.0;

/// Foto mahasiswa untuk latar banner. Letakkan di hosting (server/banner.jpg → /ruangbelajar/banner.jpg):
/// mengganti foto cukup mengunggah berkas baru — tanpa build / patch. Bila belum ada / offline → hanya gradasi biru.
const kBannerPhotoUrl =
    String.fromEnvironment('BANNER_PHOTO_URL', defaultValue: 'https://dosenmarsono.estate/ruangbelajar/banner.jpg');

/// Seberapa terlihat fotonya (0 = hilang, 1 = penuh). Atur di sini bila terlalu jelas / terlalu pudar.
const kBannerPhotoOpacity = 0.40;

/// Panggung banner HP lipat, tiga lapis dari belakang ke depan:
///  1) latar gradasi biru-navy, 2) foto mahasiswa transparan (memudar di tepi atas-bawah), 3) HP lipat.
/// Tinggi panggung mengikuti ukuran HP lipat (bukan memenuhi layar) → tidak makan tempat.
class DuoStage extends StatelessWidget {
  const DuoStage({super.key, required this.items, this.onTap, this.height, this.photoUrl = kBannerPhotoUrl});
  final List<M> items;
  final VoidCallback? onTap;

  /// Tinggi panggung; null = mengisi ruang yang diberikan.
  final double? height;
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    final stage = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16233F), Color(0xFF233E7A), Color(0xFF3B6FE0)],
        ),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.30), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(fit: StackFit.expand, children: [
          if (photoUrl.isNotEmpty)
            // Foto transparan; memudar di tepi atas & bawah supaya menyatu dengan latar.
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
                stops: [0, 0.22, 0.78, 1],
              ).createShader(r),
              child: Opacity(
                opacity: kBannerPhotoOpacity,
                child: Image.network(
                  photoUrl,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.15),
                  cacheWidth: 900,
                  gaplessPlayback: true,
                  // Belum diunggah / offline: tampil gradasi saja (tanpa galat).
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 600),
                    child: child,
                  ),
                ),
              ),
            ),
          // Sedikit gelap di tengah agar HP lipat tetap menonjol di atas foto.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [Colors.black.withValues(alpha: 0.28), Colors.transparent],
                radius: 0.75,
              ),
            ),
          ),
          PhoneDuoBanner(items: items, onTap: onTap),
        ]),
      ),
    );
    return height == null ? stage : SizedBox(height: height, child: stage);
  }
}

class PhoneDuoBanner extends StatefulWidget {
  const PhoneDuoBanner({super.key, required this.items, this.onTap});

  /// Menu web yang tampil bergulir di layar kanan.
  final List<M> items;
  final VoidCallback? onTap;

  @override
  State<PhoneDuoBanner> createState() => _PhoneDuoBannerState();
}

class _PhoneDuoBannerState extends State<PhoneDuoBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: kDuoCycle)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: RepaintBoundary(
        child: LayoutBuilder(builder: (context, box) {
          // Ukuran mengikuti layar (rasio layar 340:470 seperti contoh); saat terbuka muat dalam 92% lebar.
          var pw = math.min(box.maxWidth * 0.92 / 2, box.maxHeight * 0.84 * (340 / 470));
          pw = math.max(pw, 40);
          final ph = pw * 470 / 340;
          // Isi layar dibangun SEKALI; animasi hanya menggambar ulang / menggeser.
          final left = _Shell(radius: pw * 0.065, child: CustomPaint(painter: _LiveLogoPainter(_c), size: Size.infinite));
          final right = _Shell(radius: pw * 0.065, child: _WebScreen(items: widget.items, anim: _c));
          return Center(
            child: SizedBox(
              width: pw * 2 + pw * 0.006,
              height: ph,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => _Device(p: duoOpenness(_c.value), pw: pw, ph: ph, left: left, right: right),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ───────────────────────── Linimasa ─────────────────────────

double _ease(double x) => Curves.easeInOutCubic.transform(x.clamp(0.0, 1.0));

/// Seberapa terbuka HP (0 = tertutup, 1 = terbuka penuh).
double duoOpenness(double t) {
  if (t < 0.05) return 0;
  if (t < 0.05 + _foldSpan) return _foldEase.transform((t - 0.05) / _foldSpan);
  if (t < 0.80) return 1;
  if (t < 0.80 + _foldSpan) return 1 - _foldEase.transform((t - 0.80) / _foldSpan);
  return 0;
}

/// Kemajuan animasi logo (0..1). Logo terus berjalan dari layar luar ke layar dalam (menyatu),
/// selesai sebagai kapsul kuning tepat sebelum HP menutup → layar luar berakhir dengan logo DOSENMARSONO.
double duoLogoProgress(double t) => ((t - 0.10) / 0.70).clamp(0.0, 1.0);

// ───────────────────────── Mesin lipat ─────────────────────────

class _Device extends StatelessWidget {
  const _Device({required this.p, required this.pw, required this.ph, required this.left, required this.right});
  final double p;
  final double pw;
  final double ph;
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    final gap = pw * 0.006;
    final angle = math.pi * (1 - p); // 180° tertutup → 0° terbuka
    final mid = math.sin(p * math.pi); // paling kuat di tengah ayunan
    final blur = mid > 0.08 ? mid * _maxBlur : 0.0;
    final back = p < 0.5; // sudut > 90° → yang terlihat sisi belakang layar kiri

    // Layar kiri: berayun pada engsel di tepi kanannya, mendekat ke arah penonton.
    Widget swing = Stack(fit: StackFit.expand, children: [
      // Sisi belakang dibalik lagi (cermin) agar isi tetap terbaca.
      back ? Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(-1, 1, 1), child: left) : left,
      // Makin miring → makin gelap (bayangan cahaya).
      if (mid > 0.01)
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(pw * 0.065),
              color: Colors.black.withValues(alpha: 0.55 * mid),
            ),
          ),
        ),
    ]);
    if (blur > 0) {
      swing = ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur), child: swing);
    }

    return Transform(
      alignment: Alignment.center,
      // Satu kamera untuk seluruh perangkat → perspektif kedua layar konsisten.
      transform: Matrix4.identity()
        ..setEntry(3, 2, 1 / (pw * 5.5))
        ..translateByDouble(-(pw + gap) / 2 * (1 - p), 0, 0, 1) // geser ke tengah saat terbuka
        ..rotateY(_tiltY * (1 - p))
        ..rotateX(_tiltX * (1 - p)),
      child: Stack(clipBehavior: Clip.none, children: [
        // Bayangan lantai lembut, melebar mengikuti perangkat.
        Positioned(
          left: pw + gap - pw * p - pw * 0.04,
          width: pw * (1 + p) + gap + pw * 0.08,
          top: ph * 0.985,
          height: ph * 0.07,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              gradient: RadialGradient(colors: [Colors.black.withValues(alpha: 0.35), Colors.black.withValues(alpha: 0)]),
            ),
          ),
        ),
        // Layar KANAN (diam, tempat engsel) + bayangan lipatan dekat engsel.
        Positioned(
          left: pw + gap,
          top: 0,
          width: pw,
          height: ph,
          child: Stack(fit: StackFit.expand, children: [
            right,
            if (mid > 0.01)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(pw * 0.065),
                    gradient: LinearGradient(
                      colors: [Colors.black.withValues(alpha: 0.65 * mid), Colors.transparent],
                      stops: const [0, 0.45],
                    ),
                  ),
                ),
              ),
          ]),
        ),
        // Layar KIRI (berayun 180° pada engsel = tepi kanannya).
        Positioned(
          left: 0,
          top: 0,
          width: pw,
          height: ph,
          child: Transform(
            alignment: Alignment.centerRight,
            transform: Matrix4.identity()
              ..translateByDouble(gap * (1 - p), 0, 0, 1) // rapat dengan layar kanan saat tertutup
              ..rotateY(-angle),
            child: swing,
          ),
        ),
      ]),
    );
  }
}

/// Bingkai layar: sudut membulat, latar hitam, garis tepi tipis (seperti contoh).
class _Shell extends StatelessWidget {
  const _Shell({required this.radius, required this.child});
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: _edge),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: ColoredBox(color: _night, child: child),
          ),
        ),
      );
}

// ───────────────────────── Layar kiri: animasi logo ─────────────────────────

/// Menggambar ulang logo tiap frame TANPA membangun ulang widget (repaint: animasi).
class _LiveLogoPainter extends CustomPainter {
  _LiveLogoPainter(this.anim) : super(repaint: anim);
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    // Awal putaran: kapsul kuning (akhir putaran sebelumnya) memudar mulus menjadi garis tablet → tanpa lompatan.
    final intro = (t / 0.10).clamp(0.0, 1.0);
    LogoMorphPainter(duoLogoProgress(t), intro: Curves.easeInOutSine.transform(intro)).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_LiveLogoPainter old) => old.anim != anim;
}

/// Bentuk perangkat yang dilalui garis neon: (lebar, tinggi, radius) relatif terhadap sisi terpendek layar.
const _shapes = <(double, double, double)>[
  (0.50, 0.68, 0.08), // tablet tegak
  (0.80, 0.48, 0.06), // kartu / tablet mendatar
  (0.36, 0.66, 0.09), // HP
  (0.70, 0.44, 0.05), // laptop
  (0.28, 0.32, 0.10), // jam tangan
];

/// Animasi logo DOSENMARSONO. [p] 0..1: bentuk berubah (0–0.60) → ketik nama (0.60–0.82) → kapsul kuning (0.82–1).
/// Di atasnya jam real-time (jam:menit + hari, tanggal) di tengah.
class LogoMorphPainter extends CustomPainter {
  LogoMorphPainter(this.p, {this.intro = 1, DateTime? now}) : now = now ?? DateTime.now();
  final double p;

  /// 0..1 saat awal putaran: kapsul lama memudar, garis tablet muncul (1 = normal).
  final double intro;
  final DateTime now;

  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
  static const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  /// Lebar maksimum tulisan nama (agar selalu muat, termasuk di layar luar yang sempit).
  double _maxW = double.infinity;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height * 0.8);
    _maxW = size.width * 0.72;
    final c = Offset(size.width / 2, size.height * 0.56);

    // Latar gelap + tulisan kampus samar (ciri halaman depan web).
    canvas.drawRect(Offset.zero & size, Paint()..color = _night);
    final bg = TextPainter(
      text: TextSpan(
        text: 'INSTITUT\nTEKNOLOGI\nDAN BISNIS',
        style: TextStyle(color: Colors.white.withValues(alpha: 0.06), fontSize: s * 0.2, fontWeight: FontWeight.w900, height: 1.05),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    bg.paint(canvas, Offset(-s * 0.05, size.height * 0.34));

    _clock(canvas, size, s);

    if (intro < 1) {
      // Peralihan awal putaran: kapsul memudar keluar, garis tablet memudar masuk.
      _faded(canvas, size, 1 - intro, () => _pill(canvas, c, s, 1));
      _faded(canvas, size, intro, () => _morph(canvas, c, s, 0));
    } else if (p < 0.60) {
      _morph(canvas, c, s, p / 0.60);
    } else if (p < 0.82) {
      _type(canvas, c, s, (p - 0.60) / 0.22);
    } else {
      _pill(canvas, c, s, (p - 0.82) / 0.18);
    }
  }

  /// Jam real-time di tengah atas: "02:51" + "Sabtu, 6 Des". Titik dua berdenyut lembut tiap detik.
  void _clock(Canvas canvas, Size size, double s) {
    final hh = now.hour.toString().padLeft(2, '0'), mm = now.minute.toString().padLeft(2, '0');
    final colon = 0.45 + 0.55 * (0.5 + 0.5 * math.cos(now.millisecond / 1000 * 2 * math.pi));
    final big = s * 0.2;
    final style = TextStyle(color: Colors.white, fontSize: big, fontWeight: FontWeight.w300, height: 1, letterSpacing: -big * 0.02);
    final time = TextPainter(
      text: TextSpan(children: [
        TextSpan(text: hh, style: style),
        TextSpan(text: ':', style: style.copyWith(color: Colors.white.withValues(alpha: colon))),
        TextSpan(text: mm, style: style),
      ]),
      textDirection: TextDirection.ltr,
    )..layout();
    final y = size.height * 0.11;
    time.paint(canvas, Offset((size.width - time.width) / 2, y));
    final date = TextPainter(
      text: TextSpan(
        text: '${_hari[now.weekday - 1]}, ${now.day} ${_bulan[now.month - 1]}',
        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: s * 0.055, fontWeight: FontWeight.w500),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    date.paint(canvas, Offset((size.width - date.width) / 2, y + time.height + s * 0.02));
  }

  void _faded(Canvas canvas, Size size, double alpha, VoidCallback draw) {
    if (alpha <= 0.001) return;
    canvas.saveLayer(Offset.zero & size, Paint()..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0)));
    draw();
    canvas.restore();
  }

  void _morph(Canvas canvas, Offset c, double s, double q) {
    final seg = q * (_shapes.length - 1);
    final i = seg.floor().clamp(0, _shapes.length - 2);
    final local = seg - i;
    // Hanya 20% diam, 80% mengalir ke bentuk berikutnya dengan kurva sinus (tanpa hentakan).
    final m = Curves.easeInOutSine.transform(((local - 0.2) / 0.8).clamp(0.0, 1.0));
    final a = _shapes[i], b = _shapes[i + 1];
    // Di akhir fase bentuk, jam tangan mengecil menjadi kursor ketik → menyambung mulus ke pengetikan nama.
    final toCursor = Curves.easeInOutSine.transform(((q - 0.9) / 0.1).clamp(0.0, 1.0));
    var w = _lerp(a.$1, b.$1, m) * s, h = _lerp(a.$2, b.$2, m) * s, r = _lerp(a.$3, b.$3, m) * s;
    if (toCursor > 0) {
      w = _lerp(w, s * 0.008, toCursor);
      h = _lerp(h, s * 0.12, toCursor);
      r = _lerp(r, s * 0.004, toCursor);
    }
    final rect = Rect.fromCenter(center: c, width: w, height: h);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(r));
    final shader = const LinearGradient(colors: [_lime, _teal]).createShader(rect.inflate(s * 0.1));

    // Bobot tiap bentuk (untuk detail: tombol HP, alas laptop, tali jam) — mengikuti kurva yang sama.
    final pos = i + m;
    double weight(int k) => (1 - (pos - k).abs()).clamp(0.0, 1.0);

    // Kartu: kilatan isi penuh + garis gerak miring.
    final card = weight(1);
    if (card > 0) {
      canvas.drawRRect(rr, Paint()..shader = shader..color = Colors.white.withValues(alpha: card * 0.9));
      final streak = Paint()
        ..shader = shader
        ..strokeWidth = s * 0.008
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: card);
      canvas.drawLine(rect.bottomLeft + Offset(-s * 0.04, -s * 0.1), rect.centerLeft + Offset(s * 0.02, -s * 0.12), streak);
      canvas.drawLine(rect.bottomRight + Offset(-s * 0.2, s * 0.12), rect.centerRight + Offset(s * 0.03, -s * 0.02), streak);
    }

    final glow = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.035
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03);
    final line = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(rr, glow);
    canvas.drawRRect(rr, line);

    // Tablet & HP: titik/garis tombol di bawah layar.
    final dot = math.max(weight(0), weight(2));
    if (dot > 0) {
      canvas.drawCircle(Offset(c.dx, rect.bottom - s * 0.035), s * 0.008 * dot, Paint()..shader = shader);
    }
    // Laptop: alas lebar di bawah.
    final lap = weight(3);
    if (lap > 0) {
      final y = rect.bottom + s * 0.04;
      canvas.drawLine(Offset(c.dx - w * 0.62 * lap, y), Offset(c.dx + w * 0.62 * lap, y), line);
      canvas.drawLine(Offset(c.dx - w * 0.08, rect.bottom - s * 0.03), Offset(c.dx + w * 0.08, rect.bottom - s * 0.03), line);
    }
    // Jam tangan: tali atas & bawah (ikut mengecil saat berubah jadi kursor).
    final watch = weight(4) * (1 - toCursor);
    if (watch > 0) {
      final strap = Paint()..shader = shader..color = Colors.white.withValues(alpha: watch);
      final sw = w * 0.62;
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(c.dx - sw / 2, rect.top - s * 0.12 * watch, sw, s * 0.12 * watch), Radius.circular(s * 0.03)),
          strap);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(c.dx - sw / 2, rect.bottom, sw, s * 0.12 * watch), Radius.circular(s * 0.03)), strap);
    }
  }

  void _type(Canvas canvas, Offset c, double s, double q) {
    // Huruf muncul satu per satu dengan memudar lembut; tulisan tumbuh dari tengah (kursor mulai di tengah,
    // tepat di tempat jam tangan tadi mengecil) → tidak ada lompatan posisi.
    final f = (Curves.easeOutSine.transform(q.clamp(0.0, 1.0)) * 1.12 * _brand.length).clamp(0.0, _brand.length.toDouble());
    final n = f.floor();
    final frac = f - n;
    final full = _brandText(s, _brand, gradientFor: s);
    final shown = _brandText(s, _brand.substring(0, n), gradientFor: s);
    final next = n < _brand.length ? _brandText(s, _brand.substring(0, n + 1), gradientFor: s) : shown;
    final width = _lerp(shown.width, next.width, frac);
    final origin = Offset(c.dx - width / 2, c.dy - full.height / 2);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    shown.paint(canvas, Offset.zero);
    if (n < _brand.length && frac > 0) {
      // Huruf berikutnya memudar masuk (bukan muncul tiba-tiba).
      canvas.saveLayer(Rect.fromLTWH(0, 0, next.width + s, full.height), Paint()..color = Colors.white.withValues(alpha: frac));
      next.paint(canvas, Offset.zero);
      canvas.restore();
    }
    canvas.restore();
    // Kursor: berkedip lembut (denyut), bukan hidup-mati kasar.
    final blink = n < _brand.length ? 1.0 : 0.5 + 0.5 * math.cos(q * 6 * math.pi);
    final x = origin.dx + width + s * 0.012;
    canvas.drawLine(Offset(x, c.dy - s * 0.06), Offset(x, c.dy + s * 0.06),
        Paint()
          ..color = _teal.withValues(alpha: blink)
          ..strokeWidth = s * 0.008
          ..strokeCap = StrokeCap.round);
  }

  void _pill(Canvas canvas, Offset c, double s, double q) {
    final grow = Curves.easeOutBack.transform(_ease(q / 0.35));
    final full = _brandText(s, _brand, color: _ink);
    final pw = (full.width + s * 0.16) * (0.75 + 0.25 * grow), ph = full.height + s * 0.09;
    final rr = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: pw, height: ph), Radius.circular(ph / 2));
    canvas.drawRRect(rr.shift(Offset(0, s * 0.02)), Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03));
    canvas.drawRRect(rr, Paint()..color = _yellow.withValues(alpha: grow.clamp(0.0, 1.0)));
    // Teks gradasi hijau memudar menjadi teks gelap (silang-pudar, tanpa lompatan warna).
    final k = _ease(q / 0.5);
    final grad = _brandText(s, _brand, gradientFor: s);
    final origin = Offset(c.dx - grad.width / 2, c.dy - grad.height / 2);
    if (k < 1) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.saveLayer(Rect.fromLTWH(0, 0, grad.width + s * 0.1, grad.height), Paint()..color = Colors.white.withValues(alpha: 1 - k));
      grad.paint(canvas, Offset.zero);
      canvas.restore();
      canvas.restore();
    }
    final dark = _brandText(s, _brand, color: _ink.withValues(alpha: k));
    dark.paint(canvas, origin);
  }

  TextPainter _brandText(double s, String text, {Color? color, double? gradientFor}) {
    // Ukur nama lengkap dulu; bila lebih lebar dari layar, perkecil hurufnya.
    var size = s * 0.105;
    final probe = TextPainter(
      text: TextSpan(text: _brand, style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, letterSpacing: size * 0.06)),
      textDirection: TextDirection.ltr,
    )..layout();
    if (probe.width > _maxW) size *= _maxW / probe.width;
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: size * 0.06,
      color: gradientFor == null ? color : null,
      foreground: gradientFor == null
          ? null
          : (Paint()..shader = const LinearGradient(colors: [_lime, _teal]).createShader(Rect.fromLTWH(0, 0, s * 0.95, size))),
    );
    return TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(LogoMorphPainter old) => old.p != p;
}

// ───────────────────────── Layar kanan: halaman web Kak Sony ─────────────────────────

class _WebScreen extends StatelessWidget {
  const _WebScreen({required this.items, required this.anim});
  final List<M> items;
  final Animation<double> anim;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final s = box.maxWidth;
      final row = s * 0.17;
      final list = items.isEmpty ? const [M('Ruang Belajar', route: 'profil')] : items;
      final rows = Column(mainAxisSize: MainAxisSize.min, children: [
        for (final pass in [0, 1])
          for (var i = 0; i < list.length; i++) _row(list[i], i, s, row, highlight: pass == 0 && i == 0),
      ]);
      return ColoredBox(
        color: _night,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Kepala halaman web.
          Padding(
            padding: EdgeInsets.fromLTRB(s * 0.07, s * 0.09, s * 0.07, s * 0.04),
            child: Row(children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: s * 0.05, vertical: s * 0.018),
                    decoration: BoxDecoration(color: _yellow, borderRadius: BorderRadius.circular(99)),
                    child: Text(_brand,
                        style: TextStyle(color: _ink, fontWeight: FontWeight.w900, fontSize: s * 0.055, letterSpacing: 0.3)),
                  ),
                ),
              ),
              SizedBox(width: s * 0.04),
              for (var i = 0; i < 3; i++)
                Container(
                  margin: EdgeInsets.only(left: s * 0.012),
                  width: s * 0.022,
                  height: s * 0.022,
                  decoration: const BoxDecoration(color: Colors.white54, shape: BoxShape.circle),
                ),
            ]),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: s * 0.07),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Ruang Belajar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: s * 0.095)),
              Text('Kak Sony · ITB Tuban', style: TextStyle(color: Colors.white60, fontSize: s * 0.05)),
              SizedBox(height: s * 0.03),
              Container(height: 2, width: s * 0.25, color: _yellow),
            ]),
          ),
          SizedBox(height: s * 0.04),
          Expanded(
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                // Daftar menu bergulir pelan (seperti menggulir halaman web) — hanya digeser, tidak dibangun ulang.
                child: AnimatedBuilder(
                  animation: anim,
                  child: rows,
                  builder: (context, child) {
                    final scroll = (duoLogoProgress(anim.value) * list.length * row * 0.6) % (list.length * row);
                    return Transform.translate(offset: Offset(0, -scroll), child: child);
                  },
                ),
              ),
            ),
          ),
        ]),
      );
    });
  }

  Widget _row(M m, int i, double s, double h, {bool highlight = false}) => Container(
        height: h,
        margin: EdgeInsets.symmetric(horizontal: s * 0.05),
        padding: EdgeInsets.symmetric(horizontal: s * 0.04),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
        ),
        child: Row(children: [
          Container(
            width: s * 0.1,
            height: s * 0.1,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (highlight ? _yellow : m.color).withValues(alpha: highlight ? 1 : 0.25),
            ),
            child: Icon(m.icon, size: s * 0.055, color: highlight ? _ink : Colors.white),
          ),
          SizedBox(width: s * 0.04),
          Expanded(
            child: Text(m.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: s * 0.058)),
          ),
          Text('›', style: TextStyle(color: _yellow, fontSize: s * 0.08, fontWeight: FontWeight.w700)),
        ]),
      );
}
