// "Liquid Glass" ala iOS: kaca buram tembus pandang dengan kilau tepi, di atas latar gradasi berwarna.
//
// Catatan performa (HP mahasiswa beragam):
// - Blur asli (BackdropFilter) dipakai untuk elemen yang TETAP di layar: header, navigasi bawah, lembar, pop-up.
// - Kartu di dalam daftar gulir memakai "kaca ringan" (tanpa blur, gradasi tembus pandang + kilau) — tampak
//   sama di atas latar gradasi, tetapi jauh lebih ringan sehingga gulir tetap 60 fps di HP murah.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/scheduler.dart';

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Memantau kelancaran gambar. Bila HP tersendat terus-menerus, kaca otomatis beralih ke mode ringan:
/// blur dimatikan (diganti kaca lebih pekat) dan latar berhenti bergerak. Bila lancar, tampilan penuh tetap dipakai.
class GlassPerf {
  static final ValueNotifier<bool> lite = ValueNotifier<bool>(true); // ringan sejak awal: tanpa blur layar penuh
  static bool _jalan = false;
  static int _n = 0, _lambat = 0, _jendelaBuruk = 0;

  static void mulai() {
    if (_jalan) return;
    _jalan = true;
    SchedulerBinding.instance.addTimingsCallback(_catat);
  }

  static void _catat(List<FrameTiming> ts) {
    if (lite.value) return;
    for (final t in ts) {
      _n++;
      if (t.totalSpan.inMilliseconds > 20) _lambat++;
      if (_n >= 90) {
        // Jendela buruk = lebih dari 30% frame lambat; 3 jendela beruntun baru dianggap HP berat.
        _jendelaBuruk = _lambat / _n > 0.3 ? _jendelaBuruk + 1 : 0;
        _n = 0;
        _lambat = 0;
        if (_jendelaBuruk >= 3) {
          lite.value = true;
          SchedulerBinding.instance.removeTimingsCallback(_catat);
          return;
        }
      }
    }
  }
}

/// Panel kaca. [blur] = true untuk elemen tetap (header/nav/lembar), false untuk kartu di daftar gulir.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 26,
    this.blur = false,
    this.sigma = 22,
    this.padding = EdgeInsets.zero,
    this.tint,
    this.opacity = 0.55,
    this.shadow = true,
  });

  final Widget child;
  final double radius;
  final bool blur;
  final double sigma;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final double opacity;
  final bool shadow;

  @override
  Widget build(BuildContext context) => blur
      ? ValueListenableBuilder<bool>(valueListenable: GlassPerf.lite, builder: (_, lite, __) => _bangun(lite))
      : _bangun(false);

  Widget _bangun(bool lite) {
    final r = BorderRadius.circular(radius);
    final t = tint ?? Colors.white;
    final op = lite ? (opacity + 0.15).clamp(0.0, 0.95) : opacity;
    Widget body = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            t.withValues(alpha: (op + 0.2).clamp(0, 1)),
            t.withValues(alpha: op * 0.55),
          ],
        ),
      ),
      // Kilau (specular) di tepi: garis terang di atas-kiri, memudar ke bawah-kanan.
      position: DecorationPosition.background,
      child: CustomPaint(
        foregroundPainter: _RimPainter(radius),
        child: Padding(padding: padding, child: child),
      ),
    );
    if (blur && !lite) {
      final s = math.min(sigma, 16.0); // 22 terlalu berat di HP menengah; 16 hampir sama terlihatnya
      body = BackdropFilter(filter: ImageFilter.blur(sigmaX: s, sigmaY: s), child: body);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: shadow
            ? [BoxShadow(color: kNavy.withValues(alpha: 0.10), blurRadius: 16, offset: const Offset(0, 8))]
            : null,
      ),
      child: ClipRRect(borderRadius: r, child: body),
    );
  }
}

class _RimPainter extends CustomPainter {
  _RimPainter(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect.deflate(0.6), Radius.circular(radius));
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.25),
          Colors.white.withValues(alpha: 0.65),
        ],
        stops: const [0, 0.55, 1],
      ).createShader(rect);
    canvas.drawRRect(rr, p);
    // Pantulan cahaya lembut di sepertiga atas.
    final shine = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [Colors.white.withValues(alpha: 0.28), Colors.white.withValues(alpha: 0)],
      ).createShader(rect);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.45), shine);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.radius != radius;
}

/// Latar gradasi dengan "gumpalan" warna lembut yang bergerak perlahan — inilah yang membuat kaca tampak hidup.
class LiquidBackground extends StatefulWidget {
  const LiquidBackground({super.key, required this.child, this.animate = true, this.dark = false});
  final Widget child;
  final bool animate;
  final bool dark;

  @override
  State<LiquidBackground> createState() => _LiquidBackgroundState();
}

class _LiquidBackgroundState extends State<LiquidBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 18));

  @override
  void initState() {
    super.initState();
    if (widget.animate && !GlassPerf.lite.value) _c.repeat();
    GlassPerf.lite.addListener(_pantau);
  }

  void _pantau() {
    if (GlassPerf.lite.value) _c.stop(); // HP berat: latar diam, hemat daya dan gambar tetap lancar
  }

  @override
  void dispose() {
    GlassPerf.lite.removeListener(_pantau);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations && _c.isAnimating) _c.stop();
    final colors = widget.dark
        ? const [Color(0xFF0B1B45), Color(0xFF1C3F99), Color(0xFF3B6FE0)]
        : const [Color(0xFF5B9DFF), Color(0xFFA9CCFF), Color(0xFFEFF5FF)];
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
        ),
      ),
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final t = _c.value * 2 * math.pi;
            return Stack(children: [
              _blob(Alignment(-0.9 + 0.15 * math.sin(t), -0.75 + 0.1 * math.cos(t)), 260,
                  kGold.withValues(alpha: widget.dark ? 0.22 : 0.30)),
              _blob(Alignment(1.0 + 0.1 * math.cos(t), -0.2 + 0.15 * math.sin(t)), 300,
                  kPurple.withValues(alpha: 0.22)),
              _blob(Alignment(-0.7 + 0.12 * math.cos(t), 0.65 + 0.1 * math.sin(t)), 320,
                  kMint.withValues(alpha: 0.20)),
              _blob(Alignment(0.8 + 0.1 * math.sin(t), 0.95), 260, kSky.withValues(alpha: 0.35)),
            ]);
          },
        ),
      ),
      widget.child,
    ]);
  }

  Widget _blob(Alignment a, double size, Color c) => Align(
        alignment: a,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [c, c.withValues(alpha: 0)]),
          ),
        ),
      );
}

/// Efek tekan: mengecil sedikit lalu memantul — memberi rasa "hidup" pada setiap ketukan.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.onLongPress});
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    );
  }
}

/// Muncul perlahan dari bawah saat pertama tampil (urutan bertahap lewat [delay]).
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _a,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(_a),
          child: widget.child,
        ),
      );
}

/// Ikon bulat berkaca dengan warna (dipakai di grid menu).
class GlassIcon extends StatelessWidget {
  const GlassIcon({super.key, required this.icon, required this.color, this.size = 54});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.95), color.withValues(alpha: 0.18)],
        ),
        border: Border.all(color: Colors.white, width: 1.2),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Icon(icon, color: color, size: size * 0.48),
    );
  }
}

/// Label kecil (NEW / HOT / TRENDING / ARSIP / SEGERA).
class TagChip extends StatelessWidget {
  const TagChip(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = switch (text.toUpperCase()) {
      'NEW' || 'BARU' => kMint,
      'HOT' => kCoral,
      'TRENDING' => kPurple,
      'SEGERA' => kMuted,
      _ => kGold,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(20)),
      child: Text(text.toUpperCase(),
          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
    );
  }
}

/// Titik merah penanda (update / pengumuman baru).
class RedDot extends StatelessWidget {
  const RedDot({super.key, required this.show, required this.child});
  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!show) return child;
    return Stack(clipBehavior: Clip.none, children: [
      child,
      Positioned(
        top: -1,
        right: -1,
        child: Container(
          key: const Key('red-dot'),
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
        ),
      ),
    ]);
  }
}
