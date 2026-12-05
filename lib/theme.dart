// Warna, tema & gerak (motion) Ruang Belajar.
// Nuansa akademik: biru dongker (toga), biru langit, emas (wisuda), hijau mint (segar, tidak melelahkan mata).
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

const kNavy = Color(0xFF0F2557); // tombol utama, teks judul
const kBlue = Color(0xFF2F6BFF); // aksen utama
const kSky = Color(0xFF7FB8FF);
const kGold = Color(0xFFFFB300);
const kMint = Color(0xFF14B8A6);
const kCoral = Color(0xFFFF6B6B);
const kPurple = Color(0xFF8B5CF6);
const kInk = Color(0xFF1B2440); // teks isi
const kMuted = Color(0xFF5B6585);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue, primary: kBlue, secondary: kGold),
    scaffoldBackgroundColor: const Color(0xFFEAF2FF),
  );
  return base.copyWith(
    // Geser-kembali yang mulus ala iPhone di Android & iOS.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    textTheme: base.textTheme.apply(bodyColor: kInk, displayColor: kNavy),
    splashFactory: InkSparkle.splashFactory,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kNavy.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.55),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kBlue, width: 1.6),
      ),
    ),
  );
}

/// Gulir memantul ala iOS di semua platform.
class SmoothScroll extends MaterialScrollBehavior {
  const SmoothScroll();
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}

/// Rute dengan transisi geser + pudar yang lembut.
Route<T> smoothRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    );
